import 'package:flutter/material.dart';
import '../models/video.dart';
import '../utils/format_utils.dart';

class VideoCard extends StatelessWidget {
  final Video video;
  final VoidCallback? onTap;

  const VideoCard({super.key, required this.video, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 缩略图
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    video.cover,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(color: theme.colorScheme.surfaceContainerHighest, child: const Icon(Icons.video_library, color: Colors.white38)),
                  ),
                  // 时长标签
                  if (video.episodes.isNotEmpty)
                    Positioned(
                      bottom: 4,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(4)),
                        child: Text('更新至${video.episodes.last.number}集', style: const TextStyle(color: Colors.white, fontSize: 10)),
                      ),
                    ),
                  // 连载标记
                  if (video.endStatus == 0 && video.contentType == 'series')
                    const Positioned(
                      top: 4,
                      left: 4,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                        decoration: BoxDecoration(color: Color(0xFFEF4444), borderRadius: BorderRadius.circular(4)),
                        child: Text('连载中', style: TextStyle(color: Colors.white, fontSize: 10)),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          // 标题
          Text(
            video.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, height: 1.3),
          ),
          const SizedBox(height: 2),
          // 元数据
          Text(
            '${FormatUtils.formatPlayCount(video.playCount)}次观看',
            style: TextStyle(fontSize: 11, color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
