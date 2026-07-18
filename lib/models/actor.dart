class Actor {
  final String id;
  final String name;
  final String? nameEn;
  final String avatar;
  final String? cover;
  final String? description;
  final String? gender;
  final String? birthDate;
  final String? nationality;
  final int? heightCm;
  final int fans;
  final int videoCount;
  final bool isFollowed;

  Actor({
    required this.id,
    required this.name,
    this.nameEn,
    required this.avatar,
    this.cover,
    this.description,
    this.gender,
    this.birthDate,
    this.nationality,
    this.heightCm,
    this.fans = 0,
    this.videoCount = 0,
    this.isFollowed = false,
  });

  factory Actor.fromJson(Map<String, dynamic> json) => Actor(
    id: json['id']?.toString() ?? '',
    name: json['name'] ?? '',
    nameEn: json['name_en'],
    avatar: json['avatar'] ?? '',
    cover: json['cover'],
    description: json['bio'] ?? json['description'],
    gender: json['gender'],
    birthDate: json['birthday'] ?? json['birth_date'],
    nationality: json['country'] ?? json['nationality'],
    heightCm: json['height_cm'],
    fans: json['fans'] ?? json['view_count'] ?? 0,
    videoCount: json['video_count'] ?? 0,
    isFollowed: json['is_followed'] ?? false,
  );
}
