class Conversation {
  final int id;
  final int userId;
  final int targetId;
  final String targetUsername;
  final String targetNickname;
  final String targetAvatar;
  final String lastMessage;
  final String lastMessageType; // text, image, video, system
  final DateTime lastMessageAt;
  final int unreadCount;
  final bool isMuted;
  final bool isPinned;

  const Conversation({
    required this.id,
    required this.userId,
    required this.targetId,
    required this.targetUsername,
    this.targetNickname = '',
    this.targetAvatar = '',
    this.lastMessage = '',
    this.lastMessageType = 'text',
    required this.lastMessageAt,
    this.unreadCount = 0,
    this.isMuted = false,
    this.isPinned = false,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      targetId: json['target_id'] as int,
      targetUsername: json['target_username'] as String,
      targetNickname: json['target_nickname'] as String? ?? '',
      targetAvatar: json['target_avatar'] as String? ?? '',
      lastMessage: json['last_message'] as String? ?? '',
      lastMessageType: json['last_message_type'] as String? ?? 'text',
      lastMessageAt: DateTime.parse(json['last_message_at'] as String),
      unreadCount: json['unread_count'] as int? ?? 0,
      isMuted: json['is_muted'] as bool? ?? false,
      isPinned: json['is_pinned'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'target_id': targetId,
      'target_username': targetUsername,
      'target_nickname': targetNickname,
      'target_avatar': targetAvatar,
      'last_message': lastMessage,
      'last_message_type': lastMessageType,
      'last_message_at': lastMessageAt.toIso8601String(),
      'unread_count': unreadCount,
      'is_muted': isMuted,
      'is_pinned': isPinned,
    };
  }
}

class ChatMessage {
  final int id;
  final int conversationId;
  final int senderId;
  final String senderUsername;
  final String senderNickname;
  final String senderAvatar;
  final String content;
  final String type; // text, image, video, system
  final int replyToId;
  final bool isRead;
  final bool isDeleted;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.senderUsername,
    this.senderNickname = '',
    this.senderAvatar = '',
    required this.content,
    this.type = 'text',
    this.replyToId = 0,
    this.isRead = false,
    this.isDeleted = false,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as int,
      conversationId: json['conversation_id'] as int,
      senderId: json['sender_id'] as int,
      senderUsername: json['sender_username'] as String,
      senderNickname: json['sender_nickname'] as String? ?? '',
      senderAvatar: json['sender_avatar'] as String? ?? '',
      content: json['content'] as String,
      type: json['type'] as String? ?? 'text',
      replyToId: json['reply_to_id'] as int? ?? 0,
      isRead: json['is_read'] as bool? ?? false,
      isDeleted: json['is_deleted'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversation_id': conversationId,
      'sender_id': senderId,
      'sender_username': senderUsername,
      'sender_nickname': senderNickname,
      'sender_avatar': senderAvatar,
      'content': content,
      'type': type,
      'reply_to_id': replyToId,
      'is_read': isRead,
      'is_deleted': isDeleted,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
