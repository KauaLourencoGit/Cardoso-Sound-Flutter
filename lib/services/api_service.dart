import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:http/http.dart' as http;
import '../core/constants/api_constants.dart';
import '../models/artist.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import 'mock_catalog_data.dart';

class CatalogFetchResult {
  final List<Song> songs;
  final List<Artist> artists;
  final List<String> genres;
  final bool isFromApi;
  final String? errorMessage;

  const CatalogFetchResult({
    required this.songs,
    required this.artists,
    this.genres = ApiConstants.officialGenres,
    required this.isFromApi,
    this.errorMessage,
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
/// ausência de servidor local ou erro de rede, mantendo diagnóstico claro.
class ApiService {
  final http.Client _client;
  String? _bearerToken;
  String? _sessionCookie;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  String? get bearerToken => _bearerToken;
  String? get sessionCookie => _sessionCookie;
  bool get isAuthenticated =>
      (_bearerToken != null && _bearerToken!.isNotEmpty) ||
      (_sessionCookie != null && _sessionCookie!.isNotEmpty);

  void setToken(String? token) {
    _bearerToken = token;
  }

  void setSessionCookie(String? cookie) {
    _sessionCookie = cookie;
  }

  void clearAuth() {
    _bearerToken = null;
    _sessionCookie = null;
  }

  Map<String, String> _headers({bool includeAuth = false}) {
    final Map<String, String> headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (includeAuth) {
      if (_bearerToken != null && _bearerToken!.isNotEmpty) {
        headers['Authorization'] = 'Bearer $_bearerToken';
      }
      if (_sessionCookie != null && _sessionCookie!.isNotEmpty) {
        headers['Cookie'] = _sessionCookie!;
      }
    }
    return headers;
  }

  /// Verifica se o endpoint `/health` da API está respondendo.
  Future<bool> checkHealth() async {
    try {
      final http.Response response = await _client
          .get(Uri.parse(ApiConstants.healthEndpoint), headers: _headers())
          .timeout(ApiConstants.requestTimeout);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  /// Carrega faixas (`GET /api/v1/tracks`), artistas (`GET /api/v1/artists`)
  /// e gêneros (`GET /api/v1/genres`).
  /// Se a API não responder dentro do timeout, retorna o catálogo mockado sem lançar exceção.
  Future<CatalogFetchResult> fetchCatalog({
    String? search,
    String? genre,
  }) async {
    String? errorDetail;
    try {
      final Map<String, String> trackParams = <String, String>{'limit': '100'};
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
      ).replace(queryParameters: const <String, String>{'limit': '100'});
      final Uri genresUri = Uri.parse(ApiConstants.genresEndpoint);

      final http.Response tracksResponse = await _client
          .get(tracksUri, headers: _headers())
          .timeout(ApiConstants.requestTimeout);

      if (tracksResponse.statusCode == 200) {
        final dynamic tracksDecoded = jsonDecode(tracksResponse.body);
        final List<Song> songs = _parseSongsFromPayload(tracksDecoded);

        // Se a API paginar faixas, busca páginas adicionais automaticamente (até 5 páginas).
        final int totalPages = _extractTotalPages(tracksDecoded);
        if (totalPages > 1) {
          final int maxPage = totalPages.clamp(1, 5);
          final List<Future<http.Response?>> pageFutures =
              <Future<http.Response?>>[];
          for (int page = 2; page <= maxPage; page++) {
            final Uri pageUri = Uri.parse(ApiConstants.tracksEndpoint).replace(
              queryParameters: <String, String>{
                ...trackParams,
                'page': '$page',
              },
            );
            pageFutures.add(_safeGet(pageUri));
          }
          final List<http.Response?> extraPages = await Future.wait(
            pageFutures,
          );
          final Set<String> seenIds = songs.map((Song s) => s.id).toSet();
          for (final http.Response? resp in extraPages) {
            if (resp != null && resp.statusCode == 200) {
              final List<Song> pageSongs = _parseSongsFromPayload(
                jsonDecode(resp.body),
              );
              for (final Song s in pageSongs) {
                if (seenIds.add(s.id)) {
                  songs.add(s);
                }
              }
            }
          }
        }

        if (songs.isNotEmpty) {
          // Busca artistas e gêneros em paralelo sem bloquear o sucesso das faixas.
          final List<http.Response?> auxiliary = await Future.wait(
            <Future<http.Response?>>[
              _safeGet(artistsUri),
              _safeGet(genresUri),
            ],
          );

          List<Artist> artists = <Artist>[];
          final http.Response? artistsResponse = auxiliary[0];
          if (artistsResponse != null && artistsResponse.statusCode == 200) {
            final dynamic artistsDecoded = jsonDecode(artistsResponse.body);
            final List<dynamic> rawArtists = _extractDataList(artistsDecoded);
            artists = rawArtists
                .whereType<Map<String, dynamic>>()
                .map(Artist.fromJson)
                .where((Artist a) => a.name.isNotEmpty)
                .toList();
          }
          if (artists.isEmpty) {
            artists = _deriveArtistsFromSongs(songs);
          }

          final List<String> genres = _parseGenres(auxiliary[1], songs);

          return CatalogFetchResult(
            songs: songs,
            artists: artists,
            genres: genres,
            isFromApi: true,
          );
        }

        errorDetail =
            'API respondeu em ${ApiConstants.baseUrl}, mas sem faixas cadastradas (rode o seed).';
      } else {
        errorDetail =
            'API em ${ApiConstants.baseUrl} retornou HTTP ${tracksResponse.statusCode}.';
      }
    } on TimeoutException {
      errorDetail =
          'Tempo esgotado ao conectar em ${ApiConstants.baseUrl} (${ApiConstants.requestTimeout.inSeconds}s).';
    } catch (e) {
      errorDetail =
          'Não foi possível conectar em ${ApiConstants.baseUrl}: ${_shortError(e)}';
    }

    debugPrint('[ApiService] Fallback offline: $errorDetail');

    return CatalogFetchResult(
      songs: _filterMockSongs(search: search, genre: genre),
      artists: MockCatalogData.artists,
      genres: ApiConstants.officialGenres,
      isFromApi: false,
      errorMessage: errorDetail,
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
        return _handleAuthSuccess(response, fallbackEmail: email);
      }

      return AuthResult(
        success: false,
        userName: '',
        userEmail: email,
        message: 'Credenciais inválidas (${response.statusCode}).',
      );
    } catch (e) {
      debugPrint('[ApiService] signIn offline fallback: $e');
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

  /// Cadastro via Better Auth (`POST /api/auth/sign-up/email`).
  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final http.Response response = await _client
          .post(
            Uri.parse(ApiConstants.signUpEndpoint),
            headers: _headers(),
            body: jsonEncode(<String, String>{
              'name': name.trim(),
              'email': email.trim(),
              'password': password,
            }),
          )
          .timeout(ApiConstants.requestTimeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return _handleAuthSuccess(
          response,
          fallbackEmail: email,
          fallbackName: name.trim(),
        );
      }

      return AuthResult(
        success: false,
        userName: name,
        userEmail: email,
        message: 'Não foi possível criar conta (${response.statusCode}).',
      );
    } catch (e) {
      debugPrint('[ApiService] signUp offline fallback: $e');
      return AuthResult(
        success: true,
        userName: name.trim().isEmpty ? 'Usuário Cardoso' : name.trim(),
        userEmail: email.trim(),
        isOfflineMode: true,
        message: 'API local indisponível — continuando em modo offline.',
      );
    }
  }

  /// Carrega as playlists do usuário autenticado (`GET /api/v1/playlists`).
  /// Se a listagem não embutir as faixas, busca os detalhes em `GET /api/v1/playlists/:id`.
  Future<List<Playlist>?> fetchRemotePlaylists() async {
    if (!isAuthenticated) return null;
    try {
      final http.Response response = await _client
          .get(
            Uri.parse(ApiConstants.playlistsEndpoint),
            headers: _headers(includeAuth: true),
          )
          .timeout(ApiConstants.requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final dynamic decoded = jsonDecode(response.body);
      final List<dynamic> rawPlaylists = _extractDataList(decoded);
      final List<Playlist> playlists = <Playlist>[];

      for (final dynamic item in rawPlaylists) {
        if (item is! Map<String, dynamic>) continue;
        Playlist parsed = Playlist.fromJson(item);

        // Se a listagem resumida não trouxe `tracks`, busca detalhe individual.
        final bool hasEmbeddedTracks =
            item.containsKey('tracks') ||
            item.containsKey('songs') ||
            item.containsKey('playlistTracks');
        if (!hasEmbeddedTracks && parsed.id.isNotEmpty) {
          final Playlist? detailed = await fetchRemotePlaylistDetail(parsed.id);
          if (detailed != null) {
            parsed = detailed;
          }
        }
        playlists.add(parsed);
      }

      return playlists;
    } catch (e) {
      debugPrint('[ApiService] fetchRemotePlaylists error: $e');
      return null;
    }
  }

  /// Busca os detalhes e faixas de uma playlist (`GET /api/v1/playlists/:id`).
  Future<Playlist?> fetchRemotePlaylistDetail(String id) async {
    if (!isAuthenticated) return null;
    try {
      final http.Response response = await _client
          .get(
            Uri.parse('${ApiConstants.playlistsEndpoint}/$id'),
            headers: _headers(includeAuth: true),
          )
          .timeout(ApiConstants.requestTimeout);
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final dynamic decoded = jsonDecode(response.body);
        final Map<String, dynamic>? map = _extractSingleObject(decoded);
        if (map != null) {
          return Playlist.fromJson(map);
        }
      }
    } catch (_) {}
    return null;
  }

  /// Carrega os IDs das faixas favoritadas na API (`GET /api/v1/favorites`).
  Future<Set<String>?> fetchRemoteFavorites() async {
    if (!isAuthenticated) return null;
    try {
      final http.Response response = await _client
          .get(
            Uri.parse(ApiConstants.favoritesEndpoint),
            headers: _headers(includeAuth: true),
          )
          .timeout(ApiConstants.requestTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        return null;
      }

      final dynamic decoded = jsonDecode(response.body);
      final List<dynamic> rawItems = _extractDataList(decoded);
      final Set<String> ids = <String>{};
      for (final dynamic item in rawItems) {
        if (item is String && item.isNotEmpty) {
          ids.add(item);
        } else if (item is Map<String, dynamic>) {
          final dynamic nestedTrack = item['track'];
          final String id =
              (item['trackId'] ??
                      item['track_id'] ??
                      (nestedTrack is Map<String, dynamic>
                          ? nestedTrack['id']
                          : null) ??
                      item['id'] ??
                      '')
                  .toString();
          if (id.isNotEmpty) {
            ids.add(id);
          }
        }
      }
      return ids;
    } catch (e) {
      debugPrint('[ApiService] fetchRemoteFavorites error: $e');
      return null;
    }
  }

  /// Favorita uma faixa na API (`POST /api/v1/favorites`).
  Future<bool> addRemoteFavorite(String trackId) async {
    if (!isAuthenticated) return false;
    try {
      final http.Response response = await _client
          .post(
            Uri.parse(ApiConstants.favoritesEndpoint),
            headers: _headers(includeAuth: true),
            body: jsonEncode(<String, String>{'trackId': trackId}),
          )
          .timeout(ApiConstants.requestTimeout);
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  /// Remove uma faixa dos favoritos na API (`DELETE /api/v1/favorites/:trackId`).
  Future<bool> removeRemoteFavorite(String trackId) async {
    if (!isAuthenticated) return false;
    try {
      final http.Response response = await _client
          .delete(
            Uri.parse('${ApiConstants.favoritesEndpoint}/$trackId'),
            headers: _headers(includeAuth: true),
          )
          .timeout(ApiConstants.requestTimeout);
      return response.statusCode == 204 ||
          (response.statusCode >= 200 && response.statusCode < 300);
    } catch (_) {
      return false;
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
        final dynamic decoded = jsonDecode(response.body);
        final Map<String, dynamic>? body = _extractSingleObject(decoded);
        if (body != null) {
          return Playlist.fromJson(body);
        }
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
  Future<bool> addTrackToRemotePlaylist(
    String playlistId,
    String trackId,
  ) async {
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

  AuthResult _handleAuthSuccess(
    http.Response response, {
    required String fallbackEmail,
    String fallbackName = 'Usuário Cardoso',
  }) {
    final Map<String, dynamic> body = response.body.isNotEmpty
        ? (jsonDecode(response.body) as Map<String, dynamic>)
        : <String, dynamic>{};
    final String? token =
        body['token']?.toString() ??
        response.headers['set-auth-token'] ??
        (body['session'] is Map<String, dynamic>
            ? (body['session'] as Map<String, dynamic>)['token']?.toString()
            : null);
    final String? cookie = _extractCookieHeader(response.headers['set-cookie']);
    setToken(token);
    if (cookie != null) {
      setSessionCookie(cookie);
    }

    final Map<String, dynamic>? user = body['user'] as Map<String, dynamic>?;
    return AuthResult(
      success: true,
      token: token,
      userName: (user?['name'] ?? fallbackName).toString(),
      userEmail: (user?['email'] ?? fallbackEmail).toString(),
    );
  }

  String? _extractCookieHeader(String? setCookieHeader) {
    if (setCookieHeader == null || setCookieHeader.trim().isEmpty) return null;
    // Extrai pares `chave=valor` ignorando atributos (Path, HttpOnly, SameSite, etc.).
    final List<String> pairs = <String>[];
    final RegExp cookiePattern = RegExp(r'(?:^|,\s*)([^=;,\s]+=[^;,\s]+)');
    for (final RegExpMatch match in cookiePattern.allMatches(setCookieHeader)) {
      final String? pair = match.group(1);
      if (pair != null &&
          !pair.toLowerCase().startsWith('expires=') &&
          !pair.toLowerCase().startsWith('max-age=') &&
          !pair.toLowerCase().startsWith('path=') &&
          !pair.toLowerCase().startsWith('domain=') &&
          !pair.toLowerCase().startsWith('samesite=')) {
        pairs.add(pair);
      }
    }
    return pairs.isEmpty ? null : pairs.join('; ');
  }

  Future<http.Response?> _safeGet(Uri uri) async {
    try {
      return await _client
          .get(uri, headers: _headers())
          .timeout(ApiConstants.requestTimeout);
    } catch (_) {
      return null;
    }
  }

  List<Song> _parseSongsFromPayload(dynamic decoded) {
    final List<dynamic> rawTracks = _extractDataList(decoded);
    return rawTracks
        .whereType<Map<String, dynamic>>()
        .map(Song.fromJson)
        .where((Song s) => s.title.isNotEmpty)
        .toList();
  }

  int _extractTotalPages(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      final dynamic meta = decoded['meta'] ?? decoded['pagination'];
      if (meta is Map<String, dynamic>) {
        return (meta['totalPages'] as num?)?.toInt() ??
            (meta['total_pages'] as num?)?.toInt() ??
            (meta['lastPage'] as num?)?.toInt() ??
            1;
      }
    }
    return 1;
  }

  List<Artist> _deriveArtistsFromSongs(List<Song> songs) {
    final Map<String, List<Song>> grouped = <String, List<Song>>{};
    for (final Song song in songs) {
      final String key = song.artistId.isNotEmpty
          ? song.artistId
          : song.artistName.toLowerCase();
      grouped.putIfAbsent(key, () => <Song>[]).add(song);
    }
    return grouped.entries.map((MapEntry<String, List<Song>> entry) {
      final Song first = entry.value.first;
      return Artist(
        id: first.artistId.isNotEmpty ? first.artistId : entry.key,
        name: first.artistName,
        avatarUrl: first.artistAvatarUrl ?? first.coverUrl,
        trackCount: entry.value.length,
      );
    }).toList();
  }

  List<String> _parseGenres(http.Response? genresResponse, List<Song> songs) {
    final Set<String> slugs = <String>{};
    if (genresResponse != null && genresResponse.statusCode == 200) {
      try {
        final dynamic decoded = jsonDecode(genresResponse.body);
        final List<dynamic> list = _extractDataList(decoded);
        for (final dynamic item in list) {
          if (item is String && item.trim().isNotEmpty) {
            slugs.add(item.trim().toLowerCase());
          } else if (item is Map<String, dynamic>) {
            final String value =
                (item['slug'] ?? item['name'] ?? '').toString().trim();
            if (value.isNotEmpty) {
              slugs.add(value.toLowerCase());
            }
          }
        }
      } catch (_) {}
    }

    for (final Song song in songs) {
      if (song.genre.trim().isNotEmpty) {
        slugs.add(song.genre.trim().toLowerCase());
      }
    }

    if (slugs.isEmpty) {
      return ApiConstants.officialGenres;
    }

    // Mantém os gêneros oficiais primeiro na ordem esperada, seguidos de eventuais extras da API.
    final List<String> ordered = <String>[
      ...ApiConstants.officialGenres.where(slugs.contains),
      ...slugs.where((String g) => !ApiConstants.officialGenres.contains(g)),
    ];
    return ordered;
  }

  Map<String, dynamic>? _extractSingleObject(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      final dynamic data = decoded['data'];
      if (data is Map<String, dynamic>) {
        return data;
      }
      return decoded;
    }
    return null;
  }

  List<dynamic> _extractDataList(dynamic decoded) {
    if (decoded is List<dynamic>) {
      return decoded;
    }
    if (decoded is Map<String, dynamic>) {
      for (final String key in const <String>[
        'data',
        'tracks',
        'artists',
        'playlists',
        'favorites',
        'genres',
        'items',
      ]) {
        final dynamic value = decoded[key];
        if (value is List<dynamic>) {
          return value;
        }
      }
    }
    return const <dynamic>[];
  }

  String _shortError(Object error) {
    final String raw = error.toString();
    if (raw.contains('Connection refused')) {
      return 'conexão recusada (verifique se a API está rodando)';
    }
    if (raw.contains('Failed host lookup')) {
      return 'host não encontrado';
    }
    if (raw.contains('Network is unreachable')) {
      return 'rede inacessível';
    }
    return raw.length > 90 ? '${raw.substring(0, 90)}...' : raw;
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
