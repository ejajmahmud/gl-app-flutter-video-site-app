class ShopItem {
  final int id;
  final String name;
  final String description;
  final String icon;
  final String category; // avatar_frame, title, effect, gift, vip
  final int price;
  final String currencyType; // coin, diamond, cash
  final int originalPrice;
  final bool isOnSale;
  final bool isLimited;
  final int stock;
  final int soldCount;
  final String itemType; // consumable, permanent, timed
  final int duration; // 有效期(秒), 0为永久
  final int sortOrder;
  final bool enabled;
  final DateTime? saleStartAt;
  final DateTime? saleEndAt;

  const ShopItem({
    required this.id,
    required this.name,
    this.description = '',
    this.icon = '',
    this.category = '',
    this.price = 0,
    this.currencyType = 'coin',
    this.originalPrice = 0,
    this.isOnSale = false,
    this.isLimited = false,
    this.stock = -1,
    this.soldCount = 0,
    this.itemType = 'permanent',
    this.duration = 0,
    this.sortOrder = 0,
    this.enabled = true,
    this.saleStartAt,
    this.saleEndAt,
  });

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String? ?? '',
      category: json['category'] as String? ?? '',
      price: json['price'] as int? ?? 0,
      currencyType: json['currency_type'] as String? ?? 'coin',
      originalPrice: json['original_price'] as int? ?? 0,
      isOnSale: json['is_on_sale'] as bool? ?? false,
      isLimited: json['is_limited'] as bool? ?? false,
      stock: json['stock'] as int? ?? -1,
      soldCount: json['sold_count'] as int? ?? 0,
      itemType: json['item_type'] as String? ?? 'permanent',
      duration: json['duration'] as int? ?? 0,
      sortOrder: json['sort_order'] as int? ?? 0,
      enabled: json['enabled'] as bool? ?? true,
      saleStartAt: json['sale_start_at'] != null
          ? DateTime.parse(json['sale_start_at'] as String)
          : null,
      saleEndAt: json['sale_end_at'] != null
          ? DateTime.parse(json['sale_end_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'icon': icon,
      'category': category,
      'price': price,
      'currency_type': currencyType,
      'original_price': originalPrice,
      'is_on_sale': isOnSale,
      'is_limited': isLimited,
      'stock': stock,
      'sold_count': soldCount,
      'item_type': itemType,
      'duration': duration,
      'sort_order': sortOrder,
      'enabled': enabled,
      'sale_start_at': saleStartAt?.toIso8601String(),
      'sale_end_at': saleEndAt?.toIso8601String(),
    };
  }

  bool get isSoldOut => isLimited && stock <= 0;

  double get discountPercent =>
      originalPrice > 0 ? (price / originalPrice) : 1.0;
}

class InventoryItem {
  final int id;
  final int userId;
  final int itemId;
  final String itemName;
  final String itemIcon;
  final String category;
  final String itemType;
  final bool isEquipped;
  final bool isActive;
  final int quantity;
  final DateTime? expiresAt;
  final DateTime createdAt;

  const InventoryItem({
    required this.id,
    required this.userId,
    required this.itemId,
    required this.itemName,
    this.itemIcon = '',
    this.category = '',
    this.itemType = 'permanent',
    this.isEquipped = false,
    this.isActive = true,
    this.quantity = 1,
    this.expiresAt,
    required this.createdAt,
  });

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    return InventoryItem(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      itemId: json['item_id'] as int,
      itemName: json['item_name'] as String,
      itemIcon: json['item_icon'] as String? ?? '',
      category: json['category'] as String? ?? '',
      itemType: json['item_type'] as String? ?? 'permanent',
      isEquipped: json['is_equipped'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      quantity: json['quantity'] as int? ?? 1,
      expiresAt: json['expires_at'] != null
          ? DateTime.parse(json['expires_at'] as String)
          : null,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'item_id': itemId,
      'item_name': itemName,
      'item_icon': itemIcon,
      'category': category,
      'item_type': itemType,
      'is_equipped': isEquipped,
      'is_active': isActive,
      'quantity': quantity,
      'expires_at': expiresAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isExpired =>
      expiresAt != null && DateTime.now().isAfter(expiresAt!);

  bool get isPermanent => itemType == 'permanent' && expiresAt == null;
}
