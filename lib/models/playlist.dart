import 'package:flutter/material.dart';
import 'song.dart';

/// Modelo de Playlist para o CRUD completo (local + sincronização opcional com a API).
class Playlist {
  final String id;
  final String name;
  final String description;
  final String? coverUrl;
  final int accentColorValue;
  final List<Song> songs;
  final int likesCount;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSyncedWithApi;

  const Playlist({
    required this.id,
    required this.name,
    this.description = '',
    this.coverUrl,
    this.accentColorValue = 0xFFA82A1E,
    this.songs = const <Song>[],
    this.likesCount = 0,
    required this.createdAt,
    required this.updatedAt,
    this.isSyncedWithApi = false,
  });

  int get trackCount => songs.length;

  int get totalDurationSeconds =>
      songs.fold<int>(0, (int sum, Song song) => sum + song.durationSeconds);

  Color get accentColor {
    if (songs.isNotEmpty) {
      return songs.first.accentColor;
    }
    return Color(accentColorValue);
  }

  String? get displayCoverUrl {
    if (coverUrl != null && coverUrl!.isNotEmpty) {
      return coverUrl;
    }
    if (songs.isNotEmpty) {
      return songs.first.coverUrl;
    }
    return null;
  }

  Playlist copyWith({
    String? id,
    String? name,
    String? description,
    String? coverUrl,
    int? accentColorValue,
    List<Song>? songs,
    int? likesCount,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSyncedWithApi,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      accentColorValue: accentColorValue ?? this.accentColorValue,
      songs: songs ?? this.songs,
      likesCount: likesCount ?? this.likesCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSyncedWithApi: isSyncedWithApi ?? this.isSyncedWithApi,
    );
  }

  factory Playlist.fromJson(Map<String, dynamic> json) {
    final List<dynamic> rawTracks =
        (json['tracks'] as List<dynamic>?) ?? const <dynamic>[];
    final List<Song> parsedSongs = rawTracks
        .whereType<Map<String, dynamic>>()
        .map(Song.fromJson)
        .toList();

    return Playlist(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Playlist sem nome').toString(),
      description: (json['description'] ?? '').toString(),
      coverUrl: json['coverUrl']?.toString(),
      songs: parsedSongs,
      likesCount: (json['likesCount'] as num?)?.toInt() ?? 0,
      createdAt:
          DateTime.tryParse((json['createdAt'] ?? '').toString()) ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse((json['updatedAt'] ?? '').toString()) ??
          DateTime.now(),
      isSyncedWithApi: true,
    );
  }
}
