class RankItem {
  final int rank;
  final String videoId;
  final String videoTitle;
  final String videoCover;
  final int playCount;
  final double score;
  final String change; // up, down, same
  final int changeValue;

  RankItem({
    required this.rank,
    required this.videoId,
    required this.videoTitle,
    required this.videoCover,
    this.playCount = 0,
    this.score = 0.0,
    this.change = 'same',
    this.changeValue = 0,
  });

  factory RankItem.fromJson(Map<String, dynamic> json) => RankItem(
    rank: json['rank'] ?? json['rank_position'] ?? 0,
    videoId: json['video_id']?.toString() ?? '',
    videoTitle: json['video_title'] ?? json['title'] ?? '',
    videoCover: json['video_cover'] ?? json['cover_url'] ?? '',
    playCount: json['view_count'] ?? json['play_count'] ?? 0,
    score: (json['score'] ?? 0).toDouble(),
    change: json['change'] ?? 'same',
    changeValue: json['change_value'] ?? 0,
  );
}
