import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/artist.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import 'mock_catalog_data.dart';

class CatalogFetchResult {
  final List<Song> songs;
  final List<Artist> artists;
  final bool isFromApi;

  const CatalogFetchResult({
    required this.songs,
    required this.artists,
    required this.isFromApi,
  });
}

class AuthResult {
  final bool success;
  final String? token;
  final String userName;
  final String userEmail;
  final bool isOfflineMode;
  final String? message;

  const AuthResult({
    required this.success,
    this.token,
    required this.userName,
    required this.userEmail,
    this.isOfflineMode = false,
    this.message,
  });
}

/// Serviço HTTP responsável pela integração com a `cardoso-sound-api` (Fastify 5 + Better Auth).
///
/// Implementa fallback automático para [MockCatalogData] em caso de timeout,
/// ausência de servidor local ou erro de rede, garantindo estabilidade total.
class ApiService {
  final http.Client _client;
  String? _bearerToken;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  String? get bearerToken => _bearerToken;
  bool get isAuthenticated => _bearerToken != null && _bearerToken!.isNotEmpty;

  void setToken(String? token) {
    _bearerToken = token;
  }

  Map<String, String> _headers({bool includeAuth = false}) {
    final Map<String, String> headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (includeAuth && isAuthenticated) {
      headers['Authorization'] = 'Bearer $_bearerToken';
    }
    return headers;
  }

  /// Carrega faixas (`GET /api/v1/tracks`) e artistas (`GET /api/v1/artists`).
  /// Se a API não responder dentro do timeout, retorna o catálogo mockado sem lançar exceção.
  Future<CatalogFetchResult> fetchCatalog({
    String? search,
    String? genre,
  }) async {
    try {
      final Map<String, String> trackParams = <String, String>{'limit': '50'};
      if (search != null && search.trim().isNotEmpty) {
        trackParams['search'] = search.trim();
      }
      if (genre != null && genre.trim().isNotEmpty) {
        trackParams['genre'] = genre.trim().toLowerCase();
      }

      final Uri tracksUri = Uri.parse(
        ApiConstants.tracksEndpoint,
      ).replace(queryParameters: trackParams);
      final Uri artistsUri = Uri.parse(
        ApiConstants.artistsEndpoint,
      ).replace(queryParameters: const <String, String>{'limit': '50'});

      final List<http.Response> responses = await Future.wait<http.Response>(
        <Future<http.Response>>[
          _client
              .get(tracksUri, headers: _headers())
              .timeout(ApiConstants.requestTimeout),
          _client
              .get(artistsUri, headers: _headers())
              .timeout(ApiConstants.requestTimeout),
        ],
      );

      if (responses[0].statusCode == 200) {
        final dynamic tracksDecoded = jsonDecode(responses[0].body);
        final List<dynamic> rawTracks = _extractDataList(tracksDecoded);
        final List<Song> songs = rawTracks
            .whereType<Map<String, dynamic>>()
            .map(Song.fromJson)
            .where((Song s) => s.title.isNotEmpty)
            .toList();

        List<Artist> artists = MockCatalogData.artists;
        if (responses[1].statusCode == 200) {
          final dynamic artistsDecoded = jsonDecode(responses[1].body);
          final List<dynamic> rawArtists = _extractDataList(artistsDecoded);
          final List<Artist> parsedArtists = rawArtists
              .whereType<Map<String, dynamic>>()
              .map(Artist.fromJson)
              .toList();
          if (parsedArtists.isNotEmpty) {
            artists = parsedArtists;
          }
        }

        if (songs.isNotEmpty) {
          return CatalogFetchResult(
            songs: songs,
            artists: artists,
            isFromApi: true,
          );
        }
      }
    } catch (_) {
      // Fallback silencioso para garantir estabilidade no emulador caso a API esteja offline.
    }

    return CatalogFetchResult(
      songs: _filterMockSongs(search: search, genre: genre),
      artists: MockCatalogData.artists,
      isFromApi: false,
    );
  }

  /// Tenta autenticar via Better Auth (`POST /api/auth/sign-in/email`).
  /// Se a API estiver offline, permite continuar em modo demonstração local.
  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final http.Response response = await _client
          .post(
            Uri.parse(ApiConstants.signInEndpoint),
            headers: _headers(),
            body: jsonEncode(<String, String>{
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(ApiConstants.requestTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final Map<String, dynamic> body =
            jsonDecode(response.body) as Map<String, dynamic>;
        final String? token =
            body['token']?.toString() ?? response.headers['set-auth-token'];
        final Map<String, dynamic>? user =
            body['user'] as Map<String, dynamic>?;
        setToken(token);
        return AuthResult(
          success: true,
          token: token,
          userName: (user?['name'] ?? 'Usuário Cardoso').toString(),
          userEmail: (user?['email'] ?? email).toString(),
        );
      }

      return AuthResult(
        success: false,
        userName: '',
        userEmail: email,
        message: 'Credenciais inválidas (${response.statusCode}).',
      );
    } catch (_) {
      final String derivedName = email.contains('@')
          ? email.split('@').first
          : 'Convidado';
      return AuthResult(
        success: true,
        userName: derivedName.isEmpty ? 'Convidado' : derivedName,
        userEmail: email.isEmpty ? 'demo@cardososound.app' : email,
        isOfflineMode: true,
        message: 'API local indisponível — entrando em modo offline.',
      );
    }
  }

  /// Sincronização opcional de criação de playlist na API (`POST /api/v1/playlists`).
  Future<Playlist?> createRemotePlaylist({
    required String name,
    String? description,
  }) async {
    if (!isAuthenticated) return null;
    try {
      final http.Response response = await _client
          .post(
            Uri.parse(ApiConstants.playlistsEndpoint),
            headers: _headers(includeAuth: true),
            body: jsonEncode(<String, dynamic>{
              'name': name.trim(),
              if (description != null && description.trim().isNotEmpty)
                'description': description.trim(),
            }),
          )
          .timeout(ApiConstants.requestTimeout);

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> body =
            jsonDecode(response.body) as Map<String, dynamic>;
        return Playlist.fromJson(body);
      }
    } catch (_) {
      // Operação continua localmente no Provider.
    }
    return null;
  }

  /// Sincronização opcional de edição de playlist (`PATCH /api/v1/playlists/:id`).
  Future<bool> updateRemotePlaylist(
    String id, {
    required String name,
    String? description,
  }) async {
    if (!isAuthenticated) return false;
    try {
      final http.Response response = await _client
          .patch(
            Uri.parse('${ApiConstants.playlistsEndpoint}/$id'),
            headers: _headers(includeAuth: true),
            body: jsonEncode(<String, dynamic>{
              'name': name.trim(),
              'description': description?.trim() ?? '',
            }),
          )
          .timeout(ApiConstants.requestTimeout);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  /// Sincronização opcional de exclusão de playlist (`DELETE /api/v1/playlists/:id`).
  Future<bool> deleteRemotePlaylist(String id) async {
    if (!isAuthenticated) return false;
    try {
      final http.Response response = await _client
          .delete(
            Uri.parse('${ApiConstants.playlistsEndpoint}/$id'),
            headers: _headers(includeAuth: true),
          )
          .timeout(ApiConstants.requestTimeout);
      return response.statusCode == 204 || response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Sincronização opcional para adicionar faixa (`POST /api/v1/playlists/:id/tracks`).
  Future<bool> addTrackToRemotePlaylist(String playlistId, String trackId) async {
    if (!isAuthenticated) return false;
    try {
      final http.Response response = await _client
          .post(
            Uri.parse('${ApiConstants.playlistsEndpoint}/$playlistId/tracks'),
            headers: _headers(includeAuth: true),
            body: jsonEncode(<String, String>{'trackId': trackId}),
          )
          .timeout(ApiConstants.requestTimeout);
      return response.statusCode == 201 || response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  /// Sincronização opcional para remover faixa (`DELETE /api/v1/playlists/:id/tracks/:trackId`).
  Future<bool> removeTrackFromRemotePlaylist(
    String playlistId,
    String trackId,
  ) async {
    if (!isAuthenticated) return false;
    try {
      final http.Response response = await _client
          .delete(
            Uri.parse(
              '${ApiConstants.playlistsEndpoint}/$playlistId/tracks/$trackId',
            ),
            headers: _headers(includeAuth: true),
          )
          .timeout(ApiConstants.requestTimeout);
      return response.statusCode == 204 || response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  List<dynamic> _extractDataList(dynamic decoded) {
    if (decoded is List<dynamic>) {
      return decoded;
    }
    if (decoded is Map<String, dynamic>) {
      final dynamic data = decoded['data'];
      if (data is List<dynamic>) {
        return data;
      }
    }
    return const <dynamic>[];
  }

  List<Song> _filterMockSongs({String? search, String? genre}) {
    Iterable<Song> result = MockCatalogData.songs;
    if (genre != null && genre.trim().isNotEmpty) {
      final String targetGenre = genre.trim().toLowerCase();
      result = result.where((Song s) => s.genre.toLowerCase() == targetGenre);
    }
    if (search != null && search.trim().isNotEmpty) {
      final String query = search.trim().toLowerCase();
      result = result.where(
        (Song s) =>
            s.title.toLowerCase().contains(query) ||
            s.artistName.toLowerCase().contains(query) ||
            s.album.toLowerCase().contains(query),
      );
    }
    return result.toList();
  }
}
