import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// Configurações de rede e rotas da `cardoso-sound-api`.
///
/// Por padrão, detecta automaticamente o emulador Android (`10.0.2.2:3000`)
/// ou iOS Simulator / Desktop / Web (`localhost:3000`).
/// Pode ser sobrescrita em tempo de compilação com:
/// `flutter run --dart-define=API_URL=http://192.168.0.10:3000`
class ApiConstants {
  ApiConstants._();

  static const int defaultPort = 3000;
  static const String _envApiUrl = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_envApiUrl.isNotEmpty) {
      return _envApiUrl.endsWith('/')
          ? _envApiUrl.substring(0, _envApiUrl.length - 1)
          : _envApiUrl;
    }
    if (kIsWeb) {
      return 'http://localhost:$defaultPort';
    }
    return Platform.isAndroid
        ? 'http://10.0.2.2:$defaultPort'
        : 'http://localhost:$defaultPort';
  }

  static const String apiPrefix = '/api/v1';
  static const String authPrefix = '/api/auth';

  // Catálogo público
  static String get tracksEndpoint => '$baseUrl$apiPrefix/tracks';
  static String get artistsEndpoint => '$baseUrl$apiPrefix/artists';
  static String get genresEndpoint => '$baseUrl$apiPrefix/genres';

  // Autenticação (Better Auth)
  static String get signInEndpoint => '$baseUrl$authPrefix/sign-in/email';
  static String get signUpEndpoint => '$baseUrl$authPrefix/sign-up/email';
  static String get signOutEndpoint => '$baseUrl$authPrefix/sign-out';

  // Biblioteca autenticada
  static String get playlistsEndpoint => '$baseUrl$apiPrefix/playlists';
  static String get favoritesEndpoint => '$baseUrl$apiPrefix/favorites';
  static String get healthEndpoint => '$baseUrl/health';

  static const Duration requestTimeout = Duration(seconds: 4);

  /// Os 6 slugs oficiais de gênero da `cardoso-sound-api`.
  static const List<String> officialGenres = <String>[
    'rock',
    'pop',
    'electronic',
    'hip-hop',
    'jazz',
    'lo-fi',
  ];
}
