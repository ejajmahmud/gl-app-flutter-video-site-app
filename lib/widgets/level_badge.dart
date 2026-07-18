import 'package:flutter/material.dart';
import '../models/exp.dart';

class LevelBadge extends StatelessWidget {
  final int level;
  final String levelName;
  final String levelIcon;
  final double size;
  final bool showLabel;

  const LevelBadge({
    super.key,
    required this.level,
    this.levelName = '',
    this.levelIcon = '',
    this.size = 40,
    this.showLabel = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = _getLevelColors(level);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: colors[0].withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: levelIcon.isNotEmpty
              ? Text(
                  levelIcon,
                  style: TextStyle(fontSize: size * 0.5),
                )
              : Text(
                  'Lv$level',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: size * 0.28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        if (showLabel && levelName.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            levelName,
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors[0],
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  List<Color> _getLevelColors(int level) {
    if (level >= 50) return [const Color(0xFFFFD700), const Color(0xFFFF8C00)];
    if (level >= 40) return [const Color(0xFFE040FB), const Color(0xFF7C4DFF)];
    if (level >= 30) return [const Color(0xFF448AFF), const Color(0xFF00BCD4)];
    if (level >= 20) return [const Color(0xFF66BB6A), const Color(0xFF26A69A)];
    if (level >= 10) return [const Color(0xFF42A5F5), const Color(0xFF1E88E5)];
    return [const Color(0xFF78909C), const Color(0xFF546E7A)];
  }
}

class LevelProgressBar extends StatelessWidget {
  final UserLevel userLevel;

  const LevelProgressBar({
    super.key,
    required this.userLevel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Lv.${userLevel.level} ${userLevel.levelName}',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              userLevel.isMaxLevel
                  ? '已满级'
                  : '距离下一级还需 ${userLevel.expToNextLevel} 经验',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: userLevel.isMaxLevel ? 1.0 : userLevel.progressPercent,
            minHeight: 10,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation<Color>(
              theme.colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${userLevel.experience}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              userLevel.isMaxLevel ? 'MAX' : '${userLevel.nextLevelExp}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
