class Video {
  final String id;
  final String title;
  final String? originalTitle;
  final String cover;
  final String? backdrop;
  final String? trailerUrl;
  final String description;
  final String categoryId;
  final String category;
  final int? year;
  final String? region;
  final String? director;
  final List<String> actors;
  final double rating;
  final int playCount;
  final int likeCount;
  final int commentCount;
  final int favoriteCount;
  final int danmakuCount;
  final String contentType; // movie, series, anime, variety, documentary, short
  final int? episodeCount;
  final int? currentEpisode;
  final String? updateDay;
  final int endStatus; // 0=连载, 1=完结
  final List<String> tags;
  final List<VideoSource> sources;
  final List<VideoEpisode> episodes;
  final String? publishTime;
  final int? introDuration;
  final int? outroDuration;

  Video({
    required this.id,
    required this.title,
    this.originalTitle,
    required this.cover,
    this.backdrop,
    this.trailerUrl,
    this.description = '',
    this.categoryId = '',
    this.category = '',
    this.year,
    this.region,
    this.director,
    this.actors = const [],
    this.rating = 0.0,
    this.playCount = 0,
    this.likeCount = 0,
    this.commentCount = 0,
    this.favoriteCount = 0,
    this.danmakuCount = 0,
    this.contentType = 'movie',
    this.episodeCount,
    this.currentEpisode,
    this.updateDay,
    this.endStatus = 0,
    this.tags = const [],
    this.sources = const [],
    this.episodes = const [],
    this.publishTime,
    this.introDuration,
    this.outroDuration,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    return Video(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      originalTitle: json['original_title'],
      cover: json['cover_url'] ?? json['cover'] ?? '',
      backdrop: json['backdrop_url'] ?? json['backdrop'],
      trailerUrl: json['trailer_url'],
      description: json['description'] ?? '',
      categoryId: json['category_id']?.toString() ?? '',
      category: json['category_name'] ?? json['category'] ?? '',
      year: json['year'] is int ? json['year'] : int.tryParse(json['year']?.toString() ?? ''),
      region: json['region'],
      director: json['director'],
      actors: json['actors'] is List
          ? (json['actors'] as List).map((e) => e.toString()).toList()
          : [],
      rating: (json['rating'] is num ? json['rating'].toDouble() : 0.0),
      playCount: (json['view_count'] ?? json['play_count'] ?? 0) is int
          ? (json['view_count'] ?? json['play_count'] ?? 0) as int
          : int.tryParse((json['view_count'] ?? json['play_count'] ?? 0).toString()) ?? 0,
      likeCount: (json['like_count'] ?? 0) is int
          ? (json['like_count'] ?? 0) as int
          : int.tryParse((json['like_count'] ?? 0).toString()) ?? 0,
      commentCount: (json['comment_count'] ?? 0) is int
          ? (json['comment_count'] ?? 0) as int
          : int.tryParse((json['comment_count'] ?? 0).toString()) ?? 0,
      favoriteCount: (json['favorite_count'] ?? 0) is int
          ? (json['favorite_count'] ?? 0) as int
          : int.tryParse((json['favorite_count'] ?? 0).toString()) ?? 0,
      danmakuCount: (json['danmaku_count'] ?? 0) is int
          ? (json['danmaku_count'] ?? 0) as int
          : int.tryParse((json['danmaku_count'] ?? 0).toString()) ?? 0,
      contentType: json['content_type'] ?? 'movie',
      episodeCount: json['episode_count'],
      currentEpisode: json['current_episode'],
      updateDay: json['update_day'],
      endStatus: json['end_status'] ?? 0,
      tags: json['tags'] is List
          ? (json['tags'] as List).map((e) => e.toString()).toList()
          : [],
      sources: json['sources'] is List
          ? (json['sources'] as List).map((e) => VideoSource.fromJson(e)).toList()
          : [],
      episodes: json['episodes'] is List
          ? (json['episodes'] as List).map((e) => VideoEpisode.fromJson(e)).toList()
          : [],
      publishTime: json['publish_time'] ?? json['created_at'],
      introDuration: json['intro_duration'],
      outroDuration: json['outro_duration'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'original_title': originalTitle,
    'cover': cover,
    'backdrop': backdrop,
    'trailer_url': trailerUrl,
    'description': description,
    'category_id': categoryId,
    'category_name': category,
    'year': year,
    'region': region,
    'director': director,
    'actors': actors,
    'rating': rating,
    'view_count': playCount,
    'like_count': likeCount,
    'comment_count': commentCount,
    'favorite_count': favoriteCount,
    'danmaku_count': danmakuCount,
    'content_type': contentType,
    'episode_count': episodeCount,
    'current_episode': currentEpisode,
    'update_day': updateDay,
    'end_status': endStatus,
    'tags': tags,
    'sources': sources.map((s) => {'id': s.id, 'source_name': s.name, 'play_url': s.url, 'quality': s.quality, 'format': s.format}).toList(),
    'episodes': episodes.map((e) => {'id': e.id, 'title': e.title, 'episode_number': e.number, 'url': e.url, 'duration': e.duration, 'resolution': e.resolution}).toList(),
    'publish_time': publishTime,
    'intro_duration': introDuration,
    'outro_duration': outroDuration,
  };
}

class VideoSource {
  final String id;
  final String name;
  final String url;
  final String quality;
  final String format;
  final int? latency;
  final double? speed;
  final bool isHealthy;

  VideoSource({
    required this.id,
    required this.name,
    required this.url,
    this.quality = 'medium',
    this.format = 'hls',
    this.latency,
    this.speed,
    this.isHealthy = true,
  });

  factory VideoSource.fromJson(Map<String, dynamic> json) => VideoSource(
    id: json['id']?.toString() ?? '',
    name: json['source_name'] ?? json['name'] ?? '',
    url: json['play_url'] ?? json['url'] ?? '',
    quality: json['quality'] ?? 'medium',
    format: json['format'] ?? 'hls',
    latency: json['latency'],
    speed: json['speed'] is num ? json['speed'].toDouble() : null,
    isHealthy: json['is_healthy'] ?? json['is_available'] ?? true,
  );
}

class VideoEpisode {
  final String id;
  final String title;
  final int number;
  final String url;
  final int? duration;
  final String? resolution;

  VideoEpisode({
    required this.id,
    required this.title,
    required this.number,
    required this.url,
    this.duration,
    this.resolution,
  });

  factory VideoEpisode.fromJson(Map<String, dynamic> json) => VideoEpisode(
    id: json['id']?.toString() ?? '',
    title: json['title'] ?? '第${json['episode_number'] ?? ''}集',
    number: json['episode_number'] ?? 0,
    url: json['m3u8_url'] ?? json['url'] ?? '',
    duration: json['duration'],
    resolution: json['resolution'],
  );
}
