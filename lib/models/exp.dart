class LevelConfig {
  final int level;
  final String name;
  final String icon;
  final int minExp;
  final int maxExp;
  final List<String> privileges;
  final int coinReward;

  const LevelConfig({
    required this.level,
    required this.name,
    this.icon = '',
    required this.minExp,
    required this.maxExp,
    this.privileges = const [],
    this.coinReward = 0,
  });

  factory LevelConfig.fromJson(Map<String, dynamic> json) {
    return LevelConfig(
      level: json['level'] as int,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? '',
      minExp: json['min_exp'] as int,
      maxExp: json['max_exp'] as int,
      privileges: (json['privileges'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      coinReward: json['coin_reward'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'name': name,
      'icon': icon,
      'min_exp': minExp,
      'max_exp': maxExp,
      'privileges': privileges,
      'coin_reward': coinReward,
    };
  }

  int get expRequired => maxExp - minExp;
}

class ExpRecord {
  final int id;
  final int userId;
  final int amount;
  final String type; // watch, share, comment, checkin, invite, task, achievement, system
  final String description;
  final int refId;
  final String refType;
  final int balanceAfter;
  final DateTime createdAt;

  const ExpRecord({
    required this.id,
    required this.userId,
    required this.amount,
    required this.type,
    this.description = '',
    this.refId = 0,
    this.refType = '',
    required this.balanceAfter,
    required this.createdAt,
  });

  factory ExpRecord.fromJson(Map<String, dynamic> json) {
    return ExpRecord(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      amount: json['amount'] as int,
      type: json['type'] as String,
      description: json['description'] as String? ?? '',
      refId: json['ref_id'] as int? ?? 0,
      refType: json['ref_type'] as String? ?? '',
      balanceAfter: json['balance_after'] as int,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'amount': amount,
      'type': type,
      'description': description,
      'ref_id': refId,
      'ref_type': refType,
      'balance_after': balanceAfter,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class UserLevel {
  final int userId;
  final int level;
  final int experience;
  final int currentLevelExp;
  final int nextLevelExp;
  final String levelName;
  final String levelIcon;
  final double progressPercent;

  const UserLevel({
    required this.userId,
    required this.level,
    required this.experience,
    required this.currentLevelExp,
    required this.nextLevelExp,
    this.levelName = '',
    this.levelIcon = '',
    this.progressPercent = 0.0,
  });

  factory UserLevel.fromJson(Map<String, dynamic> json) {
    return UserLevel(
      userId: json['user_id'] as int,
      level: json['level'] as int,
      experience: json['experience'] as int,
      currentLevelExp: json['current_level_exp'] as int,
      nextLevelExp: json['next_level_exp'] as int,
      levelName: json['level_name'] as String? ?? '',
      levelIcon: json['level_icon'] as String? ?? '',
      progressPercent: json['progress_percent'] as double? ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'level': level,
      'experience': experience,
      'current_level_exp': currentLevelExp,
      'next_level_exp': nextLevelExp,
      'level_name': levelName,
      'level_icon': levelIcon,
      'progress_percent': progressPercent,
    };
  }

  int get expToNextLevel => nextLevelExp - experience;

  bool get isMaxLevel => nextLevelExp == 0 || nextLevelExp <= currentLevelExp;
}
