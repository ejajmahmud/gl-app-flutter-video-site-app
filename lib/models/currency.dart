class UserCurrency {
  final int userId;
  final int coins;
  final int diamonds;
  final int vipPoints;

  const UserCurrency({
    required this.userId,
    this.coins = 0,
    this.diamonds = 0,
    this.vipPoints = 0,
  });

  factory UserCurrency.fromJson(Map<String, dynamic> json) {
    return UserCurrency(
      userId: json['user_id'] as int,
      coins: json['coins'] as int? ?? 0,
      diamonds: json['diamonds'] as int? ?? 0,
      vipPoints: json['vip_points'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'coins': coins,
      'diamonds': diamonds,
      'vip_points': vipPoints,
    };
  }
}

class Transaction {
  final int id;
  final int userId;
  final int amount;
  final String currencyType; // coin, diamond, vip_point
  final String type; // watch_episode, gift, reward, purchase, admin, task, achievement, checkin, invite
  final String description;
  final int refId;
  final String refType;
  final int balanceAfter;
  final String nodeId;
  final DateTime createdAt;

  const Transaction({
    required this.id,
    required this.userId,
    required this.amount,
    required this.currencyType,
    required this.type,
    this.description = '',
    this.refId = 0,
    this.refType = '',
    required this.balanceAfter,
    this.nodeId = '',
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as int,
      userId: json['user_id'] as int,
      amount: json['amount'] as int,
      currencyType: json['currency_type'] as String? ?? 'coin',
      type: json['type'] as String,
      description: json['desc'] as String? ?? json['description'] as String? ?? '',
      refId: json['ref_id'] as int? ?? 0,
      refType: json['ref_type'] as String? ?? '',
      balanceAfter: json['balance'] as int? ?? json['balance_after'] as int? ?? 0,
      nodeId: json['node_id'] as String? ?? '',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'amount': amount,
      'currency_type': currencyType,
      'type': type,
      'description': description,
      'ref_id': refId,
      'ref_type': refType,
      'balance_after': balanceAfter,
      'node_id': nodeId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isIncome => amount > 0;

  bool get isExpense => amount < 0;

  String get amountDisplay => isIncome ? '+$amount' : '$amount';
}
