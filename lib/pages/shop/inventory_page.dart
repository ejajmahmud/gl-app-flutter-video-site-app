import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/shop_provider.dart';
import '../../models/shop.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  String _selectedCategory = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await context.read<ShopProvider>().loadInventory(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的背包'),
      ),
      body: Consumer<ShopProvider>(
        builder: (context, provider, child) {
          if (provider.isLoadingInventory && provider.inventoryItems.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.inventoryItems.isEmpty) {
            return RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                children: const [
                  SizedBox(height: 200),
                  Center(
                    child: Text(
                      '背包空空如也',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadData,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: provider.inventoryItems.length,
              itemBuilder: (context, index) {
                return _buildInventoryItem(
                  context,
                  provider.inventoryItems[index],
                  provider,
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildInventoryItem(
    BuildContext context,
    InventoryItem item,
    ShopProvider provider,
  ) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // 图标
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: item.isEquipped
                    ? theme.colorScheme.primary.withValues(alpha: 0.1)
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: item.isEquipped
                    ? Border.all(color: theme.colorScheme.primary, width: 2)
                    : null,
              ),
              alignment: Alignment.center,
              child: item.itemIcon.isNotEmpty
                  ? Text(item.itemIcon, style: const TextStyle(fontSize: 28))
                  : Icon(
                      Icons.inventory_2,
                      size: 28,
                      color: item.isEquipped
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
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
                      Text(
                        item.itemName,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (item.isEquipped) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '使用中',
                            style: TextStyle(
                              fontSize: 10,
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                      if (item.isExpired) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.error.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '已过期',
                            style: TextStyle(
                              fontSize: 10,
                              color: theme.colorScheme.error,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.category,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (item.quantity > 1) ...[
                    const SizedBox(height: 2),
                    Text(
                      '数量: ${item.quantity}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (item.expiresAt != null && !item.isPermanent) ...[
                    const SizedBox(height: 2),
                    Text(
                      '有效期至: ${_formatDate(item.expiresAt!)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: item.isExpired
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 10),
            // 操作按钮
            _buildAction(context, item, provider),
          ],
        ),
      ),
    );
  }

  Widget _buildAction(BuildContext context, InventoryItem item, ShopProvider provider) {
    if (item.isExpired || !item.isActive) {
      return const SizedBox.shrink();
    }

    if (item.isEquipped) {
      return SizedBox(
        width: 56,
        height: 32,
        child: OutlinedButton(
          onPressed: () async {
            final success = await provider.unequipItem(item.id);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(success ? '已卸下' : '操作失败')),
              );
            }
          },
          style: OutlinedButton.styleFrom(
            padding: EdgeInsets.zero,
          ),
          child: const Text('卸下', style: TextStyle(fontSize: 12)),
        ),
      );
    }

    if (item.itemType == 'consumable') {
      return SizedBox(
        width: 56,
        height: 32,
        child: ElevatedButton(
          onPressed: () async {
            final result = await provider.useItem(item.id);
            if (result != null && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('使用成功')),
              );
            } else if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('使用失败')),
              );
            }
          },
          style: ElevatedButton.styleFrom(
            padding: EdgeInsets.zero,
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
          child: const Text('使用', style: TextStyle(fontSize: 12)),
        ),
      );
    }

    return SizedBox(
      width: 56,
      height: 32,
      child: ElevatedButton(
        onPressed: () async {
          final success = await provider.equipItem(item.id);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(success ? '装备成功' : '操作失败')),
            );
          }
        },
        style: ElevatedButton.styleFrom(
          padding: EdgeInsets.zero,
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
        child: const Text('装备', style: TextStyle(fontSize: 12)),
      ),
    );
  }

  String _formatDate(DateTime dateTime) {
    return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')}';
  }
}
