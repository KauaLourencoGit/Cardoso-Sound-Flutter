import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../providers/catalog_provider.dart';
import '../providers/playlist_provider.dart';
import 'artwork_image.dart';

/// ModalBottomSheet para adicionar ou remover músicas do catálogo em uma playlist.
class AddSongsSheet extends StatefulWidget {
  final String playlistId;

  const AddSongsSheet({super.key, required this.playlistId});

  static Future<void> show(BuildContext context, {required String playlistId}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (BuildContext ctx) => AddSongsSheet(playlistId: playlistId),
    );
  }

  @override
  State<AddSongsSheet> createState() => _AddSongsSheetState();
}

class _AddSongsSheetState extends State<AddSongsSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final PlaylistProvider playlistProvider = context.watch<PlaylistProvider>();
    final Playlist? playlist = playlistProvider.getById(widget.playlistId);

    if (playlist == null) {
      return const SizedBox.shrink();
    }

    final List<Song> filtered = catalog.searchSongs(_query);

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.78,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Adicionar músicas',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Playlist: ${playlist.name} (${playlist.trackCount})',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      'Concluir',
                      style: TextStyle(
                        color: AppColors.brandOrange,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                onChanged: (String value) => setState(() => _query = value),
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Filtrar por música ou artista...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: filtered.length,
                itemBuilder: (BuildContext context, int index) {
                  final Song song = filtered[index];
                  final bool isInPlaylist = playlist.songs.any(
                    (Song s) => s.id == song.id,
                  );

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 4,
                    ),
                    leading: ArtworkImage(
                      imageUrl: song.coverUrl,
                      width: 48,
                      height: 48,
                      borderRadius: 6,
                      accentColor: song.accentColor,
                    ),
                    title: Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      '${song.artistName} • ${AppColors.genreLabel(song.genre)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                      ),
                    ),
                    trailing: FilledButton.tonal(
                      onPressed: () async {
                        if (isInPlaylist) {
                          await playlistProvider.removeSongFromPlaylist(
                            playlist.id,
                            song.id,
                          );
                        } else {
                          await playlistProvider.addSongToPlaylist(
                            playlist.id,
                            song,
                          );
                        }
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: isInPlaylist
                            ? AppColors.spotifyGreen.withAlpha(45)
                            : AppColors.surfaceElevated,
                        foregroundColor: isInPlaylist
                            ? AppColors.spotifyGreen
                            : AppColors.textPrimary,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                      ),
                      child: Text(
                        isInPlaylist ? 'Na lista' : 'Adicionar',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
