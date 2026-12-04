import '../core/constants/api_constants.dart';

/// Modelo de Artista compatível com `GET /api/v1/artists` da `cardoso-sound-api`.
class Artist {
  final String id;
  final String name;
  final String? bio;
  final String? avatarUrl;
  final int trackCount;

  const Artist({
    required this.id,
    required this.name,
    this.bio,
    this.avatarUrl,
    this.trackCount = 0,
  });

  factory Artist.fromJson(Map<String, dynamic> json) {
    final dynamic countObj = json['_count'];
    final int parsedTrackCount =
        (json['trackCount'] as num?)?.toInt() ??
        (json['track_count'] as num?)?.toInt() ??
        (countObj is Map<String, dynamic>
            ? (countObj['tracks'] as num?)?.toInt()
            : null) ??
        0;

    final String? rawAvatar =
        json['avatarUrl']?.toString() ??
        json['avatar_url']?.toString() ??
        json['imageUrl']?.toString() ??
        json['image_url']?.toString();

    return Artist(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Artista Desconhecido').toString(),
      bio: json['bio']?.toString(),
      avatarUrl: ApiConstants.resolveMediaUrl(rawAvatar),
      trackCount: parsedTrackCount,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'bio': bio,
      'avatarUrl': avatarUrl,
      'trackCount': trackCount,
    };
  }
}
