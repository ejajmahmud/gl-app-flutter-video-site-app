import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/social.dart';
import '../providers/social_provider.dart';

class MomentCard extends StatelessWidget {
  final Moment moment;
  final VoidCallback? onTap;
  final VoidCallback? onUserTap;
  final VoidCallback? onLike;
  final VoidCallback? onComment;

  const MomentCard({
    super.key,
    required this.moment,
    this.onTap,
    this.onUserTap,
    this.onLike,
    this.onComment,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final socialProvider = context.watch<SocialProvider>();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 用户信息
            GestureDetector(
              onTap: onUserTap,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: moment.avatar.isNotEmpty
                        ? NetworkImage(moment.avatar)
                        : null,
                    child: moment.avatar.isEmpty
                        ? Text(
                            moment.nickname.isNotEmpty
                                ? moment.nickname[0]
                                : moment.username[0],
                            style: const TextStyle(fontSize: 16),
                          )
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          moment.nickname.isNotEmpty
                              ? moment.nickname
                              : moment.username,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _formatTime(moment.createdAt),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 内容
            GestureDetector(
              onTap: onTap,
              child: Text(
                moment.content,
                style: theme.textTheme.bodyMedium,
              ),
            ),

            // 图片
            if (moment.images.isNotEmpty) ...[
              const SizedBox(height: 10),
              _buildImageGrid(context),
            ],

            const SizedBox(height: 12),

            // 操作栏
            Row(
              children: [
                _buildActionButton(
                  context,
                  icon: moment.isLiked ? Icons.favorite : Icons.favorite_border,
                  label: '${moment.likeCount}',
                  color: moment.isLiked
                      ? theme.colorScheme.error
                      : theme.colorScheme.onSurfaceVariant,
                  onTap: () {
                    if (moment.isLiked) {
                      socialProvider.unlikeMoment(moment.id);
                    } else {
                      socialProvider.likeMoment(moment.id);
                    }
                    onLike?.call();
                  },
                ),
                const SizedBox(width: 24),
                _buildActionButton(
                  context,
                  icon: Icons.chat_bubble_outline,
                  label: '${moment.commentCount}',
                  onTap: onComment,
                ),
                const SizedBox(width: 24),
                _buildActionButton(
                  context,
                  icon: Icons.share_outlined,
                  label: '${moment.shareCount}',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('分享功能开发中')),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGrid(BuildContext context) {
    final count = moment.images.length;
    if (count == 1) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 200),
          child: Image.network(
            moment.images[0],
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              height: 150,
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Icon(Icons.broken_image, size: 40),
            ),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),
      itemCount: count > 9 ? 9 : count,
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.network(
            moment.images[index],
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: const Icon(Icons.broken_image, size: 24),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color ?? theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: color ?? theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);
    if (diff.inMinutes < 1) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    if (diff.inDays < 7) return '${diff.inDays}天前';
    return DateFormat('yyyy-MM-dd').format(dateTime);
  }
}
