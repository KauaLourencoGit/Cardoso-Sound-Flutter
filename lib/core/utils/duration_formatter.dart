/// Utilitários para formatação de duração musical.
class DurationFormatter {
  DurationFormatter._();

  /// Formata como `m:ss` (ex: `0:38`, `3:45`).
  static String format(Duration duration) {
    final int totalSeconds = duration.inSeconds.clamp(0, 359999);
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    final String paddedSeconds = seconds.toString().padLeft(2, '0');
    return '$minutes:$paddedSeconds';
  }

  /// Formata o tempo restante com sinal negativo (ex: `-1:18`), conforme o Figma.
  static String formatRemaining(Duration position, Duration total) {
    final int remaining = (total.inSeconds - position.inSeconds).clamp(0, 359999);
    return '-${format(Duration(seconds: remaining))}';
  }

  /// Formata a duração total de uma playlist (ex: `24 min` ou `1 h 12 min`).
  static String formatTotalMinutes(int totalSeconds) {
    final int totalMinutes = (totalSeconds / 60).ceil();
    if (totalMinutes < 60) {
      return '$totalMinutes min';
    }
    final int hours = totalMinutes ~/ 60;
    final int minutes = totalMinutes % 60;
    return minutes == 0 ? '$hours h' : '$hours h $minutes min';
  }
}
