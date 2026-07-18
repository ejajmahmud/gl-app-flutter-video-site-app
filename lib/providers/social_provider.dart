import 'package:flutter/foundation.dart';
import '../models/social.dart';
import '../services/social_service.dart';

class SocialProvider extends ChangeNotifier {
  final SocialService _socialService;

  SocialProvider(this._socialService);

  // 粉丝列表
  List<FollowUser> _followers = [];
  List<FollowUser> get followers => _followers;

  // 关注列表
  List<FollowUser> _following = [];
  List<FollowUser> get following => _following;

  // 关注数量
  int _followerCount = 0;
  int get followerCount => _followerCount;

  int _followingCount = 0;
  int get followingCount => _followingCount;

  // 动态列表
  List<Moment> _moments = [];
  List<Moment> get moments => _moments;

  // 动态评论
  Map<int, List<MomentComment>> _momentComments = {};
  List<MomentComment> getMomentComments(int momentId) =>
      _momentComments[momentId] ?? [];

  // 加载状态
  bool _isLoadingFollowers = false;
  bool get isLoadingFollowers => _isLoadingFollowers;

  bool _isLoadingFollowing = false;
  bool get isLoadingFollowing => _isLoadingFollowing;

  bool _isLoadingMoments = false;
  bool get isLoadingMoments => _isLoadingMoments;

  bool _isLoadingComments = false;
  bool get isLoadingComments => _isLoadingComments;

  // 关注状态缓存
  final Set<int> _followedUserIds = {};
  bool isUserFollowed(int userId) => _followedUserIds.contains(userId);

  int _followersPage = 1;
  bool _hasMoreFollowers = true;

  int _followingPage = 1;
  bool _hasMoreFollowing = true;

  int _momentsPage = 1;
  bool _hasMoreMoments = true;

  /// 加载粉丝列表
  Future<void> loadFollowers({bool refresh = false}) async {
    if (_isLoadingFollowers) return;
    if (refresh) {
      _followersPage = 1;
      _hasMoreFollowers = true;
    }
    if (!_hasMoreFollowers) return;

    _isLoadingFollowers = true;
    notifyListeners();

    try {
      final result = await _socialService.getFollowers(page: _followersPage);
      if (refresh) {
        _followers = result;
      } else {
        _followers.addAll(result);
      }
      _hasMoreFollowers = result.length >= 20;
      _followersPage++;
    } catch (e) {
      debugPrint('加载粉丝列表失败: $e');
    } finally {
      _isLoadingFollowers = false;
      notifyListeners();
    }
  }

  /// 加载关注列表
  Future<void> loadFollowing({bool refresh = false}) async {
    if (_isLoadingFollowing) return;
    if (refresh) {
      _followingPage = 1;
      _hasMoreFollowing = true;
    }
    if (!_hasMoreFollowing) return;

    _isLoadingFollowing = true;
    notifyListeners();

    try {
      final result = await _socialService.getFollowing(page: _followingPage);
      if (refresh) {
        _following = result;
      } else {
        _following.addAll(result);
      }
      _hasMoreFollowing = result.length >= 20;
      _followingPage++;
    } catch (e) {
      debugPrint('加载关注列表失败: $e');
    } finally {
      _isLoadingFollowing = false;
      notifyListeners();
    }
  }

  /// 加载关注数量
  Future<void> loadFollowCounts(int userId) async {
    try {
      final counts = await _socialService.getFollowCounts(userId);
      _followerCount = counts['followers']!;
      _followingCount = counts['following']!;
      notifyListeners();
    } catch (e) {
      debugPrint('加载关注数量失败: $e');
    }
  }

  /// 加载动态列表
  Future<void> loadMoments({bool refresh = false}) async {
    if (_isLoadingMoments) return;
    if (refresh) {
      _momentsPage = 1;
      _hasMoreMoments = true;
    }
    if (!_hasMoreMoments) return;

    _isLoadingMoments = true;
    notifyListeners();

    try {
      final result = await _socialService.getMoments(page: _momentsPage);
      if (refresh) {
        _moments = result;
      } else {
        _moments.addAll(result);
      }
      _hasMoreMoments = result.length >= 20;
      _momentsPage++;
    } catch (e) {
      debugPrint('加载动态列表失败: $e');
    } finally {
      _isLoadingMoments = false;
      notifyListeners();
    }
  }

  /// 关注用户
  Future<bool> followUser(int userId) async {
    try {
      await _socialService.followUser(userId);
      _followedUserIds.add(userId);
      _followerCount++;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('关注失败: $e');
      return false;
    }
  }

  /// 取消关注
  Future<bool> unfollowUser(int userId) async {
    try {
      await _socialService.unfollowUser(userId);
      _followedUserIds.remove(userId);
      _followerCount--;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('取消关注失败: $e');
      return false;
    }
  }

  /// 发布动态
  Future<Moment?> createMoment({
    required String content,
    List<String> images = const [],
    int videoId = 0,
  }) async {
    try {
      final moment = await _socialService.createMoment(
        content: content,
        images: images,
        videoId: videoId,
      );
      _moments.insert(0, moment);
      notifyListeners();
      return moment;
    } catch (e) {
      debugPrint('发布动态失败: $e');
      return null;
    }
  }

  /// 删除动态
  Future<bool> deleteMoment(int momentId) async {
    try {
      await _socialService.deleteMoment(momentId);
      _moments.removeWhere((m) => m.id == momentId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('删除动态失败: $e');
      return false;
    }
  }

  /// 点赞动态
  Future<void> likeMoment(int momentId) async {
    try {
      await _socialService.likeMoment(momentId);
      final index = _moments.indexWhere((m) => m.id == momentId);
      if (index != -1) {
        final moment = _moments[index];
        _moments[index] = Moment(
          id: moment.id,
          userId: moment.userId,
          username: moment.username,
          nickname: moment.nickname,
          avatar: moment.avatar,
          content: moment.content,
          images: moment.images,
          videoId: moment.videoId,
          likeCount: moment.likeCount + 1,
          commentCount: moment.commentCount,
          shareCount: moment.shareCount,
          isLiked: true,
          createdAt: moment.createdAt,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('点赞失败: $e');
    }
  }

  /// 取消点赞
  Future<void> unlikeMoment(int momentId) async {
    try {
      await _socialService.unlikeMoment(momentId);
      final index = _moments.indexWhere((m) => m.id == momentId);
      if (index != -1) {
        final moment = _moments[index];
        _moments[index] = Moment(
          id: moment.id,
          userId: moment.userId,
          username: moment.username,
          nickname: moment.nickname,
          avatar: moment.avatar,
          content: moment.content,
          images: moment.images,
          videoId: moment.videoId,
          likeCount: moment.likeCount > 0 ? moment.likeCount - 1 : 0,
          commentCount: moment.commentCount,
          shareCount: moment.shareCount,
          isLiked: false,
          createdAt: moment.createdAt,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('取消点赞失败: $e');
    }
  }

  /// 加载动态评论
  Future<void> loadMomentComments(int momentId, {bool refresh = false}) async {
    if (_isLoadingComments) return;
    _isLoadingComments = true;
    notifyListeners();

    try {
      final comments = await _socialService.getMomentComments(momentId);
      _momentComments[momentId] = comments;
      notifyListeners();
    } catch (e) {
      debugPrint('加载评论失败: $e');
    } finally {
      _isLoadingComments = false;
      notifyListeners();
    }
  }

  /// 发表评论
  Future<MomentComment?> createMomentComment({
    required int momentId,
    required String content,
    int parentId = 0,
  }) async {
    try {
      final comment = await _socialService.createMomentComment(
        momentId: momentId,
        content: content,
        parentId: parentId,
      );
      final comments = List<MomentComment>.from(_momentComments[momentId] ?? []);
      comments.insert(0, comment);
      _momentComments[momentId] = comments;

      final momentIndex = _moments.indexWhere((m) => m.id == momentId);
      if (momentIndex != -1) {
        final moment = _moments[momentIndex];
        _moments[momentIndex] = Moment(
          id: moment.id,
          userId: moment.userId,
          username: moment.username,
          nickname: moment.nickname,
          avatar: moment.avatar,
          content: moment.content,
          images: moment.images,
          videoId: moment.videoId,
          likeCount: moment.likeCount,
          commentCount: moment.commentCount + 1,
          shareCount: moment.shareCount,
          isLiked: moment.isLiked,
          createdAt: moment.createdAt,
        );
      }
      notifyListeners();
      return comment;
    } catch (e) {
      debugPrint('发表评论失败: $e');
      return null;
    }
  }
}
