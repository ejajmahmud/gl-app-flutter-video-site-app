import 'package:flutter/material.dart';
import '../models/shop.dart';

class ShopItemCard extends StatelessWidget {
  final ShopItem item;
  final VoidCallback? onTap;
  final VoidCallback? onBuy;

  const ShopItemCard({
    super.key,
    required this.item,
    this.onTap,
    this.onBuy,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // 图标
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: item.icon.isNotEmpty
                    ? Text(
                        item.icon,
                        style: const TextStyle(fontSize: 30),
                      )
                    : Icon(
                        Icons.shopping_bag,
                        size: 30,
                        color: theme.colorScheme.outlineVariant,
                      ),
              ),
              const SizedBox(width: 14),
              // 信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (item.isOnSale && item.originalPrice > item.price) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.error,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${((1 - item.discountPercent) * 10).round()}折',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                        if (item.isLimited) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '限量',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.orange.shade700,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.description,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    // 价格
                    Row(
                      children: [
                        if (item.isOnSale && item.originalPrice > item.price) ...[
                          Text(
                            '${item.originalPrice}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.outline,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                        Icon(
                          _getCurrencyIcon(item.currencyType),
                          size: 14,
                          color: _getCurrencyColor(item.currencyType),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${item.price}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: _getCurrencyColor(item.currencyType),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        if (item.isLimited)
                          Text(
                            '剩余${item.stock}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: item.stock <= 10
                                  ? theme.colorScheme.error
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // 购买按钮
              _buildBuyButton(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBuyButton(BuildContext context) {
    final theme = Theme.of(context);

    if (item.isSoldOut) {
      return SizedBox(
        width: 56,
        height: 32,
        child: OutlinedButton(
          onPressed: null,
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          child: Text(
            '售罄',
            style: TextStyle(
              fontSize: 12,
              color: theme.colorScheme.outlineVariant,
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: 56,
      height: 32,
      child: ElevatedButton(
        onPressed: onBuy,
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: theme.colorScheme.onPrimary,
        ),
        child: const Text('购买', style: TextStyle(fontSize: 12)),
      ),
    );
  }

  IconData _getCurrencyIcon(String type) {
    switch (type) {
      case 'coin':
        return Icons.monetization_on;
      case 'diamond':
        return Icons.diamond;
      case 'cash':
        return Icons.attach_money;
      default:
        return Icons.monetization_on;
    }
  }

  Color _getCurrencyColor(String type) {
    switch (type) {
      case 'coin':
        return Colors.amber;
      case 'diamond':
        return Colors.cyan;
      case 'cash':
        return Colors.green;
      default:
        return Colors.amber;
    }
  }
}
