import 'package:flutter/foundation.dart';
import '../models/shop.dart';
import '../services/shop_service.dart';

class ShopProvider extends ChangeNotifier {
  final ShopService _shopService;

  ShopProvider(this._shopService);

  // 商品列表
  List<ShopItem> _shopItems = [];
  List<ShopItem> get shopItems => _shopItems;

  // 背包物品
  List<InventoryItem> _inventoryItems = [];
  List<InventoryItem> get inventoryItems => _inventoryItems;

  // 商品分类
  List<Map<String, String>> _categories = [];
  List<Map<String, String>> get categories => _categories;

  // 当前筛选分类
  String _currentCategory = '';
  String get currentCategory => _currentCategory;

  // 加载状态
  bool _isLoadingShopItems = false;
  bool get isLoadingShopItems => _isLoadingShopItems;

  bool _isLoadingInventory = false;
  bool get isLoadingInventory => _isLoadingInventory;

  bool _isPurchasing = false;
  bool get isPurchasing => _isPurchasing;

  int _shopItemsPage = 1;
  bool _hasMoreShopItems = true;

  int _inventoryPage = 1;
  bool _hasMoreInventory = true;

  /// 加载商品分类
  Future<void> loadCategories() async {
    try {
      _categories = await _shopService.getCategories();
      notifyListeners();
    } catch (e) {
      debugPrint('加载商品分类失败: $e');
    }
  }

  /// 加载商品列表
  Future<void> loadShopItems({String? category, bool refresh = false}) async {
    if (_isLoadingShopItems) return;
    if (category != null && category != _currentCategory) {
      _currentCategory = category;
      _shopItemsPage = 1;
      _hasMoreShopItems = true;
    }
    if (refresh) {
      _shopItemsPage = 1;
      _hasMoreShopItems = true;
    }
    if (!_hasMoreShopItems) return;

    _isLoadingShopItems = true;
    notifyListeners();

    try {
      final result = await _shopService.getShopItems(
        category: _currentCategory.isEmpty ? null : _currentCategory,
        page: _shopItemsPage,
      );
      if (refresh || _shopItemsPage == 1) {
        _shopItems = result;
      } else {
        _shopItems.addAll(result);
      }
      _hasMoreShopItems = result.length >= 20;
      _shopItemsPage++;
    } catch (e) {
      debugPrint('加载商品列表失败: $e');
    } finally {
      _isLoadingShopItems = false;
      notifyListeners();
    }
  }

  /// 加载背包
  Future<void> loadInventory({String? category, bool refresh = false}) async {
    if (_isLoadingInventory) return;
    if (refresh) {
      _inventoryPage = 1;
      _hasMoreInventory = true;
    }
    if (!_hasMoreInventory) return;

    _isLoadingInventory = true;
    notifyListeners();

    try {
      final result = await _shopService.getInventory(
        category: category,
        page: _inventoryPage,
      );
      if (refresh || _inventoryPage == 1) {
        _inventoryItems = result;
      } else {
        _inventoryItems.addAll(result);
      }
      _hasMoreInventory = result.length >= 20;
      _inventoryPage++;
    } catch (e) {
      debugPrint('加载背包失败: $e');
    } finally {
      _isLoadingInventory = false;
      notifyListeners();
    }
  }

  /// 购买商品
  Future<Map<String, dynamic>?> purchaseItem({
    required int itemId,
    required String currencyType,
    int quantity = 1,
  }) async {
    if (_isPurchasing) return null;
    _isPurchasing = true;
    notifyListeners();

    try {
      final result = await _shopService.purchaseItem(
        itemId: itemId,
        currencyType: currencyType,
        quantity: quantity,
      );
      // 更新商品销量
      final index = _shopItems.indexWhere((item) => item.id == itemId);
      if (index != -1) {
        final item = _shopItems[index];
        _shopItems[index] = ShopItem(
          id: item.id,
          name: item.name,
          description: item.description,
          icon: item.icon,
          category: item.category,
          price: item.price,
          currencyType: item.currencyType,
          originalPrice: item.originalPrice,
          isOnSale: item.isOnSale,
          isLimited: item.isLimited,
          stock: item.isLimited ? item.stock - quantity : item.stock,
          soldCount: item.soldCount + quantity,
          itemType: item.itemType,
          duration: item.duration,
          sortOrder: item.sortOrder,
          enabled: item.enabled,
          saleStartAt: item.saleStartAt,
          saleEndAt: item.saleEndAt,
        );
      }
      notifyListeners();
      return result;
    } catch (e) {
      debugPrint('购买商品失败: $e');
      return null;
    } finally {
      _isPurchasing = false;
      notifyListeners();
    }
  }

  /// 装备物品
  Future<bool> equipItem(int inventoryId) async {
    try {
      await _shopService.equipItem(inventoryId);
      final index = _inventoryItems.indexWhere((item) => item.id == inventoryId);
      if (index != -1) {
        final item = _inventoryItems[index];
        _inventoryItems[index] = InventoryItem(
          id: item.id,
          userId: item.userId,
          itemId: item.itemId,
          itemName: item.itemName,
          itemIcon: item.itemIcon,
          category: item.category,
          itemType: item.itemType,
          isEquipped: true,
          isActive: item.isActive,
          quantity: item.quantity,
          expiresAt: item.expiresAt,
          createdAt: item.createdAt,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('装备物品失败: $e');
      return false;
    }
  }

  /// 卸下物品
  Future<bool> unequipItem(int inventoryId) async {
    try {
      await _shopService.unequipItem(inventoryId);
      final index = _inventoryItems.indexWhere((item) => item.id == inventoryId);
      if (index != -1) {
        final item = _inventoryItems[index];
        _inventoryItems[index] = InventoryItem(
          id: item.id,
          userId: item.userId,
          itemId: item.itemId,
          itemName: item.itemName,
          itemIcon: item.itemIcon,
          category: item.category,
          itemType: item.itemType,
          isEquipped: false,
          isActive: item.isActive,
          quantity: item.quantity,
          expiresAt: item.expiresAt,
          createdAt: item.createdAt,
        );
      }
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('卸下物品失败: $e');
      return false;
    }
  }

  /// 使用消耗品
  Future<Map<String, dynamic>?> useItem(int inventoryId) async {
    try {
      final result = await _shopService.useItem(inventoryId);
      // 减少数量或移除
      final index = _inventoryItems.indexWhere((item) => item.id == inventoryId);
      if (index != -1) {
        final item = _inventoryItems[index];
        if (item.quantity > 1) {
          _inventoryItems[index] = InventoryItem(
            id: item.id,
            userId: item.userId,
            itemId: item.itemId,
            itemName: item.itemName,
            itemIcon: item.itemIcon,
            category: item.category,
            itemType: item.itemType,
            isEquipped: item.isEquipped,
            isActive: item.isActive,
            quantity: item.quantity - 1,
            expiresAt: item.expiresAt,
            createdAt: item.createdAt,
          );
        } else {
          _inventoryItems.removeAt(index);
        }
      }
      notifyListeners();
      return result;
    } catch (e) {
      debugPrint('使用物品失败: $e');
      return null;
    }
  }
}
