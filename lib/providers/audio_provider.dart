import 'dart:async';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song.dart';

enum AudioRepeatMode { off, all, one }

/// Provider global de reprodução de áudio usando `just_audio`.
///
/// Controla fila de reprodução, progresso em tempo real, seek,
/// modo aleatório (shuffle), repetição e fallback seguro caso
/// o emulador esteja completamente sem acesso à internet.
class AudioProvider extends ChangeNotifier {
  final AudioPlayer _player = AudioPlayer();
  final Random _random = Random();

  final List<StreamSubscription<dynamic>> _subscriptions =
      <StreamSubscription<dynamic>>[];

  List<Song> _queue = <Song>[];
  int _currentIndex = -1;
  String _contextName = 'Cardoso Sound';

  bool _isPlaying = false;
  bool _isLoading = false;
  bool _isShuffleEnabled = false;
  AudioRepeatMode _repeatMode = AudioRepeatMode.off;

  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _lastError;

  // Fallback de simulação visual caso o stream externo falhe em emulador offline
  Timer? _fallbackTimer;
  bool _usingSimulatedPlayback = false;

  AudioProvider() {
    _bindPlayerStreams();
  }

  Song? get currentSong =>
      (_currentIndex >= 0 && _currentIndex < _queue.length)
      ? _queue[_currentIndex]
      : null;

  List<Song> get queue => List<Song>.unmodifiable(_queue);
  int get currentIndex => _currentIndex;
  String get contextName => _contextName;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get isShuffleEnabled => _isShuffleEnabled;
  AudioRepeatMode get repeatMode => _repeatMode;
  Duration get position => _position;
  Duration get duration =>
      _duration > Duration.zero
      ? _duration
      : (currentSong?.duration ?? const Duration(minutes: 3));
  String? get lastError => _lastError;
  bool get hasActiveSong => currentSong != null;

  double get progress {
    final int totalMs = duration.inMilliseconds;
    if (totalMs <= 0) return 0;
    return (_position.inMilliseconds / totalMs).clamp(0.0, 1.0);
  }

  void _bindPlayerStreams() {
    _subscriptions.add(
      _player.positionStream.listen((Duration pos) {
        if (!_usingSimulatedPlayback) {
          _position = pos;
          notifyListeners();
        }
      }),
    );

    _subscriptions.add(
      _player.durationStream.listen((Duration? dur) {
        if (!_usingSimulatedPlayback && dur != null && dur > Duration.zero) {
          _duration = dur;
          notifyListeners();
        }
      }),
    );

    _subscriptions.add(
      _player.playerStateStream.listen((PlayerState state) {
        if (_usingSimulatedPlayback) return;
        _isPlaying = state.playing;
        _isLoading =
            state.processingState == ProcessingState.loading ||
            state.processingState == ProcessingState.buffering;

        if (state.processingState == ProcessingState.completed) {
          _handleTrackCompleted();
        } else {
          notifyListeners();
        }
      }),
    );
  }

  Future<void> playSong(
    Song song, {
    List<Song>? queue,
    String? contextName,
  }) async {
    _stopFallbackTimer();
    _usingSimulatedPlayback = false;
    _lastError = null;

    if (queue != null && queue.isNotEmpty) {
      _queue = List<Song>.from(queue);
      final int idx = _queue.indexWhere((Song s) => s.id == song.id);
      if (idx == -1) {
        _queue.insert(0, song);
        _currentIndex = 0;
      } else {
        _currentIndex = idx;
      }
    } else if (_queue.isEmpty) {
      _queue = <Song>[song];
      _currentIndex = 0;
    } else {
      final int idx = _queue.indexWhere((Song s) => s.id == song.id);
      if (idx == -1) {
        _queue.insert(0, song);
        _currentIndex = 0;
      } else {
        _currentIndex = idx;
      }
    }

    if (contextName != null && contextName.trim().isNotEmpty) {
      _contextName = contextName.trim();
    }

    await _loadAndPlayCurrent();
  }

  Future<void> playPlaylist(List<Song> songs, {required String name}) async {
    if (songs.isEmpty) return;
    await playSong(songs.first, queue: songs, contextName: name);
  }

  Future<void> _loadAndPlayCurrent() async {
    final Song? song = currentSong;
    if (song == null) return;

    _stopFallbackTimer();
    _usingSimulatedPlayback = false;
    _isLoading = true;
    _position = Duration.zero;
    _duration = song.duration;
    _lastError = null;
    notifyListeners();

    try {
      if (song.audioUrl.isEmpty) {
        throw Exception('URL de áudio vazia');
      }
      final Duration? loadedDuration = await _player
          .setUrl(song.audioUrl)
          .timeout(const Duration(seconds: 15));
      if (loadedDuration != null && loadedDuration > Duration.zero) {
        _duration = loadedDuration;
      }
      _isLoading = false;
      _isPlaying = true;
      notifyListeners();
      unawaited(_player.play());
    } catch (e) {
      debugPrint(
        '[AudioProvider] Falha ao reproduzir "${song.title}" (${song.audioUrl}): $e',
      );
      // Caso o dispositivo esteja totalmente offline ou o stream falhe, ativa simulação suave.
      _usingSimulatedPlayback = true;
      _isLoading = false;
      _isPlaying = true;
      _lastError = song.audioUrl.isEmpty
          ? 'Faixa sem URL de áudio configurada na API (modo simulação).'
          : 'Áudio em modo simulação (verifique a URL do stream ou a rede do emulador).';
      _startFallbackTimer();
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    if (currentSong == null) return;
    if (_usingSimulatedPlayback) {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        _startFallbackTimer();
      } else {
        _stopFallbackTimer();
      }
      notifyListeners();
      return;
    }

    if (_isPlaying) {
      await _player.pause();
    } else {
      await _player.play();
    }
  }

  Future<void> seek(Duration position) async {
    final Duration clamped = Duration(
      milliseconds: position.inMilliseconds.clamp(0, duration.inMilliseconds),
    );
    _position = clamped;
    notifyListeners();

    if (!_usingSimulatedPlayback) {
      try {
        await _player.seek(clamped);
      } catch (_) {}
    }
  }

  Future<void> next() async {
    if (_queue.isEmpty) return;

    if (_repeatMode == AudioRepeatMode.one) {
      await seek(Duration.zero);
      if (!_isPlaying) {
        await togglePlayPause();
      }
      return;
    }

    if (_isShuffleEnabled && _queue.length > 1) {
      int nextIndex = _currentIndex;
      while (nextIndex == _currentIndex) {
        nextIndex = _random.nextInt(_queue.length);
      }
      _currentIndex = nextIndex;
    } else if (_currentIndex + 1 < _queue.length) {
      _currentIndex++;
    } else if (_repeatMode == AudioRepeatMode.all) {
      _currentIndex = 0;
    } else {
      _currentIndex = 0;
    }

    await _loadAndPlayCurrent();
  }

  Future<void> previous() async {
    if (_queue.isEmpty) return;

    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }

    if (_currentIndex > 0) {
      _currentIndex--;
    } else {
      _currentIndex = _queue.length - 1;
    }

    await _loadAndPlayCurrent();
  }

  void toggleShuffle() {
    _isShuffleEnabled = !_isShuffleEnabled;
    notifyListeners();
  }

  void cycleRepeatMode() {
    switch (_repeatMode) {
      case AudioRepeatMode.off:
        _repeatMode = AudioRepeatMode.all;
      case AudioRepeatMode.all:
        _repeatMode = AudioRepeatMode.one;
      case AudioRepeatMode.one:
        _repeatMode = AudioRepeatMode.off;
    }
    notifyListeners();
  }

  void clearError() {
    _lastError = null;
    notifyListeners();
  }

  void _handleTrackCompleted() {
    if (_repeatMode == AudioRepeatMode.one) {
      unawaited(seek(Duration.zero));
      unawaited(_player.play());
      return;
    }
    if (_currentIndex + 1 < _queue.length || _repeatMode == AudioRepeatMode.all) {
      unawaited(next());
      return;
    }
    _isPlaying = false;
    _position = Duration.zero;
    notifyListeners();
  }

  void _startFallbackTimer() {
    _stopFallbackTimer();
    _fallbackTimer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!_isPlaying) return;
      final Duration nextPos = _position + const Duration(seconds: 1);
      if (nextPos >= duration) {
        _handleTrackCompleted();
      } else {
        _position = nextPos;
        notifyListeners();
      }
    });
  }

  void _stopFallbackTimer() {
    _fallbackTimer?.cancel();
    _fallbackTimer = null;
  }

  @override
  void dispose() {
    _stopFallbackTimer();
    for (final StreamSubscription<dynamic> sub in _subscriptions) {
      sub.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}
