import '../models/video.dart';
import '../models/comment.dart';
import '../models/danmaku.dart';
import '../models/category.dart';
import '../models/rank.dart';
import '../models/actor.dart';
import 'api_service.dart';

class VideoService {
  final ApiService _api;

  VideoService(this._api);

  // 视频列表
  Future<ApiResponse<List<Video>>> getVideos({
    int page = 1,
    int pageSize = 20,
    String? category,
    String? sort,
  }) {
    return _api.get<List<Video>>(
      '/videos',
      queryParameters: {
        'page': page,
        'page_size': pageSize,
        if (category != null) 'category': category,
        if (sort != null) 'sort': sort,
      },
      fromJson: (data) => (data as List).map((e) => Video.fromJson(e)).toList(),
    );
  }

  // 热门视频
  Future<ApiResponse<List<Video>>> getPopular({int page = 1, int pageSize = 20}) {
    return _api.get<List<Video>>(
      '/videos/popular',
      queryParameters: {'page': page, 'page_size': pageSize},
      fromJson: (data) => (data as List).map((e) => Video.fromJson(e)).toList(),
    );
  }

  // 最新视频
  Future<ApiResponse<List<Video>>> getLatest({int page = 1, int pageSize = 20}) {
    return _api.get<List<Video>>(
      '/videos/latest',
      queryParameters: {'page': page, 'page_size': pageSize},
      fromJson: (data) => (data as List).map((e) => Video.fromJson(e)).toList(),
    );
  }

  // 视频详情
  Future<ApiResponse<Video>> getVideoDetail(String id) {
    return _api.get<Video>(
      '/videos/$id',
      fromJson: (data) => Video.fromJson(data),
    );
  }

  // 播放源
  Future<ApiResponse<Map<String, dynamic>>> getPlaySource(String id, {String? episodeId}) {
    return _api.get<Map<String, dynamic>>(
      '/videos/$id/play',
      queryParameters: {'episode_id': episodeId},
      fromJson: (data) => Map<String, dynamic>.from(data),
    );
  }

  // 剧集列表
  Future<ApiResponse<List<VideoEpisode>>> getEpisodes(String id) {
    return _api.get<List<VideoEpisode>>(
      '/videos/$id/episodes',
      fromJson: (data) => (data as List).map((e) => VideoEpisode.fromJson(e)).toList(),
    );
  }

  // 相关视频
  Future<ApiResponse<List<Video>>> getRelated(String id, {int limit = 10}) {
    return _api.get<List<Video>>(
      '/videos/$id/related',
      queryParameters: {'limit': limit},
      fromJson: (data) => (data as List).map((e) => Video.fromJson(e)).toList(),
    );
  }

  // 搜索
  Future<ApiResponse<List<Video>>> search(String keyword, {int page = 1, int pageSize = 20}) {
    return _api.get<List<Video>>(
      '/search',
      queryParameters: {'keyword': keyword, 'page': page, 'page_size': pageSize},
      fromJson: (data) => (data as List).map((e) => Video.fromJson(e)).toList(),
    );
  }

  // 热门搜索
  Future<ApiResponse<List<String>>> getHotSearch() {
    return _api.get<List<String>>(
      '/videos/search/hot',
      fromJson: (data) => (data as List).cast<String>(),
    );
  }

  // 搜索建议
  Future<ApiResponse<List<String>>> getSearchSuggestions(String keyword) {
    return _api.get<List<String>>(
      '/videos/search/suggest',
      queryParameters: {'keyword': keyword},
      fromJson: (data) => (data as List).cast<String>(),
    );
  }

  // 分类列表
  Future<ApiResponse<List<Category>>> getCategories() {
    return _api.get<List<Category>>(
      '/videos/categories',
      fromJson: (data) => (data as List).map((e) => Category.fromJson(e)).toList(),
    );
  }

  // 弹幕
  Future<ApiResponse<List<Danmaku>>> getDanmaku(String videoId, {String? episodeId}) {
    return _api.get<List<Danmaku>>(
      '/danmaku',
      queryParameters: {'videoId': videoId, 'episodeId': episodeId},
      fromJson: (data) => (data as List).map((e) => Danmaku.fromJson(e)).toList(),
    );
  }

  // 发送弹幕
  Future<ApiResponse<void>> sendDanmaku(Danmaku danmaku) {
    return _api.post<void>('/danmaku', data: danmaku.toJson());
  }

  // 评论
  Future<ApiResponse<List<Comment>>> getComments(String videoId, {int page = 1, int pageSize = 20}) {
    return _api.get<List<Comment>>(
      '/comments',
      queryParameters: {'videoId': videoId, 'page': page, 'page_size': pageSize},
      fromJson: (data) => (data as List).map((e) => Comment.fromJson(e)).toList(),
    );
  }

  // 发表评论
  Future<ApiResponse<void>> postComment(String videoId, String content, {String? parentId}) {
    return _api.post<void>('/comments', data: {
      'video_id': videoId,
      'content': content,
      if (parentId != null) 'parent_id': parentId,
    });
  }

  // 排行榜
  Future<ApiResponse<List<RankItem>>> getRank({String type = 'daily'}) {
    return _api.get<List<RankItem>>(
      '/rank',
      queryParameters: {'type': type},
      fromJson: (data) => (data as List).map((e) => RankItem.fromJson(e)).toList(),
    );
  }

  // 演员详情
  Future<ApiResponse<Actor>> getActor(String id) {
    return _api.get<Actor>('/actors/$id', fromJson: (data) => Actor.fromJson(data));
  }

  // 演员视频
  Future<ApiResponse<List<Video>>> getActorVideos(String id, {int page = 1, int limit = 20}) {
    return _api.get<List<Video>>(
      '/actors/$id/videos',
      queryParameters: {'page': page, 'limit': limit},
      fromJson: (data) => (data as List).map((e) => Video.fromJson(e)).toList(),
    );
  }

  // 热门标签
  Future<ApiResponse<List<String>>> getHotTags({int limit = 20}) {
    return _api.get<List<String>>(
      '/videos/hot-tags',
      queryParameters: {'limit': limit},
      fromJson: (data) => (data as List).cast<String>(),
    );
  }

  // 记录观看
  Future<ApiResponse<void>> recordWatch(String videoId, {String? episodeId, int? duration, int? progress}) {
    return _api.post<void>('/videos/watch', data: {
      'video_id': videoId,
      if (episodeId != null) 'episode_id': episodeId,
      if (duration != null) 'duration': duration,
      if (progress != null) 'progress': progress,
    });
  }

  // 观看历史
  Future<ApiResponse<List<Video>>> getHistory({int page = 1, int pageSize = 20}) {
    return _api.get<List<Video>>(
      '/videos/history',
      queryParameters: {'page': page, 'page_size': pageSize},
      fromJson: (data) => (data as List).map((e) => Video.fromJson(e)).toList(),
    );
  }
}
