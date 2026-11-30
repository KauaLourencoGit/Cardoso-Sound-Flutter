import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'core/theme/app_theme.dart';
import 'providers/audio_provider.dart';
import 'providers/catalog_provider.dart';
import 'providers/playlist_provider.dart';
import 'screens/splash_login_screen.dart';
import 'services/api_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Configura barra de status com ícones claros para o Dark Mode mobile
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF121212),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Mantém orientação retrato otimizada para apresentação em emulador mobile
  SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
  ]);

  runApp(const CardosoSoundApp());
}

class CardosoSoundApp extends StatefulWidget {
  const CardosoSoundApp({super.key});

  @override
  State<CardosoSoundApp> createState() => _CardosoSoundAppState();
}

class _CardosoSoundAppState extends State<CardosoSoundApp> {
  late final ApiService _apiService;

  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: <SingleChildWidget>[
        Provider<ApiService>.value(value: _apiService),
        ChangeNotifierProvider<CatalogProvider>(
          create: (_) => CatalogProvider(apiService: _apiService),
        ),
        ChangeNotifierProvider<AudioProvider>(
          create: (_) => AudioProvider(),
        ),
        ChangeNotifierProvider<PlaylistProvider>(
          create: (_) => PlaylistProvider(apiService: _apiService),
        ),
      ],
      child: MaterialApp(
        title: 'Cardoso Sound',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashLoginScreen(),
      ),
    );
  }
}
