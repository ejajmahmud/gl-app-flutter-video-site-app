import '../models/user.dart';
import 'api_service.dart';

class UserService {
  final ApiService _api;

  UserService(this._api);

  Future<ApiResponse<Map<String, dynamic>>> login(String username, String password) {
    return _api.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'username': username, 'password': password},
      fromJson: (data) => Map<String, dynamic>.from(data),
    );
  }

  Future<ApiResponse<Map<String, dynamic>>> register(String username, String password, {String? nickname, String? email}) {
    return _api.post<Map<String, dynamic>>(
      '/auth/register',
      data: {
        'username': username,
        'password': password,
        if (nickname != null) 'nickname': nickname,
        if (email != null) 'email': email,
      },
      fromJson: (data) => Map<String, dynamic>.from(data),
    );
  }

  Future<ApiResponse<User>> getProfile() {
    return _api.get<User>('/user/profile', fromJson: (data) => User.fromJson(data));
  }

  Future<ApiResponse<void>> updateProfile({String? nickname, String? avatar, String? bio, int? gender}) {
    return _api.put<void>('/user/profile', data: {
      if (nickname != null) 'nickname': nickname,
      if (avatar != null) 'avatar': avatar,
      if (bio != null) 'bio': bio,
      if (gender != null) 'gender': gender,
    });
  }

  Future<ApiResponse<int>> getCoins() {
    return _api.get<int>('/user/coins', fromJson: (data) {
      if (data is int) return data;
      if (data is Map) return data['balance'] ?? 0;
      return 0;
    });
  }

  // 签到
  Future<ApiResponse<Map<String, dynamic>>> checkIn() {
    return _api.post<Map<String, dynamic>>(
      '/activity/checkin',
      fromJson: (data) => Map<String, dynamic>.from(data),
    );
  }

  // 签到状态
  Future<ApiResponse<Map<String, dynamic>>> getCheckInStatus() {
    return _api.get<Map<String, dynamic>>(
      '/activity/checkin',
      fromJson: (data) => Map<String, dynamic>.from(data),
    );
  }
}
