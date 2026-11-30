import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/duration_formatter.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../providers/audio_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/add_songs_sheet.dart';
import '../widgets/artwork_image.dart';
import '../widgets/mini_player.dart';
import '../widgets/playlist_form_sheet.dart';
import '../widgets/song_tile.dart';
import 'full_player_screen.dart';

/// Tela de Detalhes da Playlist (CRUD: visualizar, adicionar/remover músicas, editar e excluir),
/// inspirada na Tela 3 do protótipo no Figma.
class PlaylistDetailScreen extends StatelessWidget {
  final String playlistId;

  const PlaylistDetailScreen({super.key, required this.playlistId});

  @override
  Widget build(BuildContext context) {
    final PlaylistProvider playlistProvider = context.watch<PlaylistProvider>();
    final AudioProvider audio = context.watch<AudioProvider>();
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final Playlist? playlist = playlistProvider.getById(playlistId);

    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Playlist não encontrada.')),
      );
    }

    final bool isPlayingThisPlaylist =
        audio.isPlaying &&
        audio.contextName == playlist.name &&
        playlist.songs.any((Song s) => s.id == audio.currentSong?.id);

    final Color headerAccent = playlist.accentColor;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          Expanded(
            child: CustomScrollView(
              slivers: <Widget>[
                SliverToBoxAdapter(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          headerAccent,
                          Color.lerp(headerAccent, AppColors.background, 0.72) ??
                              AppColors.background,
                          AppColors.background,
                        ],
                        stops: const <double>[0.0, 0.72, 1.0],
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          // Top Bar com Voltar e Menu de Ações
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                IconButton(
                                  onPressed: () => Navigator.pop(context),
                                  icon: const Icon(
                                    Icons.arrow_back_ios_new_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      _showPlaylistActionsMenu(context, playlist),
                                  icon: const Icon(
                                    Icons.more_vert_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Capa centralizada (como na Tela 3 do Figma)
                          Center(
                            child: Container(
                              width: 210,
                              height: 210,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: Colors.black.withAlpha(125),
                                    blurRadius: 24,
                                    offset: const Offset(0, 12),
                                  ),
                                ],
                              ),
                              child: ArtworkImage(
                                imageUrl: playlist.displayCoverUrl,
                                width: 210,
                                height: 210,
                                borderRadius: 10,
                                accentColor: headerAccent,
                                fallbackIcon: Icons.queue_music_rounded,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Título, descrição e metadados
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  playlist.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 25,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                if (playlist.description.isNotEmpty) ...<Widget>[
                                  const SizedBox(height: 6),
                                  Text(
                                    playlist.description,
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 13.5,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 10),
                                Row(
                                  children: <Widget>[
                                    const CircleAvatar(
                                      radius: 11,
                                      backgroundColor: AppColors.brandOrange,
                                      child: Icon(
                                        Icons.person_rounded,
                                        size: 13,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      catalog.userName,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '• ${playlist.trackCount} músicas • ${DurationFormatter.formatTotalMinutes(playlist.totalDurationSeconds)}',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),

                                // Barra de ações CRUD + Botão Play Verde (Figma Screen 3)
                                Row(
                                  children: <Widget>[
                                    _ActionCircleIcon(
                                      icon: Icons.add_rounded,
                                      tooltip: 'Adicionar músicas',
                                      onTap: () => AddSongsSheet.show(
                                        context,
                                        playlistId: playlist.id,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    _ActionCircleIcon(
                                      icon: Icons.edit_outlined,
                                      tooltip: 'Editar playlist',
                                      onTap: () =>
                                          _editPlaylist(context, playlist),
                                    ),
                                    const SizedBox(width: 10),
                                    _ActionCircleIcon(
                                      icon: Icons.delete_outline_rounded,
                                      tooltip: 'Excluir playlist',
                                      color: AppColors.danger,
                                      onTap: () => _confirmDeletePlaylist(
                                        context,
                                        playlist,
                                      ),
                                    ),
                                    const Spacer(),
                                    GestureDetector(
                                      onTap: playlist.songs.isEmpty
                                          ? () => AddSongsSheet.show(
                                                context,
                                                playlistId: playlist.id,
                                              )
                                          : () {
                                              if (isPlayingThisPlaylist) {
                                                audio.togglePlayPause();
                                              } else {
                                                catalog.recordRecentlyPlayed(
                                                  playlist.songs.first,
                                                );
                                                audio.playPlaylist(
                                                  playlist.songs,
                                                  name: playlist.name,
                                                );
                                              }
                                            },
                                      child: Container(
                                        width: 56,
                                        height: 56,
                                        decoration: const BoxDecoration(
                                          color: AppColors.spotifyGreen,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          isPlayingThisPlaylist
                                              ? Icons.pause_rounded
                                              : Icons.play_arrow_rounded,
                                          color: Colors.black,
                                          size: 34,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Lista de músicas ou estado vazio com CTA
                if (playlist.songs.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          const Icon(
                            Icons.library_music_outlined,
                            size: 54,
                            color: AppColors.textMuted,
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Esta playlist ainda está vazia',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Adicione faixas do catálogo para começar a ouvir.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () => AddSongsSheet.show(
                              context,
                              playlistId: playlist.id,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.brandOrange,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 22,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                            ),
                            icon: const Icon(Icons.add_rounded),
                            label: const Text(
                              'Adicionar músicas',
                              style: TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else ...<Widget>[
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (BuildContext context, int index) {
                        final Song song = playlist.songs[index];
                        return Dismissible(
                          key: ValueKey<String>('${playlist.id}-${song.id}'),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: AppColors.danger.withAlpha(210),
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 22),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  'Remover',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(
                                  Icons.delete_outline_rounded,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                          onDismissed: (_) async {
                            await playlistProvider.removeSongFromPlaylist(
                              playlist.id,
                              song.id,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    '"${song.title}" removida da playlist.',
                                  ),
                                  action: SnackBarAction(
                                    label: 'Desfazer',
                                    textColor: AppColors.brandOrange,
                                    onPressed: () {
                                      playlistProvider.addSongToPlaylist(
                                        playlist.id,
                                        song,
                                      );
                                    },
                                  ),
                                ),
                              );
                            }
                          },
                          child: SongTile(
                            song: song,
                            playlistIdForRemoval: playlist.id,
                            onTap: () {
                              catalog.recordRecentlyPlayed(song);
                              audio.playSong(
                                song,
                                queue: playlist.songs,
                                contextName: playlist.name,
                              );
                            },
                          ),
                        );
                      },
                      childCount: playlist.songs.length,
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                      child: OutlinedButton.icon(
                        onPressed: () => AddSongsSheet.show(
                          context,
                          playlistId: playlist.id,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.borderSubtle),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text(
                          'Adicionar mais músicas',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Mini-Player persistente também nos detalhes da playlist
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

  Future<void> _editPlaylist(BuildContext context, Playlist playlist) async {
    final Playlist? updated = await PlaylistFormSheet.show(
      context,
      existingPlaylist: playlist,
    );
    if (updated != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Playlist "${updated.name}" atualizada com sucesso.'),
        ),
      );
    }
  }

  Future<void> _confirmDeletePlaylist(
    BuildContext context,
    Playlist playlist,
  ) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceElevated,
          title: const Text(
            'Excluir playlist?',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Text(
            'Tem certeza que deseja excluir "${playlist.name}"? Esta ação não pode ser desfeita.',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      final PlaylistProvider provider = context.read<PlaylistProvider>();
      await provider.deletePlaylist(playlist.id);
      if (context.mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Playlist "${playlist.name}" excluída.')),
        );
      }
    }
  }

  void _showPlaylistActionsMenu(BuildContext context, Playlist playlist) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (BuildContext sheetCtx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(
                  Icons.playlist_add_rounded,
                  color: AppColors.brandOrange,
                ),
                title: const Text('Adicionar músicas do catálogo'),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  AddSongsSheet.show(context, playlistId: playlist.id);
                },
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: const Text('Editar nome e descrição'),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _editPlaylist(context, playlist);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.danger,
                ),
                title: const Text(
                  'Excluir playlist',
                  style: TextStyle(color: AppColors.danger),
                ),
                onTap: () {
                  Navigator.pop(sheetCtx);
                  _confirmDeletePlaylist(context, playlist);
                },
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

class _ActionCircleIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final Color color;

  const _ActionCircleIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.white.withAlpha(24),
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: 40,
            height: 40,
            child: Icon(icon, color: color, size: 22),
          ),
        ),
      ),
    );
  }
}
