import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/exp_provider.dart';

class CoinDisplay extends StatelessWidget {
  final int? coins;
  final double iconSize;
  final double fontSize;
  final bool showDiamonds;
  final VoidCallback? onTap;

  const CoinDisplay({
    super.key,
    this.coins,
    this.iconSize = 18,
    this.fontSize = 14,
    this.showDiamonds = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final expProvider = context.watch<ExpProvider>();
    final displayCoins = coins ?? expProvider.userCurrency?.coins ?? 0;
    final displayDiamonds = expProvider.userCurrency?.diamonds ?? 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.monetization_on,
              size: iconSize,
              color: Colors.amber,
            ),
            const SizedBox(width: 4),
            Text(
              _formatNumber(displayCoins),
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            if (showDiamonds) ...[
              const SizedBox(width: 10),
              Icon(
                Icons.diamond,
                size: iconSize,
                color: Colors.cyan,
              ),
              const SizedBox(width: 4),
              Text(
                _formatNumber(displayDiamonds),
                style: TextStyle(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 100000000) {
      return '${(number / 100000000).toStringAsFixed(1)}亿';
    }
    if (number >= 10000) {
      return '${(number / 10000).toStringAsFixed(1)}万';
    }
    return '$number';
  }
}
