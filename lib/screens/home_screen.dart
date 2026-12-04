import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../models/artist.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../providers/audio_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/api_connection_sheet.dart';
import '../widgets/artwork_image.dart';
import '../widgets/playlist_card.dart';
import '../widgets/playlist_form_sheet.dart';
import 'liked_songs_screen.dart';
import 'playlist_detail_screen.dart';

/// Tela Home (Início): saudação dinâmica, grade 2x3 de acessos rápidos e carrosséis horizontais.
class HomeScreen extends StatelessWidget {
  final VoidCallback? onOpenLibraryTab;

  const HomeScreen({super.key, this.onOpenLibraryTab});

  String _dynamicGreeting() {
    final int hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Bom dia';
    if (hour >= 12 && hour < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  Future<void> _syncAll(BuildContext context) async {
    final CatalogProvider catalog = context.read<CatalogProvider>();
    final PlaylistProvider playlists = context.read<PlaylistProvider>();
    final bool connected = await catalog.loadCatalog();
    await playlists.syncWithCatalog(catalog.songs, isFromApi: connected);
  }

  @override
  Widget build(BuildContext context) {
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final PlaylistProvider playlistProvider = context.watch<PlaylistProvider>();
    final AudioProvider audio = context.watch<AudioProvider>();

    final List<Playlist> playlists = playlistProvider.playlists;
    final List<Song> recentlyPlayed = catalog.recentlyPlayed;
    final List<Song> featuredSongs = catalog.featuredSongs;
    final List<Artist> artists = catalog.artists;

    // Monta até 6 itens para a grade 2x3 de acessos rápidos
    final List<Widget> quickTiles = <Widget>[
      QuickAccessTile(
        title: 'Músicas Curtidas',
        imageUrl: null,
        accentColor: AppColors.likedPurple,
        fallbackIcon: Icons.favorite_rounded,
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const LikedSongsScreen()),
          );
        },
      ),
    ];

    for (final Playlist playlist in playlists.take(3)) {
      quickTiles.add(
        QuickAccessTile(
          title: playlist.name,
          imageUrl: playlist.displayCoverUrl,
          accentColor: playlist.accentColor,
          fallbackIcon: Icons.queue_music_rounded,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PlaylistDetailScreen(playlistId: playlist.id),
              ),
            );
          },
        ),
      );
    }

    for (final Song song in featuredSongs) {
      if (quickTiles.length >= 6) break;
      quickTiles.add(
        QuickAccessTile(
          title: song.title,
          imageUrl: song.coverUrl,
          accentColor: song.accentColor,
          onTap: () {
            catalog.recordRecentlyPlayed(song);
            audio.playSong(
              song,
              queue: featuredSongs,
              contextName: 'Acesso Rápido',
            );
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.brandOrange,
        backgroundColor: AppColors.surfaceElevated,
        onRefresh: () => _syncAll(context),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: <Widget>[
            // Cabeçalho com gradiente sutil + saudação dinâmica + status da API
            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomCenter,
                    colors: <Color>[
                      AppColors.brandOrange.withAlpha(65),
                      AppColors.background,
                    ],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    _dynamicGreeting(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  GestureDetector(
                                    onTap: () =>
                                        ApiConnectionSheet.show(context),
                                    behavior: HitTestBehavior.opaque,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 2,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Container(
                                            width: 7,
                                            height: 7,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              color: catalog.isConnectedToApi
                                                  ? AppColors.spotifyGreen
                                                  : AppColors.brandOrange,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Text(
                                              catalog.isConnectedToApi
                                                  ? 'API Cardoso Sound conectada'
                                                  : 'Catálogo offline pronto',
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                color: AppColors.textSecondary,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          const Icon(
                                            Icons.tune_rounded,
                                            size: 13,
                                            color: AppColors.textMuted,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _syncAll(context),
                              tooltip: 'Sincronizar catálogo',
                              icon: catalog.isLoading
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.brandOrange,
                                      ),
                                    )
                                  : const Icon(
                                      Icons.refresh_rounded,
                                      color: Colors.white,
                                    ),
                            ),
                            GestureDetector(
                              onTap: onOpenLibraryTab,
                              child: const CircleAvatar(
                                radius: 18,
                                backgroundColor: AppColors.profileTeal,
                                child: Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 18),

                        // Grade 2x3 de acessos rápidos
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: quickTiles.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: 8,
                                mainAxisSpacing: 8,
                                mainAxisExtent: 56,
                              ),
                          itemBuilder: (_, int i) => quickTiles[i],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Carrossel 1: Tocadas recentemente
            _SectionHeaderSliver(title: 'Tocadas recentemente'),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 196,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: recentlyPlayed.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (BuildContext context, int index) {
                    final Song song = recentlyPlayed[index];
                    return _SongCarouselCard(
                      song: song,
                      onTap: () {
                        catalog.recordRecentlyPlayed(song);
                        audio.playSong(
                          song,
                          queue: recentlyPlayed,
                          contextName: 'Tocadas recentemente',
                        );
                      },
                    );
                  },
                ),
              ),
            ),

            // Carrossel 2: Músicas em destaque
            _SectionHeaderSliver(title: 'Músicas em destaque'),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 196,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: featuredSongs.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (BuildContext context, int index) {
                    final Song song = featuredSongs[index];
                    return _SongCarouselCard(
                      song: song,
                      onTap: () {
                        catalog.recordRecentlyPlayed(song);
                        audio.playSong(
                          song,
                          queue: featuredSongs,
                          contextName: 'Músicas em destaque',
                        );
                      },
                    );
                  },
                ),
              ),
            ),

            // Carrossel 3: Suas Playlists (integrado com o CRUD)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    const Text(
                      'Suas Playlists',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () async {
                        final Playlist? created = await PlaylistFormSheet.show(
                          context,
                        );
                        if (created != null && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Playlist "${created.name}" criada!',
                              ),
                            ),
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.add_rounded,
                        size: 18,
                        color: AppColors.brandOrange,
                      ),
                      label: const Text(
                        'Nova',
                        style: TextStyle(
                          color: AppColors.brandOrange,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 202,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: playlists.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 14),
                  itemBuilder: (BuildContext context, int index) {
                    final Playlist playlist = playlists[index];
                    return PlaylistCard(
                      playlist: playlist,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                PlaylistDetailScreen(playlistId: playlist.id),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),

            // Carrossel 4: Artistas em alta
            _SectionHeaderSliver(title: 'Artistas em alta'),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 152,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: artists.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 16),
                  itemBuilder: (BuildContext context, int index) {
                    final Artist artist = artists[index];
                    return GestureDetector(
                      onTap: () {
                        final List<Song> artistSongs = catalog.songsByArtist(
                          artist.id,
                        );
                        if (artistSongs.isNotEmpty) {
                          catalog.recordRecentlyPlayed(artistSongs.first);
                          audio.playPlaylist(
                            artistSongs,
                            name: artist.name,
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Tocando faixas de ${artist.name}.'),
                              duration: const Duration(seconds: 2),
                            ),
                          );
                        }
                      },
                      child: SizedBox(
                        width: 106,
                        child: Column(
                          children: <Widget>[
                            ArtworkImage(
                              imageUrl: artist.avatarUrl,
                              width: 100,
                              height: 100,
                              isCircle: true,
                              accentColor: AppColors.profileTeal,
                              fallbackIcon: Icons.person_rounded,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              artist.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _SectionHeaderSliver extends StatelessWidget {
  final String title;

  const _SectionHeaderSliver({required this.title});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 22, 16, 12),
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
      ),
    );
  }
}

class _SongCarouselCard extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;

  const _SongCarouselCard({required this.song, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bool isCurrent =
        context.watch<AudioProvider>().currentSong?.id == song.id;

    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 142,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Stack(
              children: <Widget>[
                ArtworkImage(
                  imageUrl: song.coverUrl,
                  width: 142,
                  height: 142,
                  borderRadius: 10,
                  accentColor: song.accentColor,
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? AppColors.spotifyGreen
                          : Colors.black.withAlpha(175),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCurrent
                          ? Icons.equalizer_rounded
                          : Icons.play_arrow_rounded,
                      color: isCurrent ? Colors.black : Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isCurrent
                    ? AppColors.spotifyGreen
                    : AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              song.artistName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
