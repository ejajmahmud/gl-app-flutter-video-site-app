class Danmaku {
  final String id;
  final String videoId;
  final String userId;
  final String content;
  final double time;
  final String color;
  final double fontSize;
  final String type; // scroll, top, bottom
  final bool isSynced;

  Danmaku({
    required this.id,
    required this.videoId,
    required this.userId,
    required this.content,
    required this.time,
    this.color = '#FFFFFF',
    this.fontSize = 16.0,
    this.type = 'scroll',
    this.isSynced = false,
  });

  factory Danmaku.fromJson(Map<String, dynamic> json) => Danmaku(
    id: json['id']?.toString() ?? '',
    videoId: json['video_id']?.toString() ?? '',
    userId: json['user_id']?.toString() ?? '',
    content: json['content'] ?? '',
    time: (json['time_position'] ?? json['time'] ?? 0).toDouble(),
    color: json['color'] ?? '#FFFFFF',
    fontSize: (json['font_size'] ?? 16).toDouble(),
    type: _danmakuTypeToString(json['danmaku_type'] ?? json['type'] ?? 1),
    isSynced: json['is_synced'] ?? true,
  );

  static String _danmakuTypeToString(dynamic type) {
    if (type is int) {
      return {1: 'scroll', 2: 'top', 3: 'bottom'}[type] ?? 'scroll';
    }
    return type.toString();
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'user_id': userId,
    'video_id': videoId,
    'content': content,
    'time_position': time,
    'color': color,
    'font_size': fontSize,
    'danmaku_type': {'scroll': 1, 'top': 2, 'bottom': 3}[type] ?? 1,
  };
}
