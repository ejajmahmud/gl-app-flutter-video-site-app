import 'package:flutter/foundation.dart';
import '../models/exp.dart';
import '../models/currency.dart';
import '../services/exp_service.dart';
import '../services/currency_service.dart';

class ExpProvider extends ChangeNotifier {
  final ExpService _expService;
  final CurrencyService _currencyService;

  ExpProvider(this._expService, this._currencyService);

  // 用户等级
  UserLevel? _userLevel;
  UserLevel? get userLevel => _userLevel;

  // 等级配置
  List<LevelConfig> _levelConfigs = [];
  List<LevelConfig> get levelConfigs => _levelConfigs;

  // 经验记录
  List<ExpRecord> _expRecords = [];
  List<ExpRecord> get expRecords => _expRecords;

  // 用户货币
  UserCurrency? _userCurrency;
  UserCurrency? get userCurrency => _userCurrency;

  // 交易记录
  List<Transaction> _transactions = [];
  List<Transaction> get transactions => _transactions;

  // 加载状态
  bool _isLoadingLevel = false;
  bool get isLoadingLevel => _isLoadingLevel;

  bool _isLoadingExpRecords = false;
  bool get isLoadingExpRecords => _isLoadingExpRecords;

  bool _isLoadingTransactions = false;
  bool get isLoadingTransactions => _isLoadingTransactions;

  int _expRecordsPage = 1;
  bool _hasMoreExpRecords = true;

  int _transactionsPage = 1;
  bool _hasMoreTransactions = true;

  /// 加载用户等级
  Future<void> loadUserLevel() async {
    _isLoadingLevel = true;
    notifyListeners();

    try {
      _userLevel = await _expService.getUserLevel();
    } catch (e) {
      debugPrint('加载用户等级失败: $e');
    } finally {
      _isLoadingLevel = false;
      notifyListeners();
    }
  }

  /// 加载等级配置
  Future<void> loadLevelConfigs() async {
    try {
      _levelConfigs = await _expService.getLevelConfigs();
      notifyListeners();
    } catch (e) {
      debugPrint('加载等级配置失败: $e');
    }
  }

  /// 加载经验记录
  Future<void> loadExpRecords({bool refresh = false}) async {
    if (_isLoadingExpRecords) return;
    if (refresh) {
      _expRecordsPage = 1;
      _hasMoreExpRecords = true;
    }
    if (!_hasMoreExpRecords) return;

    _isLoadingExpRecords = true;
    notifyListeners();

    try {
      final result = await _expService.getExpRecords(page: _expRecordsPage);
      if (refresh || _expRecordsPage == 1) {
        _expRecords = result;
      } else {
        _expRecords.addAll(result);
      }
      _hasMoreExpRecords = result.length >= 20;
      _expRecordsPage++;
    } catch (e) {
      debugPrint('加载经验记录失败: $e');
    } finally {
      _isLoadingExpRecords = false;
      notifyListeners();
    }
  }

  /// 加载用户货币
  Future<void> loadUserCurrency() async {
    try {
      _userCurrency = await _currencyService.getUserCurrency();
      notifyListeners();
    } catch (e) {
      debugPrint('加载用户货币失败: $e');
    }
  }

  /// 加载交易记录
  Future<void> loadTransactions({
    String? type,
    String? currencyType,
    bool refresh = false,
  }) async {
    if (_isLoadingTransactions) return;
    if (refresh) {
      _transactionsPage = 1;
      _hasMoreTransactions = true;
    }
    if (!_hasMoreTransactions) return;

    _isLoadingTransactions = true;
    notifyListeners();

    try {
      final result = await _currencyService.getTransactions(
        type: type,
        currencyType: currencyType,
        page: _transactionsPage,
      );
      if (refresh || _transactionsPage == 1) {
        _transactions = result;
      } else {
        _transactions.addAll(result);
      }
      _hasMoreTransactions = result.length >= 20;
      _transactionsPage++;
    } catch (e) {
      debugPrint('加载交易记录失败: $e');
    } finally {
      _isLoadingTransactions = false;
      notifyListeners();
    }
  }

  /// 刷新所有数据
  Future<void> refreshAll() async {
    await Future.wait([
      loadUserLevel(),
      loadUserCurrency(),
    ]);
  }
}
