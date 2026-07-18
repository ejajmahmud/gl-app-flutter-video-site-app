class Comment {
  final String id;
  final String userId;
  final String username;
  final String userAvatar;
  final String videoId;
  final String content;
  final int likeCount;
  final int replyCount;
  final String createdAt;
  final bool isPinned;
  final List<Comment> replies;
  final bool? isLiked;

  Comment({
    required this.id,
    required this.userId,
    required this.username,
    this.userAvatar = '',
    required this.videoId,
    required this.content,
    this.likeCount = 0,
    this.replyCount = 0,
    this.createdAt = '',
    this.isPinned = false,
    this.replies = const [],
    this.isLiked,
  });

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
    id: json['id']?.toString() ?? '',
    userId: json['user_id']?.toString() ?? '',
    username: json['username'] ?? json['user_name'] ?? '',
    userAvatar: json['user_avatar'] ?? json['avatar'] ?? '',
    videoId: json['video_id']?.toString() ?? '',
    content: json['content'] ?? '',
    likeCount: json['like_count'] ?? 0,
    replyCount: json['reply_count'] ?? 0,
    createdAt: json['created_at'] ?? json['time'] ?? '',
    isPinned: json['is_pinned'] ?? false,
    replies: json['replies'] is List
        ? (json['replies'] as List).map((e) => Comment.fromJson(e)).toList()
        : [],
  );
}
