import 'package:flutter/foundation.dart';
import '../models/gamification.dart';
import '../services/gamification_service.dart';

class GamificationProvider extends ChangeNotifier {
  final GamificationService _gamificationService;

  GamificationProvider(this._gamificationService);

  // 任务列表
  List<Task> _tasks = [];
  List<Task> get tasks => _tasks;

  // 成就列表
  List<Achievement> _achievements = [];
  List<Achievement> get achievements => _achievements;

  // 我的成就
  List<Achievement> _myAchievements = [];
  List<Achievement> get myAchievements => _myAchievements;

  // 徽章列表
  List<Badge> _badges = [];
  List<Badge> get badges => _badges;

  // 成就统计
  Map<String, dynamic> _achievementStats = {};
  Map<String, dynamic> get achievementStats => _achievementStats;

  // 签到状态
  Map<String, dynamic> _checkInStatus = {};
  Map<String, dynamic> get checkInStatus => _checkInStatus;

  // 加载状态
  bool _isLoadingTasks = false;
  bool get isLoadingTasks => _isLoadingTasks;

  bool _isLoadingAchievements = false;
  bool get isLoadingAchievements => _isLoadingAchievements;

  bool _isClaiming = false;
  bool get isClaiming => _isClaiming;

  bool _isCheckingIn = false;
  bool get isCheckingIn => _isCheckingIn;

  /// 加载任务列表
  Future<void> loadTasks({String? type}) async {
    _isLoadingTasks = true;
    notifyListeners();

    try {
      _tasks = await _gamificationService.getTasks(type: type);
    } catch (e) {
      debugPrint('加载任务列表失败: $e');
    } finally {
      _isLoadingTasks = false;
      notifyListeners();
    }
  }

  /// 加载成就列表
  Future<void> loadAchievements({String? category}) async {
    _isLoadingAchievements = true;
    notifyListeners();

    try {
      _achievements = await _gamificationService.getAchievements(category: category);
    } catch (e) {
      debugPrint('加载成就列表失败: $e');
    } finally {
      _isLoadingAchievements = false;
      notifyListeners();
    }
  }

  /// 加载我的成就
  Future<void> loadMyAchievements({String? status}) async {
    try {
      _myAchievements = await _gamificationService.getMyAchievements(status: status);
    } catch (e) {
      debugPrint('加载我的成就失败: $e');
    }
  }

  /// 加载成就统计
  Future<void> loadAchievementStats() async {
    try {
      _achievementStats = await _gamificationService.getAchievementStats();
      notifyListeners();
    } catch (e) {
      debugPrint('加载成就统计失败: $e');
    }
  }

  /// 加载徽章列表
  Future<void> loadBadges() async {
    try {
      _badges = await _gamificationService.getBadges();
      notifyListeners();
    } catch (e) {
      debugPrint('加载徽章列表失败: $e');
    }
  }

  /// 领取任务奖励
  Future<Map<String, dynamic>?> claimTaskReward(int taskId) async {
    if (_isClaiming) return null;
    _isClaiming = true;
    notifyListeners();

    try {
      final result = await _gamificationService.claimTaskReward(taskId);
      // 更新任务状态
      final index = _tasks.indexWhere((t) => t.id == taskId);
      if (index != -1) {
        final task = _tasks[index];
        _tasks[index] = Task(
          id: task.id,
          type: task.type,
          name: task.name,
          description: task.description,
          reward: task.reward,
          expReward: task.expReward,
          target: task.target,
          progress: task.progress,
          status: 'claimed',
          sortOrder: task.sortOrder,
          enabled: task.enabled,
          completedAt: task.completedAt,
          claimedAt: DateTime.now(),
        );
      }
      notifyListeners();
      return result;
    } catch (e) {
      debugPrint('领取任务奖励失败: $e');
      return null;
    } finally {
      _isClaiming = false;
      notifyListeners();
    }
  }

  /// 领取成就奖励
  Future<Map<String, dynamic>?> claimAchievementReward(int achievementId) async {
    if (_isClaiming) return null;
    _isClaiming = true;
    notifyListeners();

    try {
      final result = await _gamificationService.claimAchievementReward(achievementId);
      // 更新成就状态
      final index = _achievements.indexWhere((a) => a.id == achievementId);
      if (index != -1) {
        final achievement = _achievements[index];
        _achievements[index] = Achievement(
          id: achievement.id,
          name: achievement.name,
          description: achievement.description,
          icon: achievement.icon,
          category: achievement.category,
          requirement: achievement.requirement,
          reward: achievement.reward,
          expReward: achievement.expReward,
          level: achievement.level,
          sortOrder: achievement.sortOrder,
          enabled: achievement.enabled,
          progress: achievement.progress,
          target: achievement.target,
          userStatus: 'claimed',
          earnedAt: achievement.earnedAt,
          claimedAt: DateTime.now(),
        );
      }
      notifyListeners();
      return result;
    } catch (e) {
      debugPrint('领取成就奖励失败: $e');
      return null;
    } finally {
      _isClaiming = false;
      notifyListeners();
    }
  }

  /// 签到
  Future<Map<String, dynamic>?> checkIn() async {
    if (_isCheckingIn) return null;
    _isCheckingIn = true;
    notifyListeners();

    try {
      final result = await _gamificationService.checkIn();
      _checkInStatus = result;
      notifyListeners();
      return result;
    } catch (e) {
      debugPrint('签到失败: $e');
      return null;
    } finally {
      _isCheckingIn = false;
      notifyListeners();
    }
  }

  /// 获取签到状态
  Future<void> loadCheckInStatus() async {
    try {
      _checkInStatus = await _gamificationService.getCheckInStatus();
      notifyListeners();
    } catch (e) {
      debugPrint('获取签到状态失败: $e');
    }
  }

  /// 装备徽章
  Future<bool> equipBadge(int badgeId) async {
    try {
      await _gamificationService.equipBadge(badgeId);
      final index = _badges.indexWhere((b) => b.id == badgeId);
      if (index != -1) {
        final badge = _badges[index];
        _badges[index] = Badge(
          id: badge.id,
          name: badge.name,
          description: badge.description,
          icon: badge.icon,
          category: badge.category,
          level: badge.level,
          isEquipped: true,
          earnedAt: badge.earnedAt,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('装备徽章失败: $e');
      return false;
    }
  }

  /// 卸下徽章
  Future<bool> unequipBadge(int badgeId) async {
    try {
      await _gamificationService.unequipBadge(badgeId);
      final index = _badges.indexWhere((b) => b.id == badgeId);
      if (index != -1) {
        final badge = _badges[index];
        _badges[index] = Badge(
          id: badge.id,
          name: badge.name,
          description: badge.description,
          icon: badge.icon,
          category: badge.category,
          level: badge.level,
          isEquipped: false,
          earnedAt: badge.earnedAt,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('卸下徽章失败: $e');
      return false;
    }
  }
}
