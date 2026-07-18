import 'package:dio/dio.dart';
import '../models/shop.dart';

class ShopService {
  final Dio _dio;

  ShopService(this._dio);

  /// 获取商品列表
  Future<List<ShopItem>> getShopItems({String? category, int page = 1, int pageSize = 20}) async {
    final response = await _dio.get('/api/v1/shop/items', queryParameters: {
      if (category != null) 'category': category,
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => ShopItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 获取商品详情
  Future<ShopItem> getShopItem(int itemId) async {
    final response = await _dio.get('/api/v1/shop/items/$itemId');
    return ShopItem.fromJson(response.data as Map<String, dynamic>);
  }

  /// 购买商品
  Future<Map<String, dynamic>> purchaseItem({
    required int itemId,
    required String currencyType,
    int quantity = 1,
  }) async {
    final response = await _dio.post('/api/v1/shop/items/$itemId/purchase', data: {
      'currency_type': currencyType,
      'quantity': quantity,
    });
    return response.data as Map<String, dynamic>;
  }

  /// 获取背包物品
  Future<List<InventoryItem>> getInventory({String? category, int page = 1, int pageSize = 20}) async {
    final response = await _dio.get('/api/v1/shop/inventory', queryParameters: {
      if (category != null) 'category': category,
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => InventoryItem.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 装备物品
  Future<void> equipItem(int inventoryId) async {
    await _dio.put('/api/v1/shop/inventory/$inventoryId/equip');
  }

  /// 卸下物品
  Future<void> unequipItem(int inventoryId) async {
    await _dio.put('/api/v1/shop/inventory/$inventoryId/unequip');
  }

  /// 使用消耗品
  Future<Map<String, dynamic>> useItem(int inventoryId) async {
    final response = await _dio.post('/api/v1/shop/inventory/$inventoryId/use');
    return response.data as Map<String, dynamic>;
  }

  /// 赠送物品给其他用户
  Future<Map<String, dynamic>> giftItem({
    required int inventoryId,
    required int targetUserId,
  }) async {
    final response = await _dio.post('/api/v1/shop/inventory/$inventoryId/gift', data: {
      'target_user_id': targetUserId,
    });
    return response.data as Map<String, dynamic>;
  }

  /// 获取商品分类
  Future<List<Map<String, String>>> getCategories() async {
    final response = await _dio.get('/api/v1/shop/categories');
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) {
      final item = e as Map<String, dynamic>;
      return {
        'key': item['key'] as String? ?? '',
        'name': item['name'] as String? ?? '',
      };
    }).toList();
  }

  /// 获取购买记录
  Future<List<Map<String, dynamic>>> getPurchaseHistory({int page = 1, int pageSize = 20}) async {
    final response = await _dio.get('/api/v1/shop/purchase-history', queryParameters: {
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => e as Map<String, dynamic>).toList();
  }
}
