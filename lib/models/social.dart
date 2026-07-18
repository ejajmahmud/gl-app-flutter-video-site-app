class Follow {
  final int id;
  final int followerId;
  final int followingId;
  final String status; // pending, accepted, rejected
  final DateTime createdAt;

  const Follow({
    required this.id,
    required this.followerId,
    required this.followingId,
    required this.status,
    required this.createdAt,
  });

  factory Follow.fromJson(Map<String, dynamic> json) {
    return Follow(
      id: json['id'] as int,
      followerId: json['follower_id'] as int,
      followingId: json['following_id'] as int,
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'follower_id': followerId,
      'following_id': followingId,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class FollowUser {
  final int id;
  final String username;
  final String nickname;
  final String avatar;
  final String bio;
  final int level;
  final int coins;
  final bool isFollowed;
  final bool isMutual;
  final DateTime? followedAt;

  const FollowUser({
    required this.id,
    required this.username,
    this.nickname = '',
    this.avatar = '',
    this.bio = '',
    this.level = 1,
    this.coins = 0,
    this.isFollowed = false,
    this.isMutual = false,
    this.followedAt,
  });

  factory FollowUser.fromJson(Map<String, dynamic> json) {
    return FollowUser(
      id: json['id'] as int,
      username: json['username'] as String,
      nickname: json['nickname'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      level: json['level'] as int? ?? 1,
      coins: json['coins'] as int? ?? 0,
      isFollowed: json['is_followed'] as bool? ?? false,
      isMutual: json['is_mutual'] as bool? ?? false,
      followedAt: json['followed_at'] != null
          ? DateTime.parse(json['followed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'nickname': nickname,
      'avatar': avatar,
      'bio': bio,
      'level': level,
      'coins': coins,
      'is_followed': isFollowed,
      'is_mutual': isMutual,
      'followed_at': followedAt?.toIso8601String(),
    };
  }
}

class Moment {
  final int id;
  final int userId;
  final String username;
  final String nickname;
  final String avatar;
  final String content;
  final List<String> images;
  final int videoId;
  final int likeCount;
  final int commentCount;
  final int shareCount;
  final bool isLiked;
  final DateTime createdAt;

  const Moment({
    required this.id,
    required this.userId,
    required this.username,
    this.nickname = '',
    this.avatar = '',
    required this.content,
    this.images = const [],
    this.videoId = 0,
    this.likeCount = 0,
    this.commentCount = 0,
    this.shareCount = 0,
    this.isLiked = false,
    required this.createdAt,
  });

  factory Moment.fromJson(Map<String, dynamic> json) {
    return Moment(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      username: json['username'] as String,
      nickname: json['nickname'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
      content: json['content'] as String,
      images: (json['images'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      videoId: json['video_id'] as int? ?? 0,
      likeCount: json['like_count'] as int? ?? 0,
      commentCount: json['comment_count'] as int? ?? 0,
      shareCount: json['share_count'] as int? ?? 0,
      isLiked: json['is_liked'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'username': username,
      'nickname': nickname,
      'avatar': avatar,
      'content': content,
      'images': images,
      'video_id': videoId,
      'like_count': likeCount,
      'comment_count': commentCount,
      'share_count': shareCount,
      'is_liked': isLiked,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class MomentComment {
  final int id;
  final int momentId;
  final int userId;
  final String username;
  final String nickname;
  final String avatar;
  final String content;
  final int parentId;
  final int likeCount;
  final bool isLiked;
  final List<MomentComment> replies;
  final DateTime createdAt;

  const MomentComment({
    required this.id,
    required this.momentId,
    required this.userId,
    required this.username,
    this.nickname = '',
    this.avatar = '',
    required this.content,
    this.parentId = 0,
    this.likeCount = 0,
    this.isLiked = false,
    this.replies = const [],
    required this.createdAt,
  });

  factory MomentComment.fromJson(Map<String, dynamic> json) {
    return MomentComment(
      id: json['id'] as int,
      momentId: json['moment_id'] as int,
      userId: json['user_id'] as int,
      username: json['username'] as String,
      nickname: json['nickname'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
      content: json['content'] as String,
      parentId: json['parent_id'] as int? ?? 0,
      likeCount: json['like_count'] as int? ?? 0,
      isLiked: json['is_liked'] as bool? ?? false,
      replies: (json['replies'] as List<dynamic>?)
              ?.map((e) => MomentComment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'moment_id': momentId,
      'user_id': userId,
      'username': username,
      'nickname': nickname,
      'avatar': avatar,
      'content': content,
      'parent_id': parentId,
      'like_count': likeCount,
      'is_liked': isLiked,
      'replies': replies.map((e) => e.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
