import 'package:flutter/material.dart';
import '../models/gamification.dart';

class AchievementCard extends StatefulWidget {
  final Achievement achievement;
  final VoidCallback? onClaim;

  const AchievementCard({
    super.key,
    required this.achievement,
    this.onClaim,
  });

  @override
  State<AchievementCard> createState() => _AchievementCardState();
}

class _AchievementCardState extends State<AchievementCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _glowAnimation;
  bool _showUnlockAnimation = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _glowAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.achievement.isUnlocked && !widget.achievement.isClaimed) {
      _showUnlockAnimation = true;
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant AchievementCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.achievement.isUnlocked &&
        !widget.achievement.isClaimed &&
        !_showUnlockAnimation) {
      _showUnlockAnimation = true;
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final achievement = widget.achievement;
    final isLocked = !achievement.isUnlocked;

    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return Container(
          decoration: _showUnlockAnimation
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.amber.withValues(alpha: 0.3 * _glowAnimation.value),
                      blurRadius: 12 * _glowAnimation.value,
                      spreadRadius: 2 * _glowAnimation.value,
                    ),
                  ],
                )
              : null,
          child: child,
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // 图标
              _buildIcon(context),
              const SizedBox(width: 14),
              // 信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          achievement.name,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isLocked
                                ? theme.colorScheme.onSurfaceVariant
                                : null,
                          ),
                        ),
                        const SizedBox(width: 6),
                        // 等级星星
                        Row(
                          children: List.generate(
                            achievement.level,
                            (_) => Icon(
                              Icons.star,
                              size: 12,
                              color: isLocked
                                  ? theme.colorScheme.outlineVariant
                                  : Colors.amber,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      achievement.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isLocked
                            ? theme.colorScheme.outSurfaceVariant
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    // 进度条
                    if (!achievement.isClaimed)
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: achievement.progressPercent,
                                minHeight: 4,
                                backgroundColor:
                                    theme.colorScheme.surfaceContainerHighest,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  achievement.isUnlocked
                                      ? Colors.amber
                                      : theme.colorScheme.tertiary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${achievement.progress}/${achievement.target}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // 奖励和操作
              _buildAction(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context) {
    final theme = Theme.of(context);
    final isLocked = !widget.achievement.isUnlocked;

    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: isLocked
            ? theme.colorScheme.surfaceContainerHighest
            : Colors.amber.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      alignment: Alignment.center,
      child: widget.achievement.icon.isNotEmpty
          ? Text(
              widget.achievement.icon,
              style: TextStyle(fontSize: isLocked ? 20 : 26),
            )
          : Icon(
              Icons.emoji_events,
              size: 26,
              color: isLocked
                  ? theme.colorScheme.outlineVariant
                  : Colors.amber,
            ),
    );
  }

  Widget _buildAction(BuildContext context) {
    final theme = Theme.of(context);
    final achievement = widget.achievement;

    if (achievement.isClaimed) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.check_circle,
            color: theme.colorScheme.primary,
            size: 20,
          ),
          const SizedBox(height: 2),
          Text(
            '已领取',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      );
    }

    if (achievement.isUnlocked) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 60,
            height: 28,
            child: ElevatedButton(
              onPressed: widget.onClaim,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
              ),
              child: const Text('领取', style: TextStyle(fontSize: 12)),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '+${achievement.reward}',
            style: theme.textTheme.labelSmall?.copyWith(
              color: Colors.amber,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.lock_outline,
          color: theme.colorScheme.outlineVariant,
          size: 20,
        ),
        const SizedBox(height: 2),
        Text(
          '+${achievement.reward}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.outlineVariant,
          ),
        ),
      ],
    );
  }
}

class AnimatedBuilder extends AnimatedWidget {
  final Widget Function(BuildContext context, Widget? child) builder;
  final Widget? child;

  const AnimatedBuilder({
    super.key,
    required super.listenable,
    required this.builder,
    this.child,
  }) : super();

  @override
  Widget build(BuildContext context) {
    return builder(context, child);
  }
}
