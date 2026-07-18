import 'package:dio/dio.dart';
import '../models/message.dart';

class MessageService {
  final Dio _dio;

  MessageService(this._dio);

  /// 获取会话列表
  Future<List<Conversation>> getConversations({int page = 1, int pageSize = 20}) async {
    final response = await _dio.get('/api/v1/messages/conversations', queryParameters: {
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => Conversation.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 获取或创建会话
  Future<Conversation> getOrCreateConversation(int targetId) async {
    final response = await _dio.post('/api/v1/messages/conversations', data: {
      'target_id': targetId,
    });
    return Conversation.fromJson(response.data as Map<String, dynamic>);
  }

  /// 删除会话
  Future<void> deleteConversation(int conversationId) async {
    await _dio.delete('/api/v1/messages/conversations/$conversationId');
  }

  /// 置顶会话
  Future<void> pinConversation(int conversationId) async {
    await _dio.put('/api/v1/messages/conversations/$conversationId/pin');
  }

  /// 取消置顶
  Future<void> unpinConversation(int conversationId) async {
    await _dio.put('/api/v1/messages/conversations/$conversationId/unpin');
  }

  /// 静音会话
  Future<void> muteConversation(int conversationId) async {
    await _dio.put('/api/v1/messages/conversations/$conversationId/mute');
  }

  /// 取消静音
  Future<void> unmuteConversation(int conversationId) async {
    await _dio.put('/api/v1/messages/conversations/$conversationId/unmute');
  }

  /// 获取聊天消息
  Future<List<ChatMessage>> getMessages(
    int conversationId, {
    int page = 1,
    int pageSize = 30,
  }) async {
    final response = await _dio.get('/api/v1/messages/conversations/$conversationId/messages', queryParameters: {
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 发送消息
  Future<ChatMessage> sendMessage({
    required int conversationId,
    required String content,
    String type = 'text',
    int replyToId = 0,
  }) async {
    final response = await _dio.post('/api/v1/messages/conversations/$conversationId/messages', data: {
      'content': content,
      'type': type,
      'reply_to_id': replyToId,
    });
    return ChatMessage.fromJson(response.data as Map<String, dynamic>);
  }

  /// 撤回消息
  Future<void> recallMessage(int conversationId, int messageId) async {
    await _dio.delete('/api/v1/messages/conversations/$conversationId/messages/$messageId');
  }

  /// 标记已读
  Future<void> markAsRead(int conversationId) async {
    await _dio.put('/api/v1/messages/conversations/$conversationId/read');
  }

  /// 获取未读总数
  Future<int> getUnreadCount() async {
    final response = await _dio.get('/api/v1/messages/unread-count');
    final data = response.data as Map<String, dynamic>;
    return data['count'] as int? ?? 0;
  }

  /// 搜索聊天记录
  Future<List<ChatMessage>> searchMessages(
    int conversationId, {
    required String keyword,
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _dio.get('/api/v1/messages/conversations/$conversationId/search', queryParameters: {
      'keyword': keyword,
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
  }
}
