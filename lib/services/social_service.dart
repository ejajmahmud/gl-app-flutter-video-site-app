import 'package:dio/dio.dart';
import '../models/social.dart';

class SocialService {
  final Dio _dio;

  SocialService(this._dio);

  /// 关注用户
  Future<void> followUser(int userId) async {
    await _dio.post('/api/v1/social/follow', data: {'user_id': userId});
  }

  /// 取消关注
  Future<void> unfollowUser(int userId) async {
    await _dio.post('/api/v1/social/unfollow', data: {'user_id': userId});
  }

  /// 获取粉丝列表
  Future<List<FollowUser>> getFollowers({int page = 1, int pageSize = 20}) async {
    final response = await _dio.get('/api/v1/social/followers', queryParameters: {
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => FollowUser.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 获取关注列表
  Future<List<FollowUser>> getFollowing({int page = 1, int pageSize = 20}) async {
    final response = await _dio.get('/api/v1/social/following', queryParameters: {
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => FollowUser.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 获取关注/粉丝数量
  Future<Map<String, int>> getFollowCounts(int userId) async {
    final response = await _dio.get('/api/v1/social/follow-counts', queryParameters: {
      'user_id': userId,
    });
    final data = response.data as Map<String, dynamic>;
    return {
      'followers': data['followers'] as int? ?? 0,
      'following': data['following'] as int? ?? 0,
    };
  }

  /// 获取动态列表
  Future<List<Moment>> getMoments({int page = 1, int pageSize = 20}) async {
    final response = await _dio.get('/api/v1/social/moments', queryParameters: {
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => Moment.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 获取用户动态
  Future<List<Moment>> getUserMoments(int userId, {int page = 1, int pageSize = 20}) async {
    final response = await _dio.get('/api/v1/social/users/$userId/moments', queryParameters: {
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => Moment.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 发布动态
  Future<Moment> createMoment({
    required String content,
    List<String> images = const [],
    int videoId = 0,
  }) async {
    final response = await _dio.post('/api/v1/social/moments', data: {
      'content': content,
      'images': images,
      'video_id': videoId,
    });
    return Moment.fromJson(response.data as Map<String, dynamic>);
  }

  /// 删除动态
  Future<void> deleteMoment(int momentId) async {
    await _dio.delete('/api/v1/social/moments/$momentId');
  }

  /// 点赞动态
  Future<void> likeMoment(int momentId) async {
    await _dio.post('/api/v1/social/moments/$momentId/like');
  }

  /// 取消点赞
  Future<void> unlikeMoment(int momentId) async {
    await _dio.delete('/api/v1/social/moments/$momentId/like');
  }

  /// 获取动态评论
  Future<List<MomentComment>> getMomentComments(int momentId, {int page = 1, int pageSize = 20}) async {
    final response = await _dio.get('/api/v1/social/moments/$momentId/comments', queryParameters: {
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => MomentComment.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 发表评论
  Future<MomentComment> createMomentComment({
    required int momentId,
    required String content,
    int parentId = 0,
  }) async {
    final response = await _dio.post('/api/v1/social/moments/$momentId/comments', data: {
      'content': content,
      'parent_id': parentId,
    });
    return MomentComment.fromJson(response.data as Map<String, dynamic>);
  }

  /// 点赞评论
  Future<void> likeComment(int commentId) async {
    await _dio.post('/api/v1/social/comments/$commentId/like');
  }

  /// 取消点赞评论
  Future<void> unlikeComment(int commentId) async {
    await _dio.delete('/api/v1/social/comments/$commentId/like');
  }
}
