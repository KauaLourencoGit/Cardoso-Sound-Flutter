import 'package:flutter/material.dart';

/// Paleta oficial do Cardoso Sound (Dark Mode inspirado no Spotify + Figma Cardoso Sound).
class AppColors {
  AppColors._();

  // Superfícies Dark Mode
  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF181818);
  static const Color surfaceElevated = Color(0xFF282828);
  static const Color surfaceHighlight = Color(0xFF333333);
  static const Color navBarBackground = Color(0xFF1A1A1A);

  // Destaques da Marca (Figma Cardoso Sound)
  static const Color brandOrange = Color(0xFFE26D2C);
  static const Color brandOrangeLight = Color(0xFFF28B4E);
  static const Color spotifyGreen = Color(0xFF1ED760);
  static const Color spotifyGreenDark = Color(0xFF1DB954);

  // Gradientes característicos das telas do Figma
  static const Color albumCrimson = Color(0xFFA82A1E);
  static const Color albumCrimsonDark = Color(0xFF4F130D);
  static const Color profileTeal = Color(0xFF0E5A68);
  static const Color likedPurple = Color(0xFF5B3CE6);

  // Tipografia e divisores
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB3B3B3);
  static const Color textMuted = Color(0xFF7A7A7A);
  static const Color borderSubtle = Color(0xFF3E3E3E);
  static const Color danger = Color(0xFFE5484D);

  // Cores vibrantes para cards de gênero (Tela Buscar)
  static const Map<String, int> genreColorValues = <String, int>{
    'rock': 0xFFB8292F,
    'pop': 0xFF148A08,
    'electronic': 0xFF0D73EC,
    'hip-hop': 0xFFD8611B,
    'jazz': 0xFF8D67AB,
    'lo-fi': 0xFF1E6E75,
  };

  static int forGenreValue(String genre) {
    return genreColorValues[genre.toLowerCase()] ?? 0xFFE26D2C;
  }

  static Color forGenre(String genre) {
    return Color(forGenreValue(genre));
  }

  static String genreLabel(String slug) {
    switch (slug.toLowerCase()) {
      case 'rock':
        return 'Rock';
      case 'pop':
        return 'Pop';
      case 'electronic':
        return 'Eletrônica';
      case 'hip-hop':
        return 'Hip-Hop';
      case 'jazz':
        return 'Jazz';
      case 'lo-fi':
        return 'Lo-Fi';
      default:
        return slug.isEmpty
            ? 'Outros'
            : '${slug[0].toUpperCase()}${slug.substring(1)}';
    }
  }
}
