import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants/api_constants.dart';
import '../core/theme/app_colors.dart';
import '../models/song.dart';
import '../providers/audio_provider.dart';
import '../providers/catalog_provider.dart';
import '../widgets/song_tile.dart';

/// Tela Buscar (Search): busca em tempo real por título/artista + grade colorida de gêneros.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedGenre;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final AudioProvider audio = context.watch<AudioProvider>();

    final bool hasFilter = _query.trim().isNotEmpty || _selectedGenre != null;
    final List<Song> results = hasFilter
        ? catalog.searchSongs(_query, genre: _selectedGenre)
        : const <Song>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Text(
                      'Buscar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _searchController,
                      onChanged: (String value) =>
                          setState(() => _query = value),
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Colors.white,
                        hintText: 'O que você quer ouvir?',
                        hintStyle: const TextStyle(
                          color: Colors.black54,
                          fontWeight: FontWeight.w500,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: Colors.black87,
                        ),
                        suffixIcon: _query.isNotEmpty
                            ? IconButton(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() => _query = '');
                                },
                                icon: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.black87,
                                ),
                              )
                            : null,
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
                    if (_selectedGenre != null) ...<Widget>[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: <Widget>[
                          InputChip(
                            label: Text(
                              'Gênero: ${AppColors.genreLabel(_selectedGenre!)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            backgroundColor: AppColors.forGenre(
                              _selectedGenre!,
                            ),
                            deleteIconColor: Colors.white,
                            onDeleted: () =>
                                setState(() => _selectedGenre = null),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),

            if (hasFilter) ...<Widget>[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    '${results.length} resultado(s)',
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              if (results.isEmpty)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.search_off_rounded,
                            size: 52,
                            color: AppColors.textMuted,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Nenhuma música encontrada',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Tente pesquisar por outro título, artista ou gênero.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) {
                      final Song song = results[index];
                      return SongTile(
                        song: song,
                        onTap: () {
                          catalog.recordRecentlyPlayed(song);
                          audio.playSong(
                            song,
                            queue: results,
                            contextName: _selectedGenre != null
                                ? AppColors.genreLabel(_selectedGenre!)
                                : 'Busca: $_query',
                          );
                        },
                      );
                    },
                    childCount: results.length,
                  ),
                ),
            ] else ...<Widget>[
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Text(
                    'Navegar por gênero',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.68,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (BuildContext context, int index) {
                      final String genre = ApiConstants.officialGenres[index];
                      final int count = catalog.countByGenre(genre);
                      return _GenreCard(
                        genreSlug: genre,
                        trackCount: count,
                        onTap: () => setState(() => _selectedGenre = genre),
                      );
                    },
                    childCount: ApiConstants.officialGenres.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: Text(
                    'Explorar catálogo completo',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int index) {
                    final Song song = catalog.songs[index];
                    return SongTile(
                      song: song,
                      onTap: () {
                        catalog.recordRecentlyPlayed(song);
                        audio.playSong(
                          song,
                          queue: catalog.songs,
                          contextName: 'Catálogo Cardoso Sound',
                        );
                      },
                    );
                  },
                  childCount: catalog.songs.length,
                ),
              ),
            ],
            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class _GenreCard extends StatelessWidget {
  final String genreSlug;
  final int trackCount;
  final VoidCallback onTap;

  const _GenreCard({
    required this.genreSlug,
    required this.trackCount,
    required this.onTap,
  });

  IconData _iconForGenre(String slug) {
    switch (slug) {
      case 'rock':
        return Icons.electric_bolt_rounded;
      case 'pop':
        return Icons.auto_awesome_rounded;
      case 'electronic':
        return Icons.graphic_eq_rounded;
      case 'hip-hop':
        return Icons.mic_external_on_rounded;
      case 'jazz':
        return Icons.piano_rounded;
      case 'lo-fi':
        return Icons.headphones_rounded;
      default:
        return Icons.music_note_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color color = AppColors.forGenre(genreSlug);
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: <Widget>[
            Positioned(
              right: -12,
              bottom: -10,
              child: Transform.rotate(
                angle: math.pi / 9,
                child: Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    color: Colors.black.withAlpha(55),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _iconForGenre(genreSlug),
                    size: 34,
                    color: Colors.white.withAlpha(220),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    AppColors.genreLabel(genreSlug),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '$trackCount faixas',
                    style: TextStyle(
                      color: Colors.white.withAlpha(205),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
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
}
