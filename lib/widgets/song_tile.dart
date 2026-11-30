import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/duration_formatter.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../providers/audio_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/playlist_provider.dart';
import 'artwork_image.dart';

/// Item de música padronizado para listas (Home, Buscar, Playlist, Curtidas).
/// Destaca em verde a faixa ativa com indicador sonoro, como no protótipo do Figma.
class SongTile extends StatelessWidget {
  final Song song;
  final VoidCallback onTap;
  final bool showCover;
  final String? playlistIdForRemoval;

  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.showCover = true,
    this.playlistIdForRemoval,
  });

  @override
  Widget build(BuildContext context) {
    final AudioProvider audio = context.watch<AudioProvider>();
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final bool isCurrent = audio.currentSong?.id == song.id;
    final bool isLiked = catalog.isLiked(song.id);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: <Widget>[
              if (showCover) ...<Widget>[
                ArtworkImage(
                  imageUrl: song.coverUrl,
                  width: 50,
                  height: 50,
                  borderRadius: 6,
                  accentColor: song.accentColor,
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        if (isCurrent) ...<Widget>[
                          Icon(
                            audio.isPlaying
                                ? Icons.equalizer_rounded
                                : Icons.pause_circle_outline_rounded,
                            size: 16,
                            color: AppColors.spotifyGreen,
                          ),
                          const SizedBox(width: 6),
                        ],
                        Expanded(
                          child: Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: isCurrent
                                  ? AppColors.spotifyGreen
                                  : AppColors.textPrimary,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            '${song.artistName} • ${DurationFormatter.format(song.duration)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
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
                      : AppColors.textSecondary,
                  size: 20,
                ),
                tooltip: isLiked ? 'Remover curtida' : 'Curtir música',
              ),
              IconButton(
                onPressed: () => _showSongOptionsSheet(context, isLiked),
                icon: const Icon(
                  Icons.more_horiz_rounded,
                  color: AppColors.textSecondary,
                  size: 22,
                ),
                tooltip: 'Mais opções',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSongOptionsSheet(BuildContext context, bool isLiked) {
    final CatalogProvider catalog = context.read<CatalogProvider>();
    final PlaylistProvider playlistProvider = context.read<PlaylistProvider>();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                ListTile(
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
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  subtitle: Text(
                    '${song.artistName} • ${song.album}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: Icon(
                    isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isLiked
                        ? AppColors.spotifyGreen
                        : AppColors.textPrimary,
                  ),
                  title: Text(
                    isLiked ? 'Remover das Curtidas' : 'Adicionar às Curtidas',
                  ),
                  onTap: () {
                    catalog.toggleLike(song);
                    Navigator.pop(sheetContext);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          isLiked
                              ? '"${song.title}" removida das Músicas Curtidas.'
                              : '"${song.title}" adicionada às Músicas Curtidas.',
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.playlist_add_rounded,
                    color: AppColors.brandOrange,
                  ),
                  title: const Text('Adicionar a uma playlist'),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showPickPlaylistDialog(context);
                  },
                ),
                if (playlistIdForRemoval != null)
                  ListTile(
                    leading: const Icon(
                      Icons.remove_circle_outline_rounded,
                      color: AppColors.danger,
                    ),
                    title: const Text(
                      'Remover desta playlist',
                      style: TextStyle(color: AppColors.danger),
                    ),
                    onTap: () async {
                      Navigator.pop(sheetContext);
                      await playlistProvider.removeSongFromPlaylist(
                        playlistIdForRemoval!,
                        song.id,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '"${song.title}" removida da playlist.',
                            ),
                          ),
                        );
                      }
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPickPlaylistDialog(BuildContext context) {
    final PlaylistProvider provider = context.read<PlaylistProvider>();
    final List<Playlist> playlists = provider.playlists;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Adicionar à playlist',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
              if (playlists.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Você ainda não possui playlists. Crie uma na aba Sua Biblioteca.',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              else
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: playlists.length,
                    itemBuilder: (BuildContext ctx, int index) {
                      final Playlist playlist = playlists[index];
                      final bool alreadyIn = playlist.songs.any(
                        (Song s) => s.id == song.id,
                      );
                      return ListTile(
                        leading: ArtworkImage(
                          imageUrl: playlist.displayCoverUrl,
                          width: 46,
                          height: 46,
                          borderRadius: 6,
                          accentColor: playlist.accentColor,
                          fallbackIcon: Icons.queue_music_rounded,
                        ),
                        title: Text(
                          playlist.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${playlist.trackCount} músicas',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        trailing: Icon(
                          alreadyIn
                              ? Icons.check_circle_rounded
                              : Icons.add_circle_outline_rounded,
                          color: alreadyIn
                              ? AppColors.spotifyGreen
                              : AppColors.textSecondary,
                        ),
                        onTap: () async {
                          Navigator.pop(sheetContext);
                          if (alreadyIn) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '"${song.title}" já está em "${playlist.name}".',
                                ),
                              ),
                            );
                            return;
                          }
                          await provider.addSongToPlaylist(playlist.id, song);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Adicionada à playlist "${playlist.name}".',
                                ),
                              ),
                            );
                          }
                        },
                      );
                    },
                  ),
                ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
