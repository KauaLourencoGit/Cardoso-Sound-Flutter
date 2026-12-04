import '../models/artist.dart';
import '../models/playlist.dart';
import '../models/song.dart';

/// Catálogo mockado de alta estabilidade usado como fallback automático
/// quando a `cardoso-sound-api` local não estiver acessível no emulador.
///
/// Todas as faixas apontam para streams MP3 públicos reais (SoundHelix),
/// compatíveis com o seed oficial da `cardoso-sound-api`.
class MockCatalogData {
  MockCatalogData._();

  static const List<Artist> artists = <Artist>[
    Artist(
      id: 'art-01',
      name: 'The Beatles',
      bio: 'Lendas do rock britânico com melodias atemporais e arranjos icônicos.',
      avatarUrl: 'https://picsum.photos/seed/artist-beatles/300/300',
      trackCount: 3,
    ),
    Artist(
      id: 'art-02',
      name: 'Billie Eilish',
      bio: 'Pop alternativo minimalista com vocais atmosféricos e graves marcantes.',
      avatarUrl: 'https://picsum.photos/seed/artist-billie/300/300',
      trackCount: 2,
    ),
    Artist(
      id: 'art-03',
      name: 'The Weeknd',
      bio: 'Synth-pop noturno, R&B moderno e atmosferas cinematográficas.',
      avatarUrl: 'https://picsum.photos/seed/artist-weeknd/300/300',
      trackCount: 2,
    ),
    Artist(
      id: 'art-04',
      name: 'Dua Lipa',
      bio: 'Disco-pop vibrante com linhas de baixo contagiantes.',
      avatarUrl: 'https://picsum.photos/seed/artist-dualipa/300/300',
      trackCount: 2,
    ),
    Artist(
      id: 'art-05',
      name: 'Lana Del Rey',
      bio: 'Dream pop nostálgico com estética cinematográfica.',
      avatarUrl: 'https://picsum.photos/seed/artist-lana/300/300',
      trackCount: 1,
    ),
    Artist(
      id: 'art-06',
      name: 'Drake',
      bio: 'Hip-hop melódico e batidas envolventes de Toronto para o mundo.',
      avatarUrl: 'https://picsum.photos/seed/artist-drake/300/300',
      trackCount: 2,
    ),
    Artist(
      id: 'art-07',
      name: 'Daft Pulse',
      bio: 'Dupla eletrônica inspirada em french house e sintetizadores analógicos.',
      avatarUrl: 'https://picsum.photos/seed/artist-daft/300/300',
      trackCount: 2,
    ),
    Artist(
      id: 'art-08',
      name: 'Miles Horizon',
      bio: 'Quarteto de jazz contemporâneo com trompete aveludado e piano quente.',
      avatarUrl: 'https://picsum.photos/seed/artist-jazz/300/300',
      trackCount: 2,
    ),
    Artist(
      id: 'art-09',
      name: 'Kyoto Rain',
      bio: 'Batidas lo-fi relaxantes para programar, estudar e criar.',
      avatarUrl: 'https://picsum.photos/seed/artist-lofi/300/300',
      trackCount: 2,
    ),
  ];

  static const List<Song> songs = <Song>[
    Song(
      id: 'trk-01',
      title: 'From Me to You - Remastered',
      artistId: 'art-01',
      artistName: 'The Beatles',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-beatles/300/300',
      album: '1 (Remastered)',
      genre: 'rock',
      durationSeconds: 372,
      coverUrl: 'https://picsum.photos/seed/cover-beatles-1/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      accentColorValue: 0xFFA82A1E,
      lyrics:
          'If there is anything that you want,\n'
          'If there is anything I can do,\n'
          'Just call on me and I will send it along,\n'
          'With love from me to you.\n\n'
          'I got everything that you want,\n'
          'Like a heart that is oh so true,\n'
          'Just call on me and I will send it along,\n'
          'With love from me to you.',
    ),
    Song(
      id: 'trk-02',
      title: 'Love Me Do - Mono / Remastered',
      artistId: 'art-01',
      artistName: 'The Beatles',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-beatles/300/300',
      album: '1 (Remastered)',
      genre: 'rock',
      durationSeconds: 425,
      coverUrl: 'https://picsum.photos/seed/cover-beatles-2/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-2.mp3',
      accentColorValue: 0xFFA82A1E,
      lyrics:
          'Love, love me do,\n'
          'You know I love you,\n'
          'I will always be true,\n'
          'So please, love me do.',
    ),
    Song(
      id: 'trk-03',
      title: 'She Loves You - Remastered',
      artistId: 'art-01',
      artistName: 'The Beatles',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-beatles/300/300',
      album: '1 (Remastered)',
      genre: 'rock',
      durationSeconds: 344,
      coverUrl: 'https://picsum.photos/seed/cover-beatles-3/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-3.mp3',
      accentColorValue: 0xFF9E2B25,
      lyrics:
          'She loves you, yeah, yeah, yeah,\n'
          'And with a love like that,\n'
          'You know you should be glad.',
    ),
    Song(
      id: 'trk-04',
      title: 'Midnight Echoes',
      artistId: 'art-02',
      artistName: 'Billie Eilish',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-billie/300/300',
      album: 'Neon Shadows',
      genre: 'pop',
      durationSeconds: 302,
      coverUrl: 'https://picsum.photos/seed/cover-billie-1/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
      accentColorValue: 0xFF1A6B4C,
      lyrics:
          'Quiet streets under amber streetlights,\n'
          'Counting footsteps in the midnight air,\n'
          'Every melody echoes softly back,\n'
          'Finding rhythm when nobody is there.',
    ),
    Song(
      id: 'trk-05',
      title: 'Ocean Lights',
      artistId: 'art-02',
      artistName: 'Billie Eilish',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-billie/300/300',
      album: 'Neon Shadows',
      genre: 'pop',
      durationSeconds: 353,
      coverUrl: 'https://picsum.photos/seed/cover-billie-2/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-5.mp3',
      accentColorValue: 0xFF155E75,
      lyrics:
          'Blue horizon meets the quiet tide,\n'
          'Soft reflections dancing side by side.',
    ),
    Song(
      id: 'trk-06',
      title: 'Blinding Skyline',
      artistId: 'art-03',
      artistName: 'The Weeknd',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-weeknd/300/300',
      album: 'After Midnight',
      genre: 'electronic',
      durationSeconds: 279,
      coverUrl: 'https://picsum.photos/seed/cover-weeknd-1/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-6.mp3',
      accentColorValue: 0xFFC23B22,
      lyrics:
          'City glowing through the windshield glass,\n'
          'Synthesizers running way too fast,\n'
          'Chasing neon till the morning breaks.',
    ),
    Song(
      id: 'trk-07',
      title: 'Starlight Drive',
      artistId: 'art-03',
      artistName: 'The Weeknd',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-weeknd/300/300',
      album: 'After Midnight',
      genre: 'pop',
      durationSeconds: 420,
      coverUrl: 'https://picsum.photos/seed/cover-weeknd-2/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-7.mp3',
      accentColorValue: 0xFF6B21A8,
      lyrics:
          'Windows down along the coastal road,\n'
          'Stereo humming in midnight gold.',
    ),
    Song(
      id: 'trk-08',
      title: 'Levitating Pulse',
      artistId: 'art-04',
      artistName: 'Dua Lipa',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-dualipa/300/300',
      album: 'Future Groove',
      genre: 'pop',
      durationSeconds: 325,
      coverUrl: 'https://picsum.photos/seed/cover-dualipa-1/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-8.mp3',
      accentColorValue: 0xFFD946EF,
      lyrics:
          'Glitter on the floor, bassline taking flight,\n'
          'Dancing through the galaxy all night.',
    ),
    Song(
      id: 'trk-09',
      title: 'Disco Horizon',
      artistId: 'art-04',
      artistName: 'Dua Lipa',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-dualipa/300/300',
      album: 'Future Groove',
      genre: 'electronic',
      durationSeconds: 389,
      coverUrl: 'https://picsum.photos/seed/cover-dualipa-2/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-9.mp3',
      accentColorValue: 0xFF0D73EC,
      lyrics:
          'Turn the volume up and let it spin,\n'
          'Every chorus pulls the summer in.',
    ),
    Song(
      id: 'trk-10',
      title: 'Golden California',
      artistId: 'art-05',
      artistName: 'Lana Del Rey',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-lana/300/300',
      album: 'Sunset Boulevard',
      genre: 'rock',
      durationSeconds: 407,
      coverUrl: 'https://picsum.photos/seed/cover-lana-1/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-10.mp3',
      accentColorValue: 0xFFB45309,
      lyrics:
          'Palm trees swaying in the amber glow,\n'
          'Vintage radio playing sweet and slow.',
    ),
    Song(
      id: 'trk-11',
      title: 'Toronto Nights',
      artistId: 'art-06',
      artistName: 'Drake',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-drake/300/300',
      album: 'Northside Stories',
      genre: 'hip-hop',
      durationSeconds: 365,
      coverUrl: 'https://picsum.photos/seed/cover-drake-1/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-11.mp3',
      accentColorValue: 0xFFD8611B,
      lyrics:
          'Late night studio, skyline in the rain,\n'
          'Writing every chapter on the midnight train.',
    ),
    Song(
      id: 'trk-12',
      title: '808 Telemetry',
      artistId: 'art-06',
      artistName: 'Drake',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-drake/300/300',
      album: 'Northside Stories',
      genre: 'hip-hop',
      durationSeconds: 318,
      coverUrl: 'https://picsum.photos/seed/cover-drake-2/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-12.mp3',
      accentColorValue: 0xFF9A3412,
      lyrics:
          'Heavy sub-bass rolling through the night,\n'
          'Focus locked in till the morning light.',
    ),
    Song(
      id: 'trk-13',
      title: 'Analog Circuit',
      artistId: 'art-07',
      artistName: 'Daft Pulse',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-daft/300/300',
      album: 'Discovery Lab',
      genre: 'electronic',
      durationSeconds: 348,
      coverUrl: 'https://picsum.photos/seed/cover-daft-1/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-13.mp3',
      accentColorValue: 0xFF0369A1,
      lyrics:
          'Instrumental eletrônico com vocoder e arpejos analógicos.\n'
          'Energia contínua para pista e foco profundo.',
    ),
    Song(
      id: 'trk-14',
      title: 'Hyperdrive 99',
      artistId: 'art-07',
      artistName: 'Daft Pulse',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-daft/300/300',
      album: 'Discovery Lab',
      genre: 'electronic',
      durationSeconds: 374,
      coverUrl: 'https://picsum.photos/seed/cover-daft-2/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-14.mp3',
      accentColorValue: 0xFF1D4ED8,
      lyrics:
          'Pulso eletrônico em 124 BPM com sintetizadores retrô-futuristas.',
    ),
    Song(
      id: 'trk-15',
      title: 'Blue Velvet Quartet',
      artistId: 'art-08',
      artistName: 'Miles Horizon',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-jazz/300/300',
      album: 'Midnight Club Sessions',
      genre: 'jazz',
      durationSeconds: 430,
      coverUrl: 'https://picsum.photos/seed/cover-jazz-1/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-15.mp3',
      accentColorValue: 0xFF7E22CE,
      lyrics:
          'Sessão instrumental de jazz com piano Rhodes, contrabaixo acústico e trompete.',
    ),
    Song(
      id: 'trk-16',
      title: 'Rainy Saxophone',
      artistId: 'art-08',
      artistName: 'Miles Horizon',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-jazz/300/300',
      album: 'Midnight Club Sessions',
      genre: 'jazz',
      durationSeconds: 392,
      coverUrl: 'https://picsum.photos/seed/cover-jazz-2/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-16.mp3',
      accentColorValue: 0xFF5B21B6,
      lyrics:
          'Improviso suave de saxofone tenor para noites chuvosas.',
    ),
    Song(
      id: 'trk-17',
      title: 'Coffee & Flutter',
      artistId: 'art-09',
      artistName: 'Kyoto Rain',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-lofi/300/300',
      album: 'Study Beats Vol. 2',
      genre: 'lo-fi',
      durationSeconds: 295,
      coverUrl: 'https://picsum.photos/seed/cover-lofi-1/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
      accentColorValue: 0xFF0E5A68,
      lyrics:
          'Batida lo-fi com textura de vinil e acordes quentes para sessões de estudo.',
    ),
    Song(
      id: 'trk-18',
      title: 'Late Night Compile',
      artistId: 'art-09',
      artistName: 'Kyoto Rain',
      artistAvatarUrl: 'https://picsum.photos/seed/artist-lofi/300/300',
      album: 'Study Beats Vol. 2',
      genre: 'lo-fi',
      durationSeconds: 312,
      coverUrl: 'https://picsum.photos/seed/cover-lofi-2/500/500',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-4.mp3',
      accentColorValue: 0xFF115E59,
      lyrics:
          'Ambiente tranquilo de chuva fina e sintetizador analógico.',
    ),
  ];

  /// Playlists iniciais inspiradas na tela de Perfil/Biblioteca do Figma
  /// para que o CRUD nunca abra vazio durante a apresentação.
  static List<Playlist> initialPlaylists(List<Song> catalog) {
    final List<Song> source = catalog.isNotEmpty ? catalog : songs;
    List<Song> pick(List<int> indices) {
      final List<Song> picked = <Song>[];
      final Set<String> seen = <String>{};
      for (final int i in indices) {
        if (source.isEmpty) break;
        final Song candidate = source[i % source.length];
        if (seen.add(candidate.id)) {
          picked.add(candidate);
        }
      }
      return picked;
    }

    final List<Song> mixSongs = pick(<int>[0, 1, 2, 9]);
    final List<Song> roadtripSongs = pick(<int>[5, 6, 7, 10, 12]);
    final List<Song> studySongs = pick(<int>[16, 17, 14, 15, 3]);

    final DateTime now = DateTime.now();
    return <Playlist>[
      Playlist(
        id: 'pl-01',
        name: '1 (Remastered) Mix',
        description:
            'Clássicos inesquecíveis de rock e pop selecionados no Cardoso Sound.',
        coverUrl: mixSongs.isNotEmpty ? mixSongs.first.coverUrl : null,
        accentColorValue: 0xFFA82A1E,
        songs: mixSongs,
        likesCount: 12,
        createdAt: now.subtract(const Duration(days: 14)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
      Playlist(
        id: 'pl-02',
        name: 'Roadtrip',
        description:
            'Trilha sonora perfeita para pegar a estrada com o som no máximo.',
        coverUrl:
            roadtripSongs.isNotEmpty ? roadtripSongs.first.coverUrl : null,
        accentColorValue: 0xFFD8611B,
        songs: roadtripSongs,
        likesCount: 7,
        createdAt: now.subtract(const Duration(days: 9)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
      Playlist(
        id: 'pl-03',
        name: 'Study & Focus',
        description:
            'Lo-Fi, jazz suave e batidas calmas para estudar e programar.',
        coverUrl: studySongs.isNotEmpty ? studySongs.first.coverUrl : null,
        accentColorValue: 0xFF0E5A68,
        songs: studySongs,
        likesCount: 5,
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now,
      ),
    ];
  }
}
