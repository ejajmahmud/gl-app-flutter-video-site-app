import 'package:flutter/material.dart';
import '../models/gamification.dart';

class BadgeCard extends StatelessWidget {
  final Badge badge;
  final VoidCallback? onTap;
  final VoidCallback? onEquip;
  final VoidCallback? onUnequip;

  const BadgeCard({
    super.key,
    required this.badge,
    this.onTap,
    this.onEquip,
    this.onUnequip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 图标
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: badge.isEquipped
                      ? theme.colorScheme.primary.withValues(alpha: 0.1)
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                  border: badge.isEquipped
                      ? Border.all(
                          color: theme.colorScheme.primary,
                          width: 2,
                        )
                      : null,
                ),
                alignment: Alignment.center,
                child: badge.icon.isNotEmpty
                    ? Text(
                        badge.icon,
                        style: const TextStyle(fontSize: 28),
                      )
                    : Icon(
                        Icons.shield,
                        size: 28,
                        color: badge.isEquipped
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                      ),
              ),
              const SizedBox(height: 8),
              // 名称
              Text(
                badge.name,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              // 等级
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
                  badge.level,
                  (_) => Icon(
                    Icons.star,
                    size: 10,
                    color: Colors.amber,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              // 操作按钮
              SizedBox(
                width: double.infinity,
                height: 28,
                child: badge.isEquipped
                    ? OutlinedButton(
                        onPressed: onUnequip,
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          side: BorderSide(
                            color: theme.colorScheme.outlineVariant,
                          ),
                        ),
                        child: Text(
                          '卸下',
                          style: TextStyle(
                            fontSize: 11,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      )
                    : ElevatedButton(
                        onPressed: onEquip,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                        ),
                        child: const Text(
                          '装备',
                          style: TextStyle(fontSize: 11),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
