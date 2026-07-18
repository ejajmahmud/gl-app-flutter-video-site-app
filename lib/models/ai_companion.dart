class AICompanion {
  final String id;
  final String name;
  final String avatar;
  final String personality;
  final String description;
  final double affection;
  final String gender;
  final String style;
  final int level;
  final int chatCount;
  final bool isActive;
  final String? lastChatTime;
  final String? createdAt;

  AICompanion({
    required this.id,
    required this.name,
    this.avatar = '',
    this.personality = '',
    this.description = '',
    this.affection = 0.0,
    this.gender = 'female',
    this.style = 'cute',
    this.level = 1,
    this.chatCount = 0,
    this.isActive = false,
    this.lastChatTime,
    this.createdAt,
  });

  factory AICompanion.fromJson(Map<String, dynamic> json) => AICompanion(
    id: json['id']?.toString() ?? '',
    name: json['name'] ?? '',
    avatar: json['avatar_url'] ?? json['avatar'] ?? '',
    personality: json['personality'] ?? json['persona'] ?? '',
    description: json['description'] ?? '',
    affection: (json['affection'] ?? json['affinity_score'] ?? 0).toDouble(),
    gender: json['gender'] ?? 'female',
    style: json['style'] ?? 'cute',
    level: json['level'] ?? 1,
    chatCount: json['chat_count'] ?? 0,
    isActive: json['is_active'] ?? false,
    lastChatTime: json['last_chat_time'],
    createdAt: json['created_at'],
  );
}

class AIChatMessage {
  final String id;
  final String companionId;
  final String role; // user, ai
  final String content;
  final String time;
  final bool isSynced;

  AIChatMessage({
    required this.id,
    required this.companionId,
    required this.role,
    required this.content,
    required this.time,
    this.isSynced = false,
  });

  factory AIChatMessage.fromJson(Map<String, dynamic> json) => AIChatMessage(
    id: json['id']?.toString() ?? '',
    companionId: json['companion_id']?.toString() ?? '',
    role: json['role'] ?? 'user',
    content: json['content'] ?? '',
    time: json['time'] ?? json['created_at'] ?? DateTime.now().toIso8601String(),
    isSynced: json['is_synced'] ?? true,
  );
}
