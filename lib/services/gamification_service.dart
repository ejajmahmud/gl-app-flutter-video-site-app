import 'package:dio/dio.dart';
import '../models/gamification.dart';

class GamificationService {
  final Dio _dio;

  GamificationService(this._dio);

  /// 获取任务列表（含进度）
  Future<List<Task>> getTasks({String? type}) async {
    final response = await _dio.get('/api/v1/activity/tasks', queryParameters: {
      if (type != null) 'type': type,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => Task.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 完成任务
  Future<Task> completeTask(int taskId) async {
    final response = await _dio.post('/api/v1/activity/tasks/$taskId/complete');
    return Task.fromJson(response.data as Map<String, dynamic>);
  }

  /// 领取任务奖励
  Future<Map<String, dynamic>> claimTaskReward(int taskId) async {
    final response = await _dio.post('/api/v1/activity/tasks/$taskId/claim');
    return response.data as Map<String, dynamic>;
  }

  /// 获取成就列表
  Future<List<Achievement>> getAchievements({String? category}) async {
    final response = await _dio.get('/api/v1/achievements', queryParameters: {
      if (category != null) 'category': category,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => Achievement.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 获取我的成就
  Future<List<Achievement>> getMyAchievements({String? status}) async {
    final response = await _dio.get('/api/v1/achievements/mine', queryParameters: {
      if (status != null) 'status': status,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => Achievement.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 获取已解锁成就
  Future<List<Achievement>> getUnlockedAchievements() async {
    final response = await _dio.get('/api/v1/achievements/unlocked');
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => Achievement.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 获取成就统计
  Future<Map<String, dynamic>> getAchievementStats() async {
    final response = await _dio.get('/api/v1/achievements/stats');
    return response.data as Map<String, dynamic>;
  }

  /// 领取成就奖励
  Future<Map<String, dynamic>> claimAchievementReward(int achievementId) async {
    final response = await _dio.post('/api/v1/achievements/$achievementId/claim');
    return response.data as Map<String, dynamic>;
  }

  /// 获取每日挑战
  Future<List<Achievement>> getDailyChallenge() async {
    final response = await _dio.get('/api/v1/challenges/daily');
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => Achievement.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 获取每周挑战
  Future<List<Achievement>> getWeeklyChallenge() async {
    final response = await _dio.get('/api/v1/challenges/weekly');
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => Achievement.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 获取徽章列表
  Future<List<Badge>> getBadges() async {
    final response = await _dio.get('/api/v1/achievements/badges');
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => Badge.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 装备徽章
  Future<void> equipBadge(int badgeId) async {
    await _dio.put('/api/v1/achievements/badges/$badgeId/equip');
  }

  /// 卸下徽章
  Future<void> unequipBadge(int badgeId) async {
    await _dio.put('/api/v1/achievements/badges/$badgeId/unequip');
  }

  /// 签到
  Future<Map<String, dynamic>> checkIn() async {
    final response = await _dio.post('/api/v1/activity/checkin');
    return response.data as Map<String, dynamic>;
  }

  /// 获取签到状态
  Future<Map<String, dynamic>> getCheckInStatus() async {
    final response = await _dio.get('/api/v1/activity/checkin');
    return response.data as Map<String, dynamic>;
  }
}
