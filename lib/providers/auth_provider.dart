import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/user_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;
  late final UserService _userService;

  User? _user;
  bool _isLoading = false;
  String? _error;

  AuthProvider(this._apiService) {
    _userService = UserService(_apiService);
    _loadUser();
  }

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null && _apiService.isAuthenticated;

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token != null) {
      _apiService.setToken(token);
      await _fetchProfile();
    }
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _userService.login(username, password);
      if (result.isSuccess && result.data != null) {
        final token = result.data!['token'] as String;
        _apiService.setToken(token);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await _fetchProfile();
        return true;
      } else {
        _error = result.message;
        return false;
      }
    } catch (e) {
      _error = '登录失败: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register(String username, String password, {String? nickname, String? email}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _userService.register(username, password, nickname: nickname, email: email);
      if (result.isSuccess && result.data != null) {
        final token = result.data!['token'] as String;
        _apiService.setToken(token);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        await _fetchProfile();
        return true;
      } else {
        _error = result.message;
        return false;
      }
    } catch (e) {
      _error = '注册失败: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchProfile() async {
    try {
      final result = await _userService.getProfile();
      if (result.isSuccess && result.data != null) {
        _user = result.data;
      }
    } catch (_) {}
    notifyListeners();
  }

  Future<void> logout() async {
    _user = null;
    _apiService.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }
}
