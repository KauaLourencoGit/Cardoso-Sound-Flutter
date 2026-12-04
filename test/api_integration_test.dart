import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:cardoso_sound/core/constants/api_constants.dart';
import 'package:cardoso_sound/models/playlist.dart';
import 'package:cardoso_sound/models/song.dart';
import 'package:cardoso_sound/providers/catalog_provider.dart';
import 'package:cardoso_sound/providers/playlist_provider.dart';
import 'package:cardoso_sound/services/api_service.dart';

void main() {
  tearDown(() {
    ApiConstants.setCustomBaseUrl(null);
  });

  group('ApiConstants.resolveMediaUrl', () {
    test('resolve caminhos relativos usando baseUrl atual', () {
      ApiConstants.setCustomBaseUrl('http://10.0.2.2:3000/');
      expect(
        ApiConstants.resolveMediaUrl('/uploads/track-1.mp3'),
        'http://10.0.2.2:3000/uploads/track-1.mp3',
      );
    });

    test('reescreve localhost para o host de baseUrl (Android Emulator)', () {
      ApiConstants.setCustomBaseUrl('http://10.0.2.2:3000');
      expect(
        ApiConstants.resolveMediaUrl('http://localhost:3000/audio/song.mp3'),
        'http://10.0.2.2:3000/audio/song.mp3',
      );
    });

    test('reescreve localhost para HTTPS sem vazar porta local', () {
      ApiConstants.setCustomBaseUrl('https://api.cardososound.app');
      expect(
        ApiConstants.resolveMediaUrl('http://localhost:3000/covers/1.jpg'),
        'https://api.cardososound.app/covers/1.jpg',
      );
    });

    test('preserva URLs externas como SoundHelix', () {
      ApiConstants.setCustomBaseUrl('http://10.0.2.2:3000');
      const String external =
          'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3';
      expect(ApiConstants.resolveMediaUrl(external), external);
    });
  });

  group('Integração API -> CatalogProvider e PlaylistProvider', () {
    test('carrega faixas reais da API e atualiza tocadas recentemente e playlists', () async {
      ApiConstants.setCustomBaseUrl('http://10.0.2.2:3000');

      final MockClient mockClient = MockClient((http.Request request) async {
        if (request.url.path == '/api/v1/tracks') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'api-trk-1',
                  'title': 'API Song One',
                  'album': 'API Album',
                  'genre': <String, dynamic>{'slug': 'rock', 'name': 'Rock'},
                  'durationSeconds': 200,
                  'coverUrl': '/covers/1.jpg',
                  'audioUrl': 'http://localhost:3000/audio/1.mp3',
                  'artist': <String, dynamic>{
                    'id': 'api-art-1',
                    'name': 'API Band',
                    'avatarUrl': '/avatars/1.jpg',
                  },
                },
                <String, dynamic>{
                  'id': 'api-trk-2',
                  'title': 'API Song Two',
                  'album': 'API Album',
                  'genre': 'indie',
                  'duration': 185,
                  'coverUrl': 'https://cdn.example.com/2.jpg',
                  'audioUrl': 'https://cdn.example.com/2.mp3',
                  'artist': <String, dynamic>{
                    'id': 'api-art-2',
                    'name': 'Indie Singer',
                  },
                },
              ],
            }),
            200,
            headers: const <String, String>{'content-type': 'application/json'},
          );
        }
        if (request.url.path == '/api/v1/artists') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'api-art-1',
                  'name': 'API Band',
                  'avatarUrl': '/avatars/1.jpg',
                  'trackCount': 1,
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/genres') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'data': <String>['rock', 'indie'],
            }),
            200,
          );
        }
        return http.Response('Not Found', 404);
      });

      final ApiService api = ApiService(client: mockClient);
      final CatalogProvider catalog = CatalogProvider(apiService: api);
      final PlaylistProvider playlists = PlaylistProvider(apiService: api);

      final bool connected = await catalog.loadCatalog();
      await playlists.syncWithCatalog(catalog.songs, isFromApi: connected);

      expect(connected, isTrue);
      expect(catalog.isConnectedToApi, isTrue);
      expect(catalog.songs.length, 2);
      expect(catalog.songs.first.id, 'api-trk-1');
      expect(
        catalog.songs.first.audioUrl,
        'http://10.0.2.2:3000/audio/1.mp3',
      );
      expect(
        catalog.songs.first.coverUrl,
        'http://10.0.2.2:3000/covers/1.jpg',
      );
      // Tocadas recentemente agora usa as faixas reais da API (não mais o mock)
      expect(catalog.recentlyPlayed.first.id, 'api-trk-1');
      // Gênero extra vindo da API entra na lista de gêneros
      expect(catalog.genres, contains('indie'));
      // Playlists iniciais também passam a conter músicas da API
      expect(
        playlists.playlists.first.songs.every(
          (Song s) => s.id.startsWith('api-trk-'),
        ),
        isTrue,
      );
    });

    test('autentica via Better Auth e sincroniza playlists e favoritos remotos', () async {
      ApiConstants.setCustomBaseUrl('http://localhost:3000');

      final MockClient mockClient = MockClient((http.Request request) async {
        if (request.url.path == '/api/auth/sign-in/email') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'token': 'jwt-demo-token',
              'user': <String, dynamic>{
                'name': 'Kauã',
                'email': 'kaua@cardososound.app',
              },
            }),
            200,
            headers: const <String, String>{
              'set-cookie':
                  'better-auth.session_token=sess123; Path=/; HttpOnly',
            },
          );
        }
        if (request.url.path == '/api/v1/tracks') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'api-trk-9',
                  'title': 'Auth Song',
                  'genre': 'pop',
                  'durationSeconds': 210,
                  'audioUrl': 'https://cdn.example.com/auth.mp3',
                  'artist': <String, dynamic>{
                    'id': 'api-art-9',
                    'name': 'Auth Artist',
                  },
                },
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/favorites') {
          expect(request.headers['Authorization'], 'Bearer jwt-demo-token');
          expect(
            request.headers['Cookie'],
            contains('better-auth.session_token=sess123'),
          );
          return http.Response(
            jsonEncode(<String, dynamic>{
              'data': <Map<String, dynamic>>[
                <String, dynamic>{'trackId': 'api-trk-9'},
              ],
            }),
            200,
          );
        }
        if (request.url.path == '/api/v1/playlists') {
          return http.Response(
            jsonEncode(<String, dynamic>{
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'id': 'remote-pl-1',
                  'name': 'Minha Playlist na API',
                  'description': 'Sincronizada',
                  'tracks': <Map<String, dynamic>>[
                    <String, dynamic>{
                      'track': <String, dynamic>{
                        'id': 'api-trk-9',
                        'title': 'Auth Song',
                        'genre': 'pop',
                        'durationSeconds': 210,
                        'audioUrl': 'https://cdn.example.com/auth.mp3',
                        'artist': <String, dynamic>{
                          'id': 'api-art-9',
                          'name': 'Auth Artist',
                        },
                      },
                    },
                  ],
                },
              ],
            }),
            200,
          );
        }
        return http.Response('{}', 404);
      });

      final ApiService api = ApiService(client: mockClient);
      final AuthResult auth = await api.signIn(
        email: 'kaua@cardososound.app',
        password: 'secret',
      );
      expect(auth.success, isTrue);
      expect(api.isAuthenticated, isTrue);

      final CatalogProvider catalog = CatalogProvider(apiService: api);
      final PlaylistProvider playlists = PlaylistProvider(apiService: api);
      final bool connected = await catalog.loadCatalog();
      await playlists.syncWithCatalog(catalog.songs, isFromApi: connected);

      expect(catalog.isLiked('api-trk-9'), isTrue);
      expect(playlists.playlists.length, 1);
      final Playlist remotePl = playlists.playlists.first;
      expect(remotePl.id, 'remote-pl-1');
      expect(remotePl.isSyncedWithApi, isTrue);
      expect(remotePl.songs.first.title, 'Auth Song');
    });

    test('faz fallback offline com mensagem de diagnóstico quando API está fora', () async {
      final MockClient failingClient = MockClient((http.Request _) async {
        throw Exception('Connection refused');
      });

      final ApiService api = ApiService(client: failingClient);
      final CatalogProvider catalog = CatalogProvider(apiService: api);
      final bool connected = await catalog.loadCatalog();

      expect(connected, isFalse);
      expect(catalog.isConnectedToApi, isFalse);
      expect(catalog.songs, isNotEmpty);
      expect(catalog.lastConnectionError, contains('conexão recusada'));
    });
  });
}
