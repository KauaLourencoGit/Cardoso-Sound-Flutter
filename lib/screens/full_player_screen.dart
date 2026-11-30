import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/duration_formatter.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../providers/audio_provider.dart';
import '../providers/catalog_provider.dart';
import '../providers/playlist_provider.dart';
import '../widgets/artwork_image.dart';

/// Player em Tela Cheia inspirado diretamente na Tela 4 do protótipo no Figma.
class FullPlayerScreen extends StatefulWidget {
  const FullPlayerScreen({super.key});

  /// Abre o player com transição suave de baixo para cima.
  static Future<void> open(BuildContext context) {
    return Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 320),
        reverseTransitionDuration: const Duration(milliseconds: 260),
        pageBuilder: (_, __, ___) => const FullPlayerScreen(),
        transitionsBuilder: (
          BuildContext context,
          Animation<double> animation,
          Animation<double> secondaryAnimation,
          Widget child,
        ) {
          final Animation<Offset> offsetAnimation = Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          );
          return SlideTransition(position: offsetAnimation, child: child);
        },
      ),
    );
  }

  @override
  State<FullPlayerScreen> createState() => _FullPlayerScreenState();
}

class _FullPlayerScreenState extends State<FullPlayerScreen> {
  double? _draggingSeconds;

  @override
  Widget build(BuildContext context) {
    final AudioProvider audio = context.watch<AudioProvider>();
    final CatalogProvider catalog = context.watch<CatalogProvider>();
    final Song? song = audio.currentSong;

    if (song == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(),
        body: const Center(
          child: Text('Nenhuma música em reprodução no momento.'),
        ),
      );
    }

    final bool isLiked = catalog.isLiked(song.id);
    final double totalSeconds =
        audio.duration.inSeconds > 0 ? audio.duration.inSeconds.toDouble() : 1;
    final double currentSeconds = (_draggingSeconds ??
            audio.position.inSeconds.toDouble())
        .clamp(0.0, totalSeconds);
    final Duration displayPosition = Duration(seconds: currentSeconds.round());

    final Color topColor = song.accentColor;
    final Color midColor =
        Color.lerp(song.accentColor, const Color(0xFF1A0E0C), 0.55) ??
        AppColors.albumCrimsonDark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[topColor, midColor, const Color(0xFF140D0C)],
            stops: const <double>[0.0, 0.55, 1.0],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              children: <Widget>[
                // Barra superior (voltar, contexto/álbum, mais opções)
                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 12),
                  child: Row(
                    children: <Widget>[
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 32,
                          color: Colors.white,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              'TOCANDO DE',
                              style: TextStyle(
                                color: Colors.white.withAlpha(185),
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              audio.contextName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showAddToPlaylistSheet(context, song),
                        icon: const Icon(
                          Icons.more_horiz_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                        tooltip: 'Adicionar à playlist',
                      ),
                    ],
                  ),
                ),

                // Capa em destaque com Hero animation
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: Colors.black.withAlpha(120),
                              blurRadius: 28,
                              offset: const Offset(0, 14),
                            ),
                          ],
                        ),
                        child: Hero(
                          tag: 'album-art-${song.id}',
                          child: ArtworkImage(
                            imageUrl: song.coverUrl,
                            borderRadius: 10,
                            accentColor: song.accentColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                // Título, artista e botão de curtir
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            song.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            song.artistName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withAlpha(195),
                              fontSize: 15.5,
                              fontWeight: FontWeight.w500,
                            ),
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
                        color: isLiked ? AppColors.spotifyGreen : Colors.white,
                        size: 28,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Barra de progresso arrastável (seek)
                SliderTheme(
                  data: Theme.of(context).sliderTheme.copyWith(
                    trackHeight: 3.5,
                    activeTrackColor: Colors.white,
                    inactiveTrackColor: Colors.white.withAlpha(65),
                    thumbColor: Colors.white,
                  ),
                  child: Slider(
                    value: currentSeconds,
                    min: 0,
                    max: totalSeconds,
                    onChanged: (double value) {
                      setState(() => _draggingSeconds = value);
                    },
                    onChangeEnd: (double value) async {
                      setState(() => _draggingSeconds = null);
                      await audio.seek(Duration(seconds: value.round()));
                    },
                  ),
                ),

                // Tempos atual e restante (ex: 0:38 / -1:18 como no Figma)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      Text(
                        DurationFormatter.format(displayPosition),
                        style: TextStyle(
                          color: Colors.white.withAlpha(185),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        DurationFormatter.formatRemaining(
                          displayPosition,
                          audio.duration,
                        ),
                        style: TextStyle(
                          color: Colors.white.withAlpha(185),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Controles de reprodução (Shuffle, Anterior, Play/Pause, Próxima, Repeat)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    IconButton(
                      onPressed: audio.toggleShuffle,
                      icon: Icon(
                        Icons.shuffle_rounded,
                        size: 24,
                        color: audio.isShuffleEnabled
                            ? AppColors.spotifyGreen
                            : Colors.white.withAlpha(210),
                      ),
                      tooltip: 'Aleatório',
                    ),
                    IconButton(
                      onPressed: audio.previous,
                      icon: const Icon(
                        Icons.skip_previous_rounded,
                        size: 38,
                        color: Colors.white,
                      ),
                      tooltip: 'Anterior',
                    ),
                    GestureDetector(
                      onTap: audio.togglePlayPause,
                      child: Container(
                        width: 68,
                        height: 68,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: audio.isLoading
                              ? const SizedBox(
                                  width: 26,
                                  height: 26,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.8,
                                    color: Colors.black,
                                  ),
                                )
                              : Icon(
                                  audio.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 40,
                                  color: Colors.black,
                                ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: audio.next,
                      icon: const Icon(
                        Icons.skip_next_rounded,
                        size: 38,
                        color: Colors.white,
                      ),
                      tooltip: 'Próxima',
                    ),
                    IconButton(
                      onPressed: audio.cycleRepeatMode,
                      icon: Icon(
                        audio.repeatMode == AudioRepeatMode.one
                            ? Icons.repeat_one_rounded
                            : Icons.repeat_rounded,
                        size: 24,
                        color: audio.repeatMode != AudioRepeatMode.off
                            ? AppColors.spotifyGreen
                            : Colors.white.withAlpha(210),
                      ),
                      tooltip: 'Repetir',
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Linha de dispositivo, compartilhar e fila
                Row(
                  children: <Widget>[
                    const Icon(
                      Icons.bluetooth_audio_rounded,
                      size: 16,
                      color: AppColors.spotifyGreen,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'CARDOSO AUDIO',
                      style: TextStyle(
                        color: AppColors.spotifyGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => _showAddToPlaylistSheet(context, song),
                      icon: const Icon(
                        Icons.playlist_add_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      tooltip: 'Adicionar à playlist',
                    ),
                    IconButton(
                      onPressed: () => _showQueueSheet(context),
                      icon: const Icon(
                        Icons.queue_music_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      tooltip: 'Fila de reprodução',
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // Card Laranja "Lyrics" inspirado no rodapé da Tela 4 do Figma
                GestureDetector(
                  onTap: () => _showLyricsSheet(context, song),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.brandOrange,
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        const Text(
                          'Lyrics',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withAlpha(65),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                'MORE',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(
                                Icons.open_in_full_rounded,
                                size: 12,
                                color: Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showLyricsSheet(BuildContext context, Song song) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.brandOrange,
      showDragHandle: true,
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.68,
            ),
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    song.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    '${song.artistName} • ${song.album}',
                    style: TextStyle(
                      color: Colors.white.withAlpha(210),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    song.lyrics.isNotEmpty
                        ? song.lyrics
                        : 'Letra sincronizada não disponível para esta faixa instrumental.\n\nAproveite a batida no Cardoso Sound!',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      height: 1.55,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showQueueSheet(BuildContext context) {
    final AudioProvider audio = context.read<AudioProvider>();
    final CatalogProvider catalog = context.read<CatalogProvider>();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (BuildContext ctx) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.55,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: Text(
                    'Fila de reprodução',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: audio.queue.length,
                    itemBuilder: (BuildContext listCtx, int index) {
                      final Song item = audio.queue[index];
                      final bool active = index == audio.currentIndex;
                      return ListTile(
                        leading: ArtworkImage(
                          imageUrl: item.coverUrl,
                          width: 44,
                          height: 44,
                          borderRadius: 6,
                          accentColor: item.accentColor,
                        ),
                        title: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: active
                                ? AppColors.spotifyGreen
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          item.artistName,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        trailing: active
                            ? const Icon(
                                Icons.equalizer_rounded,
                                color: AppColors.spotifyGreen,
                              )
                            : null,
                        onTap: () {
                          catalog.recordRecentlyPlayed(item);
                          audio.playSong(item, queue: audio.queue);
                          Navigator.pop(ctx);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showAddToPlaylistSheet(BuildContext context, Song song) {
    final PlaylistProvider provider = context.read<PlaylistProvider>();
    final List<Playlist> playlists = provider.playlists;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      showDragHandle: true,
      builder: (BuildContext ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Salvar na playlist',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: playlists.length,
                  itemBuilder: (BuildContext _, int index) {
                    final Playlist playlist = playlists[index];
                    final bool exists = playlist.songs.any(
                      (Song s) => s.id == song.id,
                    );
                    return ListTile(
                      leading: ArtworkImage(
                        imageUrl: playlist.displayCoverUrl,
                        width: 44,
                        height: 44,
                        borderRadius: 6,
                        accentColor: playlist.accentColor,
                        fallbackIcon: Icons.queue_music_rounded,
                      ),
                      title: Text(playlist.name),
                      subtitle: Text('${playlist.trackCount} músicas'),
                      trailing: Icon(
                        exists
                            ? Icons.check_circle_rounded
                            : Icons.add_circle_outline_rounded,
                        color: exists
                            ? AppColors.spotifyGreen
                            : AppColors.textSecondary,
                      ),
                      onTap: () async {
                        Navigator.pop(ctx);
                        if (!exists) {
                          await provider.addSongToPlaylist(playlist.id, song);
                        }
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                exists
                                    ? 'Faixa já está em "${playlist.name}".'
                                    : 'Faixa adicionada em "${playlist.name}".',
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
