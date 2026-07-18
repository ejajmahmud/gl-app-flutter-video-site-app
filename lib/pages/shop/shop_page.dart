import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/shop_provider.dart';
import '../../providers/exp_provider.dart';
import '../../widgets/shop_item_card.dart';
import '../../widgets/coin_display.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key});

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  String _selectedCategory = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<ShopProvider>();
    await Future.wait([
      provider.loadCategories(),
      provider.loadShopItems(refresh: true),
    ]);
    await context.read<ExpProvider>().loadUserCurrency();
  }

  Future<void> _handlePurchase(int itemId, String currencyType) async {
    final provider = context.read<ShopProvider>();
    final result = await provider.purchaseItem(
      itemId: itemId,
      currencyType: currencyType,
    );
    if (result != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('购买成功')),
      );
      await context.read<ExpProvider>().loadUserCurrency();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('购买失败')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('商城'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: CoinDisplay(
              onTap: () {
                Navigator.pushNamed(context, '/inventory');
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // 分类筛选
          _buildCategoryFilter(),
          // 商品列表
          Expanded(
            child: Consumer<ShopProvider>(
              builder: (context, provider, child) {
                if (provider.isLoadingShopItems && provider.shopItems.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (provider.shopItems.isEmpty) {
                  return RefreshIndicator(
                    onRefresh: () => provider.loadShopItems(refresh: true),
                    child: ListView(
                      children: const [
                        SizedBox(height: 200),
                        Center(
                          child: Text(
                            '暂无商品',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.loadShopItems(refresh: true),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: provider.shopItems.length,
                    itemBuilder: (context, index) {
                      final item = provider.shopItems[index];
                      return ShopItemCard(
                        item: item,
                        onBuy: () => _handlePurchase(item.id, item.currencyType),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Consumer<ShopProvider>(
      builder: (context, provider, child) {
        if (provider.categories.isEmpty) {
          return const SizedBox.shrink();
        }

        return SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: const Text('全部'),
                  selected: _selectedCategory.isEmpty,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = '';
                    });
                    provider.loadShopItems(category: '', refresh: true);
                  },
                ),
              ),
              ...provider.categories.map((category) {
                final key = category['key'] ?? '';
                final name = category['name'] ?? '';
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(name),
                    selected: _selectedCategory == key,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = selected ? key : '';
                      });
                      provider.loadShopItems(
                        category: selected ? key : '',
                        refresh: true,
                      );
                    },
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }
}
