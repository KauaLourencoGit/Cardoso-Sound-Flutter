import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Modelo de Música/Faixa compatível com `GET /api/v1/tracks` da `cardoso-sound-api`.
class Song {
  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final String? artistAvatarUrl;
  final String album;
  final String genre;
  final int durationSeconds;
  final String? coverUrl;
  final String audioUrl;
  final int accentColorValue;
  final String lyrics;

  const Song({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    this.artistAvatarUrl,
    required this.album,
    required this.genre,
    required this.durationSeconds,
    this.coverUrl,
    required this.audioUrl,
    this.accentColorValue = 0xFFA82A1E,
    this.lyrics = '',
  });

  Duration get duration => Duration(seconds: durationSeconds);
  Color get accentColor => Color(accentColorValue);

  /// Suporta tanto o contrato oficial da `cardoso-sound-api` (com objeto `artist` embutido)
  /// quanto payloads planos alternativos.
  factory Song.fromJson(Map<String, dynamic> json) {
    final dynamic artistField = json['artist'];
    String parsedArtistId = '';
    String parsedArtistName = 'Artista Desconhecido';
    String? parsedArtistAvatar;

    if (artistField is Map<String, dynamic>) {
      parsedArtistId = (artistField['id'] ?? '').toString();
      parsedArtistName = (artistField['name'] ?? parsedArtistName).toString();
      parsedArtistAvatar = artistField['avatarUrl']?.toString();
    } else if (artistField is String && artistField.isNotEmpty) {
      parsedArtistName = artistField;
    } else {
      parsedArtistId = (json['artistId'] ?? json['artist_id'] ?? '').toString();
      parsedArtistName =
          (json['artistName'] ?? json['artist_name'] ?? parsedArtistName)
              .toString();
    }

    final String genre = (json['genre'] ?? 'pop').toString().toLowerCase();
    final int fallbackAccentValue = AppColors.forGenreValue(genre);

    return Song(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? 'Faixa sem título').toString(),
      artistId: parsedArtistId,
      artistName: parsedArtistName,
      artistAvatarUrl: parsedArtistAvatar,
      album: (json['album'] ?? 'Single').toString(),
      genre: genre,
      durationSeconds:
          (json['durationSeconds'] as num?)?.toInt() ??
          (json['duration_seconds'] as num?)?.toInt() ??
          210,
      coverUrl: json['coverUrl']?.toString() ?? json['cover_url']?.toString(),
      audioUrl: (json['audioUrl'] ?? json['audio_url'] ?? '').toString(),
      accentColorValue:
          (json['accentColorValue'] as num?)?.toInt() ?? fallbackAccentValue,
      lyrics: (json['lyrics'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'album': album,
      'genre': genre,
      'durationSeconds': durationSeconds,
      'coverUrl': coverUrl,
      'audioUrl': audioUrl,
      'artist': <String, dynamic>{
        'id': artistId,
        'name': artistName,
        'avatarUrl': artistAvatarUrl,
      },
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Song && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
