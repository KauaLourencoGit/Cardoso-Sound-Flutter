import 'package:flutter/material.dart';
import '../core/constants/api_constants.dart';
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
  /// quanto payloads planos ou variantes snake_case / objetos aninhados.
  factory Song.fromJson(Map<String, dynamic> json) {
    final dynamic artistField = json['artist'];
    String parsedArtistId = '';
    String parsedArtistName = 'Artista Desconhecido';
    String? parsedArtistAvatar;

    if (artistField is Map<String, dynamic>) {
      parsedArtistId = (artistField['id'] ?? '').toString();
      parsedArtistName = (artistField['name'] ?? parsedArtistName).toString();
      parsedArtistAvatar =
          artistField['avatarUrl']?.toString() ??
          artistField['avatar_url']?.toString() ??
          artistField['imageUrl']?.toString();
    } else if (artistField is String && artistField.isNotEmpty) {
      parsedArtistName = artistField;
      parsedArtistId = (json['artistId'] ?? json['artist_id'] ?? '').toString();
    } else {
      parsedArtistId = (json['artistId'] ?? json['artist_id'] ?? '').toString();
      parsedArtistName =
          (json['artistName'] ?? json['artist_name'] ?? parsedArtistName)
              .toString();
      parsedArtistAvatar =
          json['artistAvatarUrl']?.toString() ??
          json['artist_avatar_url']?.toString();
    }

    final String genre = _parseGenre(json['genre']);
    final String album = _parseAlbum(json['album']);
    final int fallbackAccentValue = AppColors.forGenreValue(genre);

    final String? rawCover =
        json['coverUrl']?.toString() ??
        json['cover_url']?.toString() ??
        json['artworkUrl']?.toString() ??
        json['artwork_url']?.toString() ??
        json['imageUrl']?.toString() ??
        json['image_url']?.toString();
    final String? rawAudio =
        json['audioUrl']?.toString() ??
        json['audio_url']?.toString() ??
        json['streamUrl']?.toString() ??
        json['stream_url']?.toString() ??
        json['url']?.toString();

    return Song(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? json['name'] ?? 'Faixa sem título').toString(),
      artistId: parsedArtistId,
      artistName: parsedArtistName,
      artistAvatarUrl: ApiConstants.resolveMediaUrl(parsedArtistAvatar),
      album: album,
      genre: genre,
      durationSeconds: _parseDurationSeconds(json),
      coverUrl: ApiConstants.resolveMediaUrl(rawCover),
      audioUrl: ApiConstants.resolveMediaUrl(rawAudio) ?? '',
      accentColorValue:
          (json['accentColorValue'] as num?)?.toInt() ?? fallbackAccentValue,
      lyrics: (json['lyrics'] ?? '').toString(),
    );
  }

  static String _parseGenre(dynamic rawGenre) {
    if (rawGenre is Map<String, dynamic>) {
      final String value =
          (rawGenre['slug'] ?? rawGenre['name'] ?? 'pop').toString().trim();
      return value.isEmpty ? 'pop' : value.toLowerCase();
    }
    final String value = (rawGenre ?? 'pop').toString().trim();
    return value.isEmpty ? 'pop' : value.toLowerCase();
  }

  static String _parseAlbum(dynamic rawAlbum) {
    if (rawAlbum is Map<String, dynamic>) {
      final String value =
          (rawAlbum['title'] ?? rawAlbum['name'] ?? 'Single').toString().trim();
      return value.isEmpty ? 'Single' : value;
    }
    final String value = (rawAlbum ?? 'Single').toString().trim();
    return value.isEmpty ? 'Single' : value;
  }

  static int _parseDurationSeconds(Map<String, dynamic> json) {
    final dynamic raw =
        json['durationSeconds'] ??
        json['duration_seconds'] ??
        json['duration'] ??
        json['durationMs'] ??
        json['duration_ms'];

    int? parsed;
    if (raw is num) {
      parsed = raw.round();
    } else if (raw is String) {
      parsed = int.tryParse(raw.trim()) ?? double.tryParse(raw.trim())?.round();
    }

    if (parsed == null || parsed <= 0) return 210;
    // Se veio em milissegundos (ex: durationMs ou valor > 10000), converte para segundos
    if (json.containsKey('durationMs') ||
        json.containsKey('duration_ms') ||
        parsed > 10000) {
      return (parsed / 1000).round().clamp(1, 36000);
    }
    return parsed;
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
