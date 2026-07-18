import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/video.dart';
import '../services/api_service.dart';
import '../services/video_service.dart';
import '../utils/format_utils.dart';
import '../routes/app_routes.dart';

class PlayPage extends StatefulWidget {
  final String videoId;
  const PlayPage({super.key, required this.videoId});

  @override
  State<PlayPage> createState() => _PlayPageState();
}

class _PlayPageState extends State<PlayPage> {
  late final VideoService _videoService;
  Video? _video;
  List<Video> _related = [];
  bool _isLoading = true;
  int _currentEpisode = 0;

  @override
  void initState() {
    super.initState();
    _videoService = VideoService(context.read<ApiService>());
    _loadData();
  }

  Future<void> _loadData() async {
    final results = await Future.wait([
      _videoService.getVideoDetail(widget.videoId),
      _videoService.getRelated(widget.videoId),
    ]);

    if (results[0].isSuccess && results[0].data != null) {
      setState(() => _video = results[0].data);
    }
    if (results[1].isSuccess && results[1].data != null) {
      setState(() => _related = results[1].data!);
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(_video?.title ?? '加载中...')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _video == null
              ? const Center(child: Text('视频不存在'))
              : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 播放器区域
                      Container(
                        width: double.infinity,
                        aspectRatio: 16 / 9,
                        color: Colors.black,
                        child: const Center(
                          child: Icon(Icons.play_circle_outline, color: Colors.white54, size: 64),
                        ),
                      ),
                      // 视频信息
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_video!.title, style: theme.textTheme.titleLarge),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Text('${FormatUtils.formatPlayCount(_video!.playCount)}次观看', style: theme.textTheme.bodySmall),
                                const SizedBox(width: 16),
                                Text('${FormatUtils.formatPlayCount(_video!.danmakuCount)}弹幕', style: theme.textTheme.bodySmall),
                                const SizedBox(width: 16),
                                Text(FormatUtils.formatRating(_video!.rating), style: theme.textTheme.bodySmall),
                              ],
                            ),
                            if (_video!.tags.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _video!.tags.map((t) => Chip(
                                  label: Text(t, style: const TextStyle(fontSize: 12)),
                                  padding: EdgeInsets.zero,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                )).toList(),
                              ),
                            ],
                            const SizedBox(height: 16),
                            // 操作按钮
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                _actionButton(Icons.favorite_border, '收藏'),
                                _actionButton(Icons.share, '分享'),
                                _actionButton(Icons.download, '缓存'),
                                _actionButton(Icons.flag_outlined, '举报'),
                              ],
                            ),
                            const Divider(height: 32),
                            // 剧集列表
                            if (_video!.episodes.isNotEmpty) ...[
                              Text('选集', style: theme.textTheme.titleMedium),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 40,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: _video!.episodes.length,
                                  itemBuilder: (context, index) {
                                    final ep = _video!.episodes[index];
                                    return GestureDetector(
                                      onTap: () => setState(() => _currentEpisode = index),
                                      child: Container(
                                        width: 60,
                                        margin: const EdgeInsets.only(right: 8),
                                        decoration: BoxDecoration(
                                          color: _currentEpisode == index
                                              ? const Color(0xFF0EA5E9)
                                              : theme.colorScheme.surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text('${ep.number}', style: TextStyle(
                                          color: _currentEpisode == index ? Colors.white : null,
                                          fontWeight: _currentEpisode == index ? FontWeight.bold : null,
                                        )),
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const Divider(height: 32),
                            ],
                            // 简介
                            Text('简介', style: theme.textTheme.titleMedium),
                            const SizedBox(height: 8),
                            Text(_video!.description, style: theme.textTheme.bodyMedium),
                            const Divider(height: 32),
                            // 相关推荐
                            Text('相关推荐', style: theme.textTheme.titleMedium),
                            const SizedBox(height: 8),
                            ..._related.map((v) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: Image.network(v.cover, width: 120, height: 68, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Container(width: 120, height: 68, color: Colors.grey)),
                              ),
                              title: Text(v.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                              subtitle: Text(FormatUtils.formatPlayCount(v.playCount), style: theme.textTheme.bodySmall),
                              onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.play, arguments: {'videoId': v.id})),
                            )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }

  Widget _actionButton(IconData icon, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 24),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
