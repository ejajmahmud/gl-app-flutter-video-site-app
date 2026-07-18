import 'package:flutter/foundation.dart';
import '../models/message.dart';
import '../services/message_service.dart';

class MessageProvider extends ChangeNotifier {
  final MessageService _messageService;

  MessageProvider(this._messageService);

  // 会话列表
  List<Conversation> _conversations = [];
  List<Conversation> get conversations => _conversations;

  // 当前聊天消息
  Map<int, List<ChatMessage>> _messages = {};
  List<ChatMessage> getMessages(int conversationId) =>
      _messages[conversationId] ?? [];

  // 未读总数
  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  // 加载状态
  bool _isLoadingConversations = false;
  bool get isLoadingConversations => _isLoadingConversations;

  bool _isLoadingMessages = false;
  bool get isLoadingMessages => _isLoadingMessages;

  bool _isSendingMessage = false;
  bool get isSendingMessage => _isSendingMessage;

  int _conversationsPage = 1;
  bool _hasMoreConversations = true;

  int _messagesPage = 1;
  final Map<int, bool> _hasMoreMessages = {};

  /// 加载会话列表
  Future<void> loadConversations({bool refresh = false}) async {
    if (_isLoadingConversations) return;
    if (refresh) {
      _conversationsPage = 1;
      _hasMoreConversations = true;
    }
    if (!_hasMoreConversations) return;

    _isLoadingConversations = true;
    notifyListeners();

    try {
      final result = await _messageService.getConversations(page: _conversationsPage);
      if (refresh) {
        _conversations = result;
      } else {
        _conversations.addAll(result);
      }
      _hasMoreConversations = result.length >= 20;
      _conversationsPage++;
      _unreadCount = _conversations.fold(0, (sum, c) => sum + c.unreadCount);
    } catch (e) {
      debugPrint('加载会话列表失败: $e');
    } finally {
      _isLoadingConversations = false;
      notifyListeners();
    }
  }

  /// 获取或创建会话
  Future<Conversation?> getOrCreateConversation(int targetId) async {
    try {
      final conversation = await _messageService.getOrCreateConversation(targetId);
      final index = _conversations.indexWhere((c) => c.id == conversation.id);
      if (index != -1) {
        _conversations[index] = conversation;
      } else {
        _conversations.insert(0, conversation);
      }
      notifyListeners();
      return conversation;
    } catch (e) {
      debugPrint('获取会话失败: $e');
      return null;
    }
  }

  /// 加载聊天消息
  Future<void> loadMessages(int conversationId, {bool refresh = false}) async {
    if (_isLoadingMessages) return;
    if (refresh) {
      _messagesPage = 1;
      _hasMoreMessages[conversationId] = true;
    }
    if (_hasMoreMessages[conversationId] == false) return;

    _isLoadingMessages = true;
    notifyListeners();

    try {
      final result = await _messageService.getMessages(
        conversationId,
        page: _messagesPage,
      );
      if (refresh) {
        _messages[conversationId] = result;
      } else {
        _messages[conversationId] = [...?_messages[conversationId], ...result];
      }
      _hasMoreMessages[conversationId] = result.length >= 30;
      _messagesPage++;
    } catch (e) {
      debugPrint('加载消息失败: $e');
    } finally {
      _isLoadingMessages = false;
      notifyListeners();
    }
  }

  /// 发送消息
  Future<ChatMessage?> sendMessage({
    required int conversationId,
    required String content,
    String type = 'text',
    int replyToId = 0,
  }) async {
    if (_isSendingMessage) return null;
    _isSendingMessage = true;
    notifyListeners();

    try {
      final message = await _messageService.sendMessage(
        conversationId: conversationId,
        content: content,
        type: type,
        replyToId: replyToId,
      );
      final list = List<ChatMessage>.from(_messages[conversationId] ?? []);
      list.add(message);
      _messages[conversationId] = list;

      // 更新会话列表中的最后消息
      final convIndex = _conversations.indexWhere((c) => c.id == conversationId);
      if (convIndex != -1) {
        final conv = _conversations[convIndex];
        _conversations[convIndex] = Conversation(
          id: conv.id,
          userId: conv.userId,
          targetId: conv.targetId,
          targetUsername: conv.targetUsername,
          targetNickname: conv.targetNickname,
          targetAvatar: conv.targetAvatar,
          lastMessage: message.content,
          lastMessageType: message.type,
          lastMessageAt: message.createdAt,
          unreadCount: conv.unreadCount,
          isMuted: conv.isMuted,
          isPinned: conv.isPinned,
        );
        // 将该会话移到顶部
        final convItem = _conversations.removeAt(convIndex);
        _conversations.insert(0, convItem);
      }
      notifyListeners();
      return message;
    } catch (e) {
      debugPrint('发送消息失败: $e');
      return null;
    } finally {
      _isSendingMessage = false;
      notifyListeners();
    }
  }

  /// 删除会话
  Future<bool> deleteConversation(int conversationId) async {
    try {
      await _messageService.deleteConversation(conversationId);
      _conversations.removeWhere((c) => c.id == conversationId);
      _messages.remove(conversationId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('删除会话失败: $e');
      return false;
    }
  }

  /// 标记已读
  Future<void> markAsRead(int conversationId) async {
    try {
      await _messageService.markAsRead(conversationId);
      final index = _conversations.indexWhere((c) => c.id == conversationId);
      if (index != -1) {
        final conv = _conversations[index];
        _unreadCount -= conv.unreadCount;
        _conversations[index] = Conversation(
          id: conv.id,
          userId: conv.userId,
          targetId: conv.targetId,
          targetUsername: conv.targetUsername,
          targetNickname: conv.targetNickname,
          targetAvatar: conv.targetAvatar,
          lastMessage: conv.lastMessage,
          lastMessageType: conv.lastMessageType,
          lastMessageAt: conv.lastMessageAt,
          unreadCount: 0,
          isMuted: conv.isMuted,
          isPinned: conv.isPinned,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('标记已读失败: $e');
    }
  }

  /// 置顶会话
  Future<void> pinConversation(int conversationId) async {
    try {
      await _messageService.pinConversation(conversationId);
      final index = _conversations.indexWhere((c) => c.id == conversationId);
      if (index != -1) {
        final conv = _conversations[index];
        _conversations[index] = Conversation(
          id: conv.id,
          userId: conv.userId,
          targetId: conv.targetId,
          targetUsername: conv.targetUsername,
          targetNickname: conv.targetNickname,
          targetAvatar: conv.targetAvatar,
          lastMessage: conv.lastMessage,
          lastMessageType: conv.lastMessageType,
          lastMessageAt: conv.lastMessageAt,
          unreadCount: conv.unreadCount,
          isMuted: conv.isMuted,
          isPinned: true,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('置顶会话失败: $e');
    }
  }

  /// 取消置顶
  Future<void> unpinConversation(int conversationId) async {
    try {
      await _messageService.unpinConversation(conversationId);
      final index = _conversations.indexWhere((c) => c.id == conversationId);
      if (index != -1) {
        final conv = _conversations[index];
        _conversations[index] = Conversation(
          id: conv.id,
          userId: conv.userId,
          targetId: conv.targetId,
          targetUsername: conv.targetUsername,
          targetNickname: conv.targetNickname,
          targetAvatar: conv.targetAvatar,
          lastMessage: conv.lastMessage,
          lastMessageType: conv.lastMessageType,
          lastMessageAt: conv.lastMessageAt,
          unreadCount: conv.unreadCount,
          isMuted: conv.isMuted,
          isPinned: false,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('取消置顶失败: $e');
    }
  }

  /// 获取未读总数
  Future<void> refreshUnreadCount() async {
    try {
      _unreadCount = await _messageService.getUnreadCount();
      notifyListeners();
    } catch (e) {
      debugPrint('获取未读数失败: $e');
    }
  }
}
