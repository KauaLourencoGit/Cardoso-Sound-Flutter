import 'package:flutter_test/flutter_test.dart';
import 'package:cardoso_sound/core/utils/duration_formatter.dart';
import 'package:cardoso_sound/models/playlist.dart';
import 'package:cardoso_sound/models/song.dart';
import 'package:cardoso_sound/providers/playlist_provider.dart';
import 'package:cardoso_sound/services/api_service.dart';
import 'package:cardoso_sound/services/mock_catalog_data.dart';

void main() {
  group('PlaylistProvider CRUD', () {
    late PlaylistProvider provider;

    setUp(() {
      provider = PlaylistProvider(
        apiService: ApiService(),
        seedCatalog: MockCatalogData.songs,
      );
    });

    test('inicia com playlists mockadas para não abrir vazia', () {
      expect(provider.playlists.length, greaterThanOrEqualTo(3));
    });

    test('CREATE e READ: cria playlist com músicas iniciais', () async {
      final int initialCount = provider.playlists.length;
      final List<Song> initialSongs = MockCatalogData.songs.take(2).toList();

      final Playlist created = await provider.createPlaylist(
        name: 'Treino V2',
        description: 'Playlist de teste do CRUD',
        initialSongs: initialSongs,
      );

      expect(provider.playlists.length, initialCount + 1);
      expect(provider.getById(created.id)?.name, 'Treino V2');
      expect(provider.getById(created.id)?.trackCount, 2);
    });

    test('UPDATE: edita nome, descrição e adiciona/remove músicas', () async {
      final Playlist created = await provider.createPlaylist(name: 'Original');
      final Song song = MockCatalogData.songs.first;

      await provider.updatePlaylist(
        id: created.id,
        name: 'Atualizada',
        description: 'Nova descrição',
      );
      expect(provider.getById(created.id)?.name, 'Atualizada');
      expect(provider.getById(created.id)?.description, 'Nova descrição');

      final bool added = await provider.addSongToPlaylist(created.id, song);
      expect(added, isTrue);
      expect(provider.getById(created.id)?.trackCount, 1);

      // Evita duplicata da mesma música
      final bool addedAgain = await provider.addSongToPlaylist(created.id, song);
      expect(addedAgain, isFalse);

      final bool removed = await provider.removeSongFromPlaylist(
        created.id,
        song.id,
      );
      expect(removed, isTrue);
      expect(provider.getById(created.id)?.trackCount, 0);
    });

    test('DELETE: exclui playlist existente', () async {
      final Playlist created = await provider.createPlaylist(name: 'Temporária');
      final bool deleted = await provider.deletePlaylist(created.id);

      expect(deleted, isTrue);
      expect(provider.getById(created.id), isNull);
    });
  });

  group('Modelos e Utilitários', () {
    test('Song.fromJson faz parse do contrato oficial da cardoso-sound-api', () {
      final Song song = Song.fromJson(<String, dynamic>{
        'id': 'uuid-123',
        'title': 'From Me to You',
        'album': '1 (Remastered)',
        'genre': 'rock',
        'durationSeconds': 195,
        'coverUrl': 'https://example.com/cover.jpg',
        'audioUrl': 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
        'artist': <String, dynamic>{
          'id': 'art-uuid',
          'name': 'The Beatles',
          'avatarUrl': 'https://example.com/avatar.jpg',
        },
      });

      expect(song.id, 'uuid-123');
      expect(song.artistName, 'The Beatles');
      expect(song.durationSeconds, 195);
      expect(song.genre, 'rock');
    });

    test('DurationFormatter formata tempo decorrido e restante', () {
      expect(DurationFormatter.format(const Duration(seconds: 38)), '0:38');
      expect(
        DurationFormatter.formatRemaining(
          const Duration(seconds: 38),
          const Duration(seconds: 116),
        ),
        '-1:18',
      );
    });
  });
}
