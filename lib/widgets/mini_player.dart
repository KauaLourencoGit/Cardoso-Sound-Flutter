import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../models/song.dart';
import '../providers/audio_provider.dart';
import '../providers/catalog_provider.dart';
import 'artwork_image.dart';

/// Mini-Player persistente exibido acima da BottomNavigationBar sempre que há uma música ativa.
/// Inspirado diretamente na barra inferior do protótipo do Figma.
class MiniPlayer extends StatelessWidget {
  final VoidCallback onTap;

  const MiniPlayer({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final AudioProvider audio = context.watch<AudioProvider>();
    final Song? song = audio.currentSong;
    if (song == null) {
      return const SizedBox.shrink();
    }

    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final bool isLiked = catalog.isLiked(song.id);
    final Color tint = Color.lerp(song.accentColor, const Color(0xFF1F1616), 0.72) ??
        AppColors.surfaceElevated;

    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
      child: Material(
        color: tint,
        borderRadius: BorderRadius.circular(10),
        elevation: 6,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
                child: Row(
                  children: <Widget>[
                    Hero(
                      tag: 'album-art-${song.id}',
                      child: ArtworkImage(
                        imageUrl: song.coverUrl,
                        width: 44,
                        height: 44,
                        borderRadius: 6,
                        accentColor: song.accentColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.speaker_group_rounded,
                                size: 12,
                                color: AppColors.spotifyGreen,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  song.artistName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => catalog.toggleLike(song),
                      icon: Icon(
                        isLiked
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isLiked
                            ? AppColors.spotifyGreen
                            : AppColors.textPrimary,
                        size: 22,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                    IconButton(
                      onPressed: audio.togglePlayPause,
                      icon: audio.isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Icon(
                              audio.isPlaying
                                  ? Icons.pause_rounded
                                  : Icons.play_arrow_rounded,
                              color: AppColors.textPrimary,
                              size: 30,
                            ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
              LinearProgressIndicator(
                value: audio.progress,
                minHeight: 2.5,
                backgroundColor: Colors.white.withAlpha(40),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
