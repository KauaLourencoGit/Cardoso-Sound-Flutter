import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../models/song.dart';
import '../providers/audio_provider.dart';
import '../providers/catalog_provider.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';
import 'full_player_screen.dart';

/// Tela dedicada às Músicas Curtidas pelo usuário.
class LikedSongsScreen extends StatelessWidget {
  const LikedSongsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final AudioProvider audio = context.watch<AudioProvider>();
    final List<Song> likedSongs = catalog.likedSongs;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          Expanded(
            child: CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          AppColors.likedPurple,
                          Color(0xFF281D52),
                          AppColors.background,
                        ],
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 6, 18, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: <Widget>[
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        const Text(
                                          'Músicas Curtidas',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 28,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          '${likedSongs.length} músicas salvas',
                                          style: const TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (likedSongs.isNotEmpty)
                                    GestureDetector(
                                      onTap: () {
                                        catalog.recordRecentlyPlayed(
                                          likedSongs.first,
                                        );
                                        audio.playPlaylist(
                                          likedSongs,
                                          name: 'Músicas Curtidas',
                                        );
                                      },
                                      child: Container(
                                        width: 56,
                                        height: 56,
                                        decoration: const BoxDecoration(
                                          color: AppColors.spotifyGreen,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.play_arrow_rounded,
                                          color: Colors.black,
                                          size: 34,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (likedSongs.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'Toque no coração em qualquer música para salvá-la aqui.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int index) {
                        final Song song = likedSongs[index];
                        return SongTile(
                          song: song,
                          onTap: () {
                            catalog.recordRecentlyPlayed(song);
                            audio.playSong(
                              song,
                              queue: likedSongs,
                              contextName: 'Músicas Curtidas',
                            );
                          },
                        );
                      },
                      childCount: likedSongs.length,
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: MiniPlayer(
              onTap: () => FullPlayerScreen.open(context),
            ),
          ),
        ],
      ),
    );
  }
}
