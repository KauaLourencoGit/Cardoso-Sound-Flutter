import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../models/artist.dart';
import '../providers/catalog_provider.dart';
import '../widgets/artwork_image.dart';
import 'main_shell_screen.dart';

/// Tela de seleção de artistas favoritos, fiel à Tela 2 do protótipo no Figma
/// ("Choose 3 or more artists you like.").
class ArtistPickerScreen extends StatefulWidget {
  const ArtistPickerScreen({super.key});

  @override
  State<ArtistPickerScreen> createState() => _ArtistPickerScreenState();
}

class _ArtistPickerScreenState extends State<ArtistPickerScreen> {
  final Set<String> _selectedIds = <String>{};
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    final CatalogProvider catalog = context.read<CatalogProvider>();
    _selectedIds.addAll(catalog.favoriteArtistIds);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (!catalog.isConnectedToApi && !catalog.isLoading) {
        await catalog.loadCatalog();
        if (!mounted) return;
        final Set<String> validIds = catalog.artists
            .map((Artist a) => a.id)
            .toSet();
        setState(() {
          _selectedIds.removeWhere((String id) => !validIds.contains(id));
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final Set<String> validArtistIds = catalog.artists
        .map((Artist a) => a.id)
        .toSet();
    final int validSelectedCount = _selectedIds
        .where(validArtistIds.contains)
        .length;
    final List<Artist> filteredArtists = catalog.artists.where((Artist a) {
      if (_searchQuery.trim().isEmpty) return true;
      return a.name.toLowerCase().contains(_searchQuery.trim().toLowerCase());
    }).toList();

    final int requiredCount = catalog.artists.length < 3
        ? catalog.artists.length
        : 3;
    final bool canContinue = validSelectedCount >= requiredCount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Cabeçalho
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 10),
              child: Row(
                children: <Widget>[
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Escolha 3 ou mais artistas que você curte.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),

            // Barra de busca branca arredondada (como na Tela 2 do Figma)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: TextField(
                onChanged: (String v) => setState(() => _searchQuery = v),
                style: const TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  hintText: 'Buscar artista',
                  hintStyle: const TextStyle(color: Colors.black54),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Colors.black87,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(
                      color: AppColors.brandOrange,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Grade 3 colunas de artistas circulares
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 14,
                  childAspectRatio: 0.78,
                ),
                itemCount: filteredArtists.length,
                itemBuilder: (BuildContext context, int index) {
                  final Artist artist = filteredArtists[index];
                  final bool isSelected = _selectedIds.contains(artist.id);

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedIds.remove(artist.id);
                        } else {
                          _selectedIds.add(artist.id);
                        }
                      });
                    },
                    child: Column(
                      children: <Widget>[
                        Stack(
                          children: <Widget>[
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.brandOrange
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                              child: ArtworkImage(
                                imageUrl: artist.avatarUrl,
                                width: 88,
                                height: 88,
                                isCircle: true,
                                accentColor: AppColors.profileTeal,
                                fallbackIcon: Icons.person_rounded,
                              ),
                            ),
                            if (isSelected)
                              Positioned(
                                right: 2,
                                bottom: 2,
                                child: Container(
                                  width: 24,
                                  height: 24,
                                  decoration: const BoxDecoration(
                                    color: AppColors.brandOrange,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          artist.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary,
                            fontSize: 12.5,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Barra inferior de confirmação
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: AppColors.background,
                border: Border(
                  top: BorderSide(color: Colors.white.withAlpha(18)),
                ),
              ),
              child: Row(
                children: <Widget>[
                  TextButton(
                    onPressed: () => _finish(context),
                    child: const Text(
                      'Pular',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: canContinue ? () => _finish(context) : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.brandOrange,
                        disabledBackgroundColor: AppColors.surfaceElevated,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: Text(
                        canContinue
                            ? 'Continuar ($validSelectedCount)'
                            : 'Selecione mais ${requiredCount - validSelectedCount}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _finish(BuildContext context) {
    context.read<CatalogProvider>().setFavoriteArtists(_selectedIds);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const MainShellScreen()),
      (Route<dynamic> route) => false,
    );
  }
}
