import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../models/playlist.dart';
import '../providers/catalog_provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/artwork_image.dart';
import '../widgets/playlist_form_sheet.dart';
import 'liked_songs_screen.dart';
import 'playlist_detail_screen.dart';

/// Tela Sua Biblioteca (Foco do CRUD de Playlists + identidade de perfil da Tela 5 do Figma).
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final PlaylistProvider playlistProvider = context.watch<PlaylistProvider>();
    final List<Playlist> playlists = playlistProvider.playlists;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: <Widget>[
          // Cabeçalho com gradiente Teal + Avatar + Stats + Botão "+" (Figma Screen 5)
          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    AppColors.profileTeal,
                    Color(0xFF0A2E36),
                    AppColors.background,
                  ],
                  stops: <double>[0.0, 0.58, 1.0],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
                  child: Column(
                    children: <Widget>[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          const Text(
                            'Sua Biblioteca',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Material(
                            color: AppColors.brandOrange,
                            shape: const CircleBorder(),
                            child: InkWell(
                              onTap: () => _openCreatePlaylist(context),
                              customBorder: const CircleBorder(),
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(
                                  Icons.add_rounded,
                                  color: Colors.white,
                                  size: 24,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Avatar e botão Editar Perfil (Tela 5 do Figma)
                      const ArtworkImage(
                        imageUrl: 'https://picsum.photos/seed/cardoso-user/240/240',
                        width: 96,
                        height: 96,
                        isCircle: true,
                        accentColor: AppColors.brandOrange,
                        fallbackIcon: Icons.person_rounded,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        catalog.userName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        onPressed: () => _showEditProfileDialog(context, catalog),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          backgroundColor: Colors.white.withAlpha(24),
                          side: BorderSide(color: Colors.white.withAlpha(55)),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 6,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: const Text(
                          'Editar Perfil',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Estatísticas (Playlists / Curtidas / Artistas)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: <Widget>[
                          _ProfileStat(
                            value: '${playlists.length}',
                            label: 'PLAYLISTS',
                          ),
                          _ProfileStat(
                            value: '${catalog.likedSongs.length}',
                            label: 'CURTIDAS',
                          ),
                          _ProfileStat(
                            value: '${catalog.favoriteArtistIds.length}',
                            label: 'SEGUINDO',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Acesso fixo às Músicas Curtidas
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  leading: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: <Color>[
                          AppColors.likedPurple,
                          AppColors.brandOrange,
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  title: const Text(
                    'Músicas Curtidas',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15.5,
                    ),
                  ),
                  subtitle: Text(
                    'Playlist automática • ${catalog.likedSongs.length} músicas',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.5,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textSecondary,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LikedSongsScreen(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          // Cabeçalho da seção Playlists + ação rápida
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text(
                    'Suas Playlists',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _openCreatePlaylist(context),
                    icon: const Icon(
                      Icons.add_circle_outline_rounded,
                      color: AppColors.brandOrange,
                      size: 18,
                    ),
                    label: const Text(
                      'Criar nova',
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

          if (playlists.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const Icon(
                      Icons.queue_music_rounded,
                      size: 56,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Nenhuma playlist criada',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Toque no botão + para criar sua primeira playlist personalizada.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: () => _openCreatePlaylist(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandOrange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Criar Playlist'),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (BuildContext context, int index) {
                  final Playlist playlist = playlists[index];
                  return Dismissible(
                    key: ValueKey<String>('lib-pl-${playlist.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 22),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            'Excluir',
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
                    confirmDismiss: (_) =>
                        _showDeleteConfirmation(context, playlist),
                    onDismissed: (_) async {
                      await playlistProvider.deletePlaylist(playlist.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Playlist "${playlist.name}" excluída.',
                            ),
                          ),
                        );
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 3,
                      ),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        leading: ArtworkImage(
                          imageUrl: playlist.displayCoverUrl,
                          width: 56,
                          height: 56,
                          borderRadius: 8,
                          accentColor: playlist.accentColor,
                          fallbackIcon: Icons.queue_music_rounded,
                        ),
                        title: Text(
                          playlist.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Text(
                          '${playlist.trackCount} músicas • ${playlist.likesCount} curtidas',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12.5,
                          ),
                        ),
                        trailing: PopupMenuButton<String>(
                          color: AppColors.surfaceElevated,
                          icon: const Icon(
                            Icons.more_vert_rounded,
                            color: AppColors.textSecondary,
                          ),
                          onSelected: (String action) async {
                            if (action == 'edit') {
                              final Playlist? updated =
                                  await PlaylistFormSheet.show(
                                    context,
                                    existingPlaylist: playlist,
                                  );
                              if (updated != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Playlist "${updated.name}" atualizada.',
                                    ),
                                  ),
                                );
                              }
                            } else if (action == 'delete') {
                              final bool confirmed =
                                  await _showDeleteConfirmation(
                                    context,
                                    playlist,
                                  );
                              if (confirmed && context.mounted) {
                                await playlistProvider.deletePlaylist(
                                  playlist.id,
                                );
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Playlist "${playlist.name}" excluída.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            }
                          },
                          itemBuilder: (_) => const <PopupMenuEntry<String>>[
                            PopupMenuItem<String>(
                              value: 'edit',
                              child: Row(
                                children: <Widget>[
                                  Icon(Icons.edit_outlined, size: 18),
                                  SizedBox(width: 10),
                                  Text('Editar'),
                                ],
                              ),
                            ),
                            PopupMenuItem<String>(
                              value: 'delete',
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: AppColors.danger,
                                  ),
                                  SizedBox(width: 10),
                                  Text(
                                    'Excluir',
                                    style: TextStyle(color: AppColors.danger),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  PlaylistDetailScreen(playlistId: playlist.id),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
                childCount: playlists.length,
              ),
            ),

          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Text(
                'Dica: deslize uma playlist para a esquerda para excluir rapidamente.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCreatePlaylist(BuildContext context) async {
    final Playlist? created = await PlaylistFormSheet.show(context);
    if (created != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Playlist "${created.name}" criada com sucesso!'),
          action: SnackBarAction(
            label: 'Abrir',
            textColor: AppColors.brandOrange,
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PlaylistDetailScreen(playlistId: created.id),
                ),
              );
            },
          ),
        ),
      );
    }
  }

  Future<bool> _showDeleteConfirmation(
    BuildContext context,
    Playlist playlist,
  ) async {
    final bool? result = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceElevated,
          title: const Text(
            'Excluir playlist?',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Text(
            'Deseja realmente excluir "${playlist.name}"? Esta ação não pode ser desfeita.',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx, false),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogCtx, true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  Future<void> _showEditProfileDialog(
    BuildContext context,
    CatalogProvider catalog,
  ) async {
    final TextEditingController controller = TextEditingController(
      text: catalog.userName,
    );
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.surfaceElevated,
          title: const Text(
            'Editar nome do perfil',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'Seu nome'),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                catalog.updateUserProfile(name: controller.text);
                Navigator.pop(dialogCtx);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.brandOrange,
              ),
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );
    controller.dispose();
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;

  const _ProfileStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.7,
          ),
        ),
      ],
    );
  }
}
