import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../providers/catalog_provider.dart';
import '../providers/playlist_provider.dart';
import 'artwork_image.dart';

/// ModalBottomSheet reutilizável para CREATE (criar) e UPDATE (editar) de Playlists.
class PlaylistFormSheet extends StatefulWidget {
  final Playlist? existingPlaylist;

  const PlaylistFormSheet({super.key, this.existingPlaylist});

  static Future<Playlist?> show(
    BuildContext context, {
    Playlist? existingPlaylist,
  }) {
    return showModalBottomSheet<Playlist>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (BuildContext ctx) =>
          PlaylistFormSheet(existingPlaylist: existingPlaylist),
    );
  }

  @override
  State<PlaylistFormSheet> createState() => _PlaylistFormSheetState();
}

class _PlaylistFormSheetState extends State<PlaylistFormSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  final Set<String> _selectedSongIds = <String>{};
  bool _isSaving = false;

  bool get _isEditing => widget.existingPlaylist != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingPlaylist?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.existingPlaylist?.description ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _isSaving) return;

    setState(() => _isSaving = true);
    final PlaylistProvider playlistProvider = context.read<PlaylistProvider>();
    final CatalogProvider catalogProvider = context.read<CatalogProvider>();

    if (_isEditing) {
      await playlistProvider.updatePlaylist(
        id: widget.existingPlaylist!.id,
        name: _nameController.text,
        description: _descriptionController.text,
      );
      final Playlist? updated = playlistProvider.getById(
        widget.existingPlaylist!.id,
      );
      if (mounted) {
        Navigator.pop(context, updated);
      }
    } else {
      final List<Song> initialSongs = catalogProvider.songs
          .where((Song s) => _selectedSongIds.contains(s.id))
          .toList();
      final Playlist created = await playlistProvider.createPlaylist(
        name: _nameController.text,
        description: _descriptionController.text,
        initialSongs: initialSongs,
      );
      if (mounted) {
        Navigator.pop(context, created);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Song> catalogSongs = context.watch<CatalogProvider>().songs;
    final double bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  _isEditing ? 'Editar playlist' : 'Nova playlist',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _isEditing
                      ? 'Atualize o nome e a descrição da sua playlist.'
                      : 'Dê um nome marcante e escolha faixas iniciais se desejar.',
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nameController,
                  autofocus: true,
                  textInputAction: TextInputAction.next,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Nome da playlist',
                    labelStyle: TextStyle(color: AppColors.textSecondary),
                    hintText: 'Ex: Treino Pesado, Viagem 2026...',
                    prefixIcon: Icon(
                      Icons.queue_music_rounded,
                      color: AppColors.brandOrange,
                    ),
                  ),
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Informe um nome para a playlist.';
                    }
                    if (value.trim().length < 2) {
                      return 'Use pelo menos 2 caracteres.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _descriptionController,
                  maxLines: 2,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Descrição (opcional)',
                    labelStyle: TextStyle(color: AppColors.textSecondary),
                    hintText: 'Descreva o clima desta playlist...',
                    prefixIcon: Icon(
                      Icons.notes_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                if (!_isEditing) ...<Widget>[
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Text(
                        'Adicionar músicas agora (opcional)',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (_selectedSongIds.isNotEmpty)
                        Text(
                          '${_selectedSongIds.length} selecionada(s)',
                          style: const TextStyle(
                            color: AppColors.brandOrange,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 220),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.borderSubtle),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: catalogSongs.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, indent: 64),
                      itemBuilder: (BuildContext context, int index) {
                        final Song song = catalogSongs[index];
                        final bool selected = _selectedSongIds.contains(
                          song.id,
                        );
                        return CheckboxListTile(
                          value: selected,
                          activeColor: AppColors.brandOrange,
                          checkColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 2,
                          ),
                          secondary: ArtworkImage(
                            imageUrl: song.coverUrl,
                            width: 40,
                            height: 40,
                            borderRadius: 6,
                            accentColor: song.accentColor,
                          ),
                          title: Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            song.artistName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          onChanged: (bool? checked) {
                            setState(() {
                              if (checked ?? false) {
                                _selectedSongIds.add(song.id);
                              } else {
                                _selectedSongIds.remove(song.id);
                              }
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
                const SizedBox(height: 22),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isSaving
                            ? null
                            : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          side: const BorderSide(color: AppColors.borderSubtle),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: const Text(
                          'Cancelar',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _isSaving ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.brandOrange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                        ),
                        child: _isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _isEditing
                                    ? 'Salvar alterações'
                                    : 'Criar playlist',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
