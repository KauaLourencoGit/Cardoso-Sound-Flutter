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
    return Artist(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? 'Artista Desconhecido').toString(),
      bio: json['bio']?.toString(),
      avatarUrl: json['avatarUrl']?.toString() ?? json['avatar_url']?.toString(),
      trackCount: (json['trackCount'] as num?)?.toInt() ?? 0,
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
