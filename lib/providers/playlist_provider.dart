import 'package:flutter/foundation.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../services/api_service.dart';
import '../services/mock_catalog_data.dart';

/// Provider responsável pelo CRUD completo de Playlists (Create, Read, Update, Delete).
///
/// Inicia com 3 playlists mockadas para garantir uma biblioteca rica desde a primeira abertura
/// e sincroniza em segundo plano com a `cardoso-sound-api` quando autenticado.
class PlaylistProvider extends ChangeNotifier {
  static const Set<String> _seedIds = <String>{'pl-01', 'pl-02', 'pl-03'};

  final ApiService _apiService;
  final List<Playlist> _playlists = <Playlist>[];
  int _idCounter = 100;
  bool _hasUserModifiedSeeds = false;

  PlaylistProvider({
    required ApiService apiService,
    List<Song>? seedCatalog,
  }) : _apiService = apiService {
    _playlists.addAll(
      MockCatalogData.initialPlaylists(seedCatalog ?? MockCatalogData.songs),
    );
  }

  /// READ: Lista reativa de todas as playlists do usuário.
  List<Playlist> get playlists => List<Playlist>.unmodifiable(_playlists);

  int get totalPlaylists => _playlists.length;

  /// Sincroniza playlists com o catálogo carregado da API:
  /// - Se o usuário estiver autenticado, busca as playlists reais em `GET /api/v1/playlists`.
  /// - Caso contrário (modo catálogo público), atualiza as playlists iniciais para usar
  ///   as faixas reais vindas da API em vez das faixas mockadas.
  Future<void> syncWithCatalog(
    List<Song> catalogSongs, {
    required bool isFromApi,
  }) async {
    if (!isFromApi || catalogSongs.isEmpty) return;

    if (_apiService.isAuthenticated) {
      final List<Playlist>? remote = await _apiService.fetchRemotePlaylists();
      if (remote != null && remote.isNotEmpty) {
        final List<Playlist> unsyncedUserPlaylists = _playlists
            .where((Playlist p) => !p.isSyncedWithApi && !_seedIds.contains(p.id))
            .toList();
        _playlists
          ..clear()
          ..addAll(remote)
          ..addAll(unsyncedUserPlaylists);
        notifyListeners();
        return;
      }
    }

    if (!_hasUserModifiedSeeds) {
      final List<Playlist> customPlaylists = _playlists
          .where((Playlist p) => !_seedIds.contains(p.id))
          .toList();
      final List<Playlist> refreshedSeeds = MockCatalogData.initialPlaylists(
        catalogSongs,
      );
      _playlists
        ..clear()
        ..addAll(customPlaylists)
        ..addAll(refreshedSeeds);
      notifyListeners();
    }
  }

  /// READ: Busca uma playlist específica por ID.
  Playlist? getById(String id) {
    for (final Playlist playlist in _playlists) {
      if (playlist.id == id) return playlist;
    }
    return null;
  }

  /// CREATE: Cria uma nova playlist com nome, descrição e músicas iniciais opcionais.
  Future<Playlist> createPlaylist({
    required String name,
    String description = '',
    List<Song> initialSongs = const <Song>[],
  }) async {
    final DateTime now = DateTime.now();
    _idCounter++;
    final String localId = 'pl-local-$_idCounter';

    final List<int> palette = <int>[
      0xFFE26D2C,
      0xFF0E5A68,
      0xFFA82A1E,
      0xFF6B21A8,
      0xFF148A08,
      0xFF0D73EC,
    ];
    final int accent = palette[_playlists.length % palette.length];

    Playlist newPlaylist = Playlist(
      id: localId,
      name: name.trim(),
      description: description.trim(),
      coverUrl: initialSongs.isNotEmpty ? initialSongs.first.coverUrl : null,
      accentColorValue: initialSongs.isNotEmpty
          ? initialSongs.first.accentColorValue
          : accent,
      songs: List<Song>.from(initialSongs),
      likesCount: 1,
      createdAt: now,
      updatedAt: now,
    );

    _playlists.insert(0, newPlaylist);
    notifyListeners();

    // Tenta persistir na API local se o usuário estiver autenticado.
    final Playlist? remote = await _apiService.createRemotePlaylist(
      name: newPlaylist.name,
      description: newPlaylist.description,
    );
    if (remote != null) {
      final int idx = _playlists.indexWhere((Playlist p) => p.id == localId);
      if (idx != -1) {
        newPlaylist = newPlaylist.copyWith(
          id: remote.id,
          isSyncedWithApi: true,
        );
        _playlists[idx] = newPlaylist;
        for (final Song song in initialSongs) {
          await _apiService.addTrackToRemotePlaylist(remote.id, song.id);
        }
        notifyListeners();
      }
    }

    return newPlaylist;
  }

  /// UPDATE: Atualiza nome e descrição da playlist.
  Future<bool> updatePlaylist({
    required String id,
    required String name,
    required String description,
  }) async {
    final int index = _playlists.indexWhere((Playlist p) => p.id == id);
    if (index == -1) return false;

    final Playlist current = _playlists[index];
    if (_seedIds.contains(id)) {
      _hasUserModifiedSeeds = true;
    }
    _playlists[index] = current.copyWith(
      name: name.trim(),
      description: description.trim(),
      updatedAt: DateTime.now(),
    );
    notifyListeners();

    if (current.isSyncedWithApi) {
      await _apiService.updateRemotePlaylist(
        id,
        name: name.trim(),
        description: description.trim(),
      );
    }
    return true;
  }

  /// UPDATE: Adiciona uma música à playlist (evita duplicatas).
  Future<bool> addSongToPlaylist(String playlistId, Song song) async {
    final int index = _playlists.indexWhere((Playlist p) => p.id == playlistId);
    if (index == -1) return false;

    final Playlist current = _playlists[index];
    final bool alreadyExists = current.songs.any((Song s) => s.id == song.id);
    if (alreadyExists) return false;
    if (_seedIds.contains(playlistId)) {
      _hasUserModifiedSeeds = true;
    }

    final List<Song> updatedSongs = <Song>[...current.songs, song];
    _playlists[index] = current.copyWith(
      songs: updatedSongs,
      coverUrl: current.coverUrl ?? song.coverUrl,
      updatedAt: DateTime.now(),
    );
    notifyListeners();

    if (current.isSyncedWithApi) {
      await _apiService.addTrackToRemotePlaylist(playlistId, song.id);
    }
    return true;
  }

  /// UPDATE: Remove uma música da playlist.
  Future<bool> removeSongFromPlaylist(String playlistId, String songId) async {
    final int index = _playlists.indexWhere((Playlist p) => p.id == playlistId);
    if (index == -1) return false;

    final Playlist current = _playlists[index];
    final List<Song> updatedSongs = current.songs
        .where((Song s) => s.id != songId)
        .toList();
    if (updatedSongs.length == current.songs.length) return false;
    if (_seedIds.contains(playlistId)) {
      _hasUserModifiedSeeds = true;
    }

    _playlists[index] = current.copyWith(
      songs: updatedSongs,
      updatedAt: DateTime.now(),
    );
    notifyListeners();

    if (current.isSyncedWithApi) {
      await _apiService.removeTrackFromRemotePlaylist(playlistId, songId);
    }
    return true;
  }

  /// DELETE: Exclui uma playlist definitivamente.
  Future<bool> deletePlaylist(String id) async {
    final int index = _playlists.indexWhere((Playlist p) => p.id == id);
    if (index == -1) return false;

    final Playlist removed = _playlists.removeAt(index);
    if (_seedIds.contains(id)) {
      _hasUserModifiedSeeds = true;
    }
    notifyListeners();

    if (removed.isSyncedWithApi) {
      await _apiService.deleteRemotePlaylist(id);
    }
    return true;
  }
}
