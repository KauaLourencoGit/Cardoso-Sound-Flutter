import 'dart:async';
import 'package:flutter/foundation.dart';
import '../core/constants/api_constants.dart';
import '../models/artist.dart';
import '../models/song.dart';
import '../services/api_service.dart';
import '../services/mock_catalog_data.dart';

/// Provider responsável pelo catálogo musical, artistas, músicas curtidas,
/// histórico de tocadas recentemente e perfil do usuário.
class CatalogProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<Song> _songs = List<Song>.from(MockCatalogData.songs);
  List<Artist> _artists = List<Artist>.from(MockCatalogData.artists);
  List<String> _genres = List<String>.from(ApiConstants.officialGenres);
  final Set<String> _likedSongIds = <String>{
    'trk-01',
    'trk-04',
    'trk-06',
    'trk-17',
  };
  final Set<String> _favoriteArtistIds = <String>{'art-01', 'art-02', 'art-03'};
  final List<Song> _recentlyPlayed = <Song>[];

  bool _hasUserPlayed = false;
  bool _isLoading = false;
  bool _isConnectedToApi = false;
  String? _lastConnectionError;
  String _userName = 'Cardoso Listener';
  String _userEmail = 'demo@cardososound.app';

  CatalogProvider({required ApiService apiService}) : _apiService = apiService {
    _recentlyPlayed.addAll(_songs.take(6));
  }

  List<Song> get songs => List<Song>.unmodifiable(_songs);
  List<Artist> get artists => List<Artist>.unmodifiable(_artists);
  List<String> get genres => List<String>.unmodifiable(_genres);
  List<Song> get recentlyPlayed => List<Song>.unmodifiable(_recentlyPlayed);
  Set<String> get likedSongIds => Set<String>.unmodifiable(_likedSongIds);
  Set<String> get favoriteArtistIds =>
      Set<String>.unmodifiable(_favoriteArtistIds);

  bool get isLoading => _isLoading;
  bool get isConnectedToApi => _isConnectedToApi;
  String? get lastConnectionError => _lastConnectionError;
  String get apiBaseUrl => ApiConstants.baseUrl;
  String get userName => _userName;
  String get userEmail => _userEmail;

  List<Song> get likedSongs =>
      _songs.where((Song s) => _likedSongIds.contains(s.id)).toList();

  List<Song> get featuredSongs {
    if (_favoriteArtistIds.isEmpty) {
      return _songs.take(10).toList();
    }
    final List<Song> preferred = _songs
        .where((Song s) => _favoriteArtistIds.contains(s.artistId))
        .toList();
    final List<Song> others = _songs
        .where((Song s) => !_favoriteArtistIds.contains(s.artistId))
        .toList();
    return <Song>[...preferred, ...others].take(10).toList();
  }

  Future<bool> loadCatalog() async {
    _isLoading = true;
    notifyListeners();

    final CatalogFetchResult result = await _apiService.fetchCatalog();
    _songs = result.songs;
    _artists = result.artists;
    _genres = result.genres;
    _isConnectedToApi = result.isFromApi;
    _lastConnectionError = result.errorMessage;

    final Map<String, Song> songById = <String, Song>{
      for (final Song s in _songs) s.id: s,
    };
    final Set<String> validArtistIds = _artists.map((Artist a) => a.id).toSet();

    // Atualiza "Tocadas recentemente" para refletir as faixas reais da API
    // em vez de manter as faixas mockadas do construtor.
    if (!_hasUserPlayed) {
      _recentlyPlayed
        ..clear()
        ..addAll(_songs.take(6));
    } else {
      final List<Song> refreshedRecent = _recentlyPlayed
          .map((Song s) => songById[s.id])
          .whereType<Song>()
          .toList();
      _recentlyPlayed
        ..clear()
        ..addAll(
          refreshedRecent.isNotEmpty ? refreshedRecent : _songs.take(6),
        );
    }

    // Remove IDs órfãos do mock quando o catálogo real da API é carregado.
    _favoriteArtistIds.removeWhere((String id) => !validArtistIds.contains(id));

    if (_isConnectedToApi && _apiService.isAuthenticated) {
      final Set<String>? remoteFavorites = await _apiService
          .fetchRemoteFavorites();
      if (remoteFavorites != null) {
        _likedSongIds
          ..clear()
          ..addAll(remoteFavorites);
      } else {
        _likedSongIds.removeWhere((String id) => !songById.containsKey(id));
      }
    } else if (_isConnectedToApi) {
      _likedSongIds.removeWhere((String id) => !songById.containsKey(id));
    }

    _isLoading = false;
    notifyListeners();
    return _isConnectedToApi;
  }

  bool isLiked(String songId) => _likedSongIds.contains(songId);

  void toggleLike(Song song) {
    final bool wasLiked = _likedSongIds.contains(song.id);
    if (wasLiked) {
      _likedSongIds.remove(song.id);
    } else {
      _likedSongIds.add(song.id);
    }
    notifyListeners();

    if (_isConnectedToApi && _apiService.isAuthenticated) {
      if (wasLiked) {
        unawaited(_apiService.removeRemoteFavorite(song.id));
      } else {
        unawaited(_apiService.addRemoteFavorite(song.id));
      }
    }
  }

  void toggleFavoriteArtist(String artistId) {
    if (_favoriteArtistIds.contains(artistId)) {
      _favoriteArtistIds.remove(artistId);
    } else {
      _favoriteArtistIds.add(artistId);
    }
    notifyListeners();
  }

  void setFavoriteArtists(Set<String> artistIds) {
    _favoriteArtistIds
      ..clear()
      ..addAll(artistIds);
    notifyListeners();
  }

  void recordRecentlyPlayed(Song song) {
    _hasUserPlayed = true;
    _recentlyPlayed.removeWhere((Song s) => s.id == song.id);
    _recentlyPlayed.insert(0, song);
    if (_recentlyPlayed.length > 10) {
      _recentlyPlayed.removeLast();
    }
    notifyListeners();
  }

  void updateUserProfile({required String name, String? email}) {
    if (name.trim().isNotEmpty) {
      _userName = name.trim();
    }
    if (email != null && email.trim().isNotEmpty) {
      _userEmail = email.trim();
    }
    notifyListeners();
  }

  List<Song> searchSongs(String query, {String? genre}) {
    final String normalizedQuery = query.trim().toLowerCase();
    return _songs.where((Song song) {
      final bool matchesGenre =
          genre == null ||
          genre.isEmpty ||
          song.genre.toLowerCase() == genre.toLowerCase();
      final bool matchesQuery =
          normalizedQuery.isEmpty ||
          song.title.toLowerCase().contains(normalizedQuery) ||
          song.artistName.toLowerCase().contains(normalizedQuery) ||
          song.album.toLowerCase().contains(normalizedQuery);
      return matchesGenre && matchesQuery;
    }).toList();
  }

  List<Song> songsByArtist(String artistId) {
    return _songs.where((Song s) => s.artistId == artistId).toList();
  }

  int countByGenre(String genre) {
    return _songs
        .where((Song s) => s.genre.toLowerCase() == genre.toLowerCase())
        .length;
  }
}
