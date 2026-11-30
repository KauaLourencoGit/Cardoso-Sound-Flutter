import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';
import '../models/playlist.dart';
import 'artwork_image.dart';

/// Card quadrado para carrosséis horizontais na Home ("Suas Playlists").
class PlaylistCard extends StatelessWidget {
  final Playlist playlist;
  final VoidCallback onTap;

  const PlaylistCard({
    super.key,
    required this.playlist,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 148,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            ArtworkImage(
              imageUrl: playlist.displayCoverUrl,
              width: 148,
              height: 148,
              borderRadius: 10,
              accentColor: playlist.accentColor,
              fallbackIcon: Icons.queue_music_rounded,
            ),
            const SizedBox(height: 8),
            Text(
              playlist.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              playlist.description.isNotEmpty
                  ? playlist.description
                  : '${playlist.trackCount} músicas',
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

/// Card compacto para a grade 2x3 de acessos rápidos no topo da Home.
class QuickAccessTile extends StatelessWidget {
  final String title;
  final String? imageUrl;
  final Color accentColor;
  final IconData fallbackIcon;
  final VoidCallback onTap;

  const QuickAccessTile({
    super.key,
    required this.title,
    required this.imageUrl,
    required this.accentColor,
    this.fallbackIcon = Icons.music_note_rounded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceElevated,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Row(
          children: <Widget>[
            ArtworkImage(
              imageUrl: imageUrl,
              width: 56,
              height: 56,
              borderRadius: 0,
              accentColor: accentColor,
              fallbackIcon: fallbackIcon,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
