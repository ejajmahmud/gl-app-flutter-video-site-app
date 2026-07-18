import 'package:dio/dio.dart';
import '../models/currency.dart';

class CurrencyService {
  final Dio _dio;

  CurrencyService(this._dio);

  /// 获取用户货币信息
  Future<UserCurrency> getUserCurrency() async {
    final response = await _dio.get('/api/v1/user/currency');
    return UserCurrency.fromJson(response.data as Map<String, dynamic>);
  }

  /// 获取金币余额
  Future<int> getCoinBalance() async {
    final response = await _dio.get('/api/v1/user/coins');
    final data = response.data as Map<String, dynamic>;
    return data['coins'] as int? ?? 0;
  }

  /// 获取交易记录
  Future<List<Transaction>> getTransactions({
    String? type,
    String? currencyType,
    int page = 1,
    int pageSize = 20,
  }) async {
    final response = await _dio.get('/api/v1/user/currency/transactions', queryParameters: {
      if (type != null) 'type': type,
      if (currencyType != null) 'currency_type': currencyType,
      'page': page,
      'page_size': pageSize,
    });
    final data = response.data as Map<String, dynamic>;
    final list = data['items'] as List<dynamic>? ?? data['data'] as List<dynamic>? ?? [];
    return list.map((e) => Transaction.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// 转账金币给其他用户
  Future<Map<String, dynamic>> transferCoins({
    required int targetUserId,
    required int amount,
    String description = '',
  }) async {
    final response = await _dio.post('/api/v1/user/currency/transfer', data: {
      'target_user_id': targetUserId,
      'amount': amount,
      'description': description,
    });
    return response.data as Map<String, dynamic>;
  }

  /// 获取收入统计
  Future<Map<String, dynamic>> getIncomeStats() async {
    final response = await _dio.get('/api/v1/user/currency/income-stats');
    return response.data as Map<String, dynamic>;
  }
}
