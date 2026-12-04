import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../providers/audio_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/mini_player.dart';
import 'full_player_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';
import 'search_screen.dart';

/// Shell principal com BottomNavigationBar (Início, Buscar, Sua Biblioteca)
/// e Mini-Player persistente fixado imediatamente acima da barra inferior.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData();
    });
  }

  Future<void> _loadInitialData() async {
    final CatalogProvider catalog = context.read<CatalogProvider>();
    final PlaylistProvider playlists = context.read<PlaylistProvider>();
    final bool connected = await catalog.loadCatalog();
    if (!mounted) return;
    await playlists.syncWithCatalog(catalog.songs, isFromApi: connected);
  }

  @override
  Widget build(BuildContext context) {
    // Observa avisos ocasionais do player (ex: modo simulação se emulador estiver sem internet)
    final AudioProvider audio = context.watch<AudioProvider>();
    if (audio.lastError != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final String? msg = context.read<AudioProvider>().lastError;
        if (msg != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), duration: const Duration(seconds: 3)),
          );
          context.read<AudioProvider>().clearError();
        }
      });
    }

    final List<Widget> pages = <Widget>[
      HomeScreen(onOpenLibraryTab: () => setState(() => _currentIndex = 2)),
      const SearchScreen(),
      const LibraryScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: <Widget>[
          Expanded(
            child: IndexedStack(index: _currentIndex, children: pages),
          ),
          // Mini-Player persistente sobre a BottomNavigationBar
          MiniPlayer(onTap: () => FullPlayerScreen.open(context)),
        ],
      ),
      bottomNavigationBar: Theme(
        data: Theme.of(context).copyWith(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (int index) => setState(() => _currentIndex = index),
          backgroundColor: AppColors.navBarBackground,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.white,
          unselectedItemColor: AppColors.textSecondary,
          selectedFontSize: 11.5,
          unselectedFontSize: 11.5,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_filled),
              label: 'Início',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search_rounded),
              activeIcon: Icon(Icons.search_rounded),
              label: 'Buscar',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.library_music_outlined),
              activeIcon: Icon(Icons.library_music_rounded),
              label: 'Sua Biblioteca',
            ),
          ],
        ),
      ),
    );
  }
}
