import 'package:flutter/foundation.dart';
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
  final Set<String> _likedSongIds = <String>{'trk-01', 'trk-04', 'trk-06', 'trk-17'};
  final Set<String> _favoriteArtistIds = <String>{'art-01', 'art-02', 'art-03'};
  final List<Song> _recentlyPlayed = <Song>[];

  bool _isLoading = false;
  bool _isConnectedToApi = false;
  String _userName = 'Cardoso Listener';
  String _userEmail = 'demo@cardososound.app';

  CatalogProvider({required ApiService apiService}) : _apiService = apiService {
    _recentlyPlayed.addAll(_songs.take(6));
  }

  List<Song> get songs => List<Song>.unmodifiable(_songs);
  List<Artist> get artists => List<Artist>.unmodifiable(_artists);
  List<Song> get recentlyPlayed => List<Song>.unmodifiable(_recentlyPlayed);
  Set<String> get likedSongIds => Set<String>.unmodifiable(_likedSongIds);
  Set<String> get favoriteArtistIds =>
      Set<String>.unmodifiable(_favoriteArtistIds);

  bool get isLoading => _isLoading;
  bool get isConnectedToApi => _isConnectedToApi;
  String get userName => _userName;
  String get userEmail => _userEmail;

  List<Song> get likedSongs =>
      _songs.where((Song s) => _likedSongIds.contains(s.id)).toList();

  List<Song> get featuredSongs {
    if (_favoriteArtistIds.isEmpty) {
      return _songs.take(8).toList();
    }
    final List<Song> preferred = _songs
        .where((Song s) => _favoriteArtistIds.contains(s.artistId))
        .toList();
    final List<Song> others = _songs
        .where((Song s) => !_favoriteArtistIds.contains(s.artistId))
        .toList();
    return <Song>[...preferred, ...others].take(10).toList();
  }

  Future<void> loadCatalog() async {
    _isLoading = true;
    notifyListeners();

    final CatalogFetchResult result = await _apiService.fetchCatalog();
    _songs = result.songs;
    _artists = result.artists;
    _isConnectedToApi = result.isFromApi;

    if (_recentlyPlayed.isEmpty && _songs.isNotEmpty) {
      _recentlyPlayed.addAll(_songs.take(6));
    }

    _isLoading = false;
    notifyListeners();
  }

  bool isLiked(String songId) => _likedSongIds.contains(songId);

  void toggleLike(Song song) {
    if (_likedSongIds.contains(song.id)) {
      _likedSongIds.remove(song.id);
    } else {
      _likedSongIds.add(song.id);
    }
    notifyListeners();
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
