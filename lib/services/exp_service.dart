import 'package:dio/dio.dart';
import '../models/exp.dart';

class ExpService {
  final Dio _dio;

  ExpService(this._dio);

  /// 获取用户等级信息
  Future<UserLevel> getUserLevel() async {
    final response = await _dio.get('/api/v1/activity/level');
    return UserLevel.fromJson(response.data as Map<String, dynamic>);
  }

  /// 获取其他用户等级信息
  Future<UserLevel> getUserLevelByUserId(int userId) async {
    final response = await _dio.get('/api/v1/activity/users/$userId/level');
    return UserLevel.fromJson(response.data as Map<String, dynamic>);
  }

  /// 获取等级配置列表
  Future<List<LevelConfig>> getLevelConfigs() async {
    final response = await _dio.get('/api/v1/activity/level/rules');
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => LevelConfig.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 获取经验记录
  Future<List<ExpRecord>> getExpRecords({int page = 1, int pageSize = 20}) async {
    final response = await _dio.get('/api/v1/activity/level/exp-records', queryParameters: {
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => ExpRecord.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 获取等级排行榜
  Future<List<UserLevel>> getLevelRanking({int page = 1, int pageSize = 20}) async {
    final response = await _dio.get('/api/v1/activity/level/ranking', queryParameters: {
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => UserLevel.fromJson(e as Map<String, dynamic>)).toList();
  }
}
