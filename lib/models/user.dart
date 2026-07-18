class User {
  final String id;
  final String username;
  final String nickname;
  final String avatar;
  final String email;
  final String bio;
  final int gender; // 0未设 1男 2女 3其他
  final int level;
  final int exp;
  final int coins;
  final int vipLevel;
  final String? vipExpireTime;
  final String role; // admin, user, vip
  final String createdAt;

  User({
    required this.id,
    required this.username,
    this.nickname = '',
    this.avatar = '',
    this.email = '',
    this.bio = '',
    this.gender = 0,
    this.level = 1,
    this.exp = 0,
    this.coins = 0,
    this.vipLevel = 0,
    this.vipExpireTime,
    this.role = 'user',
    this.createdAt = '',
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id']?.toString() ?? '',
    username: json['username'] ?? '',
    nickname: json['nickname'] ?? json['username'] ?? '',
    avatar: json['avatar_url'] ?? json['avatar'] ?? '',
    email: json['email'] ?? '',
    bio: json['bio'] ?? '',
    gender: json['gender'] ?? 0,
    level: json['level'] ?? 1,
    exp: json['experience'] ?? json['exp'] ?? 0,
    coins: json['coins'] ?? json['balance'] ?? 0,
    vipLevel: json['vip_level'] ?? 0,
    vipExpireTime: json['vip_expire_time'],
    role: json['role'] ?? 'user',
    createdAt: json['created_at'] ?? '',
  );

  bool get isVip {
    if (vipLevel <= 0) return false;
    if (vipExpireTime == null) return true;
    final expireDate = DateTime.tryParse(vipExpireTime!);
    return expireDate != null && expireDate.isAfter(DateTime.now());
  }
  bool get isAdmin => role == 'admin';
}
