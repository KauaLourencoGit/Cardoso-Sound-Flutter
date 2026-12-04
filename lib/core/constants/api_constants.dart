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
  static String? _customBaseUrl;

  static String get defaultBaseUrl {
    if (_envApiUrl.isNotEmpty) {
      return _normalizeBaseUrl(_envApiUrl);
    }
    if (kIsWeb) {
      return 'http://localhost:$defaultPort';
    }
    return Platform.isAndroid
        ? 'http://10.0.2.2:$defaultPort'
        : 'http://localhost:$defaultPort';
  }

  static String get baseUrl {
    if (_customBaseUrl != null && _customBaseUrl!.isNotEmpty) {
      return _customBaseUrl!;
    }
    return defaultBaseUrl;
  }

  static bool get hasCustomBaseUrl =>
      _customBaseUrl != null && _customBaseUrl!.isNotEmpty;

  /// Permite configurar ou resetar a URL base da API em tempo de execução
  /// (útil para alternar entre emulador, IP da rede local ou servidor hospedado).
  static void setCustomBaseUrl(String? url) {
    final String trimmed = url?.trim() ?? '';
    if (trimmed.isEmpty) {
      _customBaseUrl = null;
      return;
    }
    final String withScheme =
        trimmed.startsWith('http://') || trimmed.startsWith('https://')
        ? trimmed
        : 'http://$trimmed';
    _customBaseUrl = _normalizeBaseUrl(withScheme);
  }

  static String _normalizeBaseUrl(String url) {
    String cleaned = url.trim();
    while (cleaned.endsWith('/')) {
      cleaned = cleaned.substring(0, cleaned.length - 1);
    }
    return cleaned;
  }

  /// Normaliza URLs de mídia (`audioUrl`, `coverUrl`, `avatarUrl`) vindas da API:
  /// - Converte caminhos relativos (`/uploads/...`) em URL absoluta usando [baseUrl].
  /// - Reescreve `localhost`/`127.0.0.1` para o host de [baseUrl] (ex: `10.0.2.2`
  ///   no Android Emulator ou IP da rede local em dispositivo físico).
  static String? resolveMediaUrl(String? rawUrl) {
    final String trimmed = rawUrl?.trim() ?? '';
    if (trimmed.isEmpty) return null;

    if (trimmed.startsWith('/')) {
      return '$baseUrl$trimmed';
    }

    final Uri? parsed = Uri.tryParse(trimmed);
    if (parsed == null || !parsed.hasScheme) {
      return '$baseUrl/$trimmed';
    }

    final String host = parsed.host.toLowerCase();
    final bool isLoopback =
        host == 'localhost' || host == '127.0.0.1' || host == '0.0.0.0';
    if (isLoopback) {
      final Uri? baseUri = Uri.tryParse(baseUrl);
      if (baseUri != null && baseUri.hasAuthority && baseUri.host != host) {
        final Uri rewritten = Uri(
          scheme: baseUri.scheme,
          userInfo: baseUri.userInfo,
          host: baseUri.host,
          port: baseUri.hasPort ? baseUri.port : null,
          path: parsed.path,
          query: parsed.hasQuery ? parsed.query : null,
          fragment: parsed.hasFragment ? parsed.fragment : null,
        );
        return rewritten.toString();
      }
    }

    return trimmed;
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

  static const Duration requestTimeout = Duration(seconds: 8);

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
