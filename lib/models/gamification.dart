class Task {
  final int id;
  final String type; // daily, weekly, achievement
  final String name;
  final String description;
  final int reward;
  final int expReward;
  final int target;
  final int progress;
  final String status; // active, completed, claimed
  final int sortOrder;
  final bool enabled;
  final DateTime? completedAt;
  final DateTime? claimedAt;

  const Task({
    required this.id,
    required this.type,
    required this.name,
    this.description = '',
    this.reward = 0,
    this.expReward = 0,
    this.target = 1,
    this.progress = 0,
    this.status = 'active',
    this.sortOrder = 0,
    this.enabled = true,
    this.completedAt,
    this.claimedAt,
  });

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int,
      type: json['type'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      reward: json['reward'] as int? ?? 0,
      expReward: json['exp_reward'] as int? ?? 0,
      target: json['target'] as int? ?? 1,
      progress: json['progress'] as int? ?? 0,
      status: json['status'] as String? ?? 'active',
      sortOrder: json['sort_order'] as int? ?? 0,
      enabled: json['enabled'] as bool? ?? true,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      claimedAt: json['claimed_at'] != null
          ? DateTime.parse(json['claimed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'name': name,
      'description': description,
      'reward': reward,
      'exp_reward': expReward,
      'target': target,
      'progress': progress,
      'status': status,
      'sort_order': sortOrder,
      'enabled': enabled,
      'completed_at': completedAt?.toIso8601String(),
      'claimed_at': claimedAt?.toIso8601String(),
    };
  }

  double get progressPercent =>
      target > 0 ? (progress / target).clamp(0.0, 1.0) : 0.0;

  bool get isCompleted => status == 'completed' || status == 'claimed';

  bool get canClaim => status == 'completed';
}

class Achievement {
  final int id;
  final String name;
  final String description;
  final String icon;
  final String category; // login, watch, share, invite, checkin, special
  final String requirement;
  final int reward;
  final int expReward;
  final int level;
  final int sortOrder;
  final bool enabled;
  final int progress;
  final int target;
  final String userStatus; // active, unlocked, claimed
  final DateTime? earnedAt;
  final DateTime? claimedAt;

  const Achievement({
    required this.id,
    required this.name,
    this.description = '',
    this.icon = '',
    this.category = '',
    this.requirement = '',
    this.reward = 0,
    this.expReward = 0,
    this.level = 1,
    this.sortOrder = 0,
    this.enabled = true,
    this.progress = 0,
    this.target = 1,
    this.userStatus = 'active',
    this.earnedAt,
    this.claimedAt,
  });

  factory Achievement.fromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
      category: json['category'] as String? ?? '',
      requirement: json['requirement'] as String? ?? '',
      reward: json['reward'] as int? ?? 0,
      expReward: json['exp_reward'] as int? ?? 0,
      level: json['level'] as int? ?? 1,
      sortOrder: json['sort_order'] as int? ?? 0,
      enabled: json['enabled'] as bool? ?? true,
      progress: json['progress'] as int? ?? 0,
      target: json['target'] as int? ?? 1,
      userStatus: json['user_status'] as String? ?? 'active',
      earnedAt: json['earned_at'] != null
          ? DateTime.parse(json['earned_at'] as String)
          : null,
      claimedAt: json['claimed_at'] != null
          ? DateTime.parse(json['claimed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'category': category,
      'requirement': requirement,
      'reward': reward,
      'exp_reward': expReward,
      'level': level,
      'sort_order': sortOrder,
      'enabled': enabled,
      'progress': progress,
      'target': target,
      'user_status': userStatus,
      'earned_at': earnedAt?.toIso8601String(),
      'claimed_at': claimedAt?.toIso8601String(),
    };
  }

  double get progressPercent =>
      target > 0 ? (progress / target).clamp(0.0, 1.0) : 0.0;

  bool get isUnlocked => userStatus == 'unlocked' || userStatus == 'claimed';

  bool get isClaimed => userStatus == 'claimed';
}

class Badge {
  final int id;
  final String name;
  final String description;
  final String icon;
  final String category;
  final int level;
  final bool isEquipped;
  final DateTime? earnedAt;

  const Badge({
    required this.id,
    required this.name,
    this.description = '',
    this.icon = '',
    this.category = '',
    this.level = 1,
    this.isEquipped = false,
    this.earnedAt,
  });

  factory Badge.fromJson(Map<String, dynamic> json) {
    return Badge(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
      category: json['category'] as String? ?? '',
      level: json['level'] as int? ?? 1,
      isEquipped: json['is_equipped'] as bool? ?? false,
      earnedAt: json['earned_at'] != null
          ? DateTime.parse(json['earned_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'category': category,
      'level': level,
      'is_equipped': isEquipped,
      'earned_at': earnedAt?.toIso8601String(),
    };
  }
}
