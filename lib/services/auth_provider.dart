import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isTeamLeader => _user?.isTeamLeader ?? false;

  AuthProvider() {
    _loadUser();
  }

  /// Загрузка данных пользователя из локального хранилища
  Future<void> _loadUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt('user_id');
      final username = prefs.getString('username');
      final role = prefs.getString('role');

      if (userId != null && username != null && role != null) {
        _user = User(
          id: userId,
          username: username,
          role: role,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Ошибка загрузки пользователя: $e');
    }
  }

  /// Сохранение данных пользователя в локальное хранилище
  Future<void> _saveUser(User user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('user_id', user.id);
      await prefs.setString('username', user.username);
      await prefs.setString('role', user.role);
    } catch (e) {
      debugPrint('Ошибка сохранения пользователя: $e');
    }
  }

  /// Регистрация
  Future<bool> register({
    required String username,
    required String password,
    required String role,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _apiService.register(
        username: username,
        password: password,
        role: role,
      );

      _isLoading = false;
      
      if (result['success']) {
        notifyListeners();
        return true;
      } else {
        _error = result['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = 'Ошибка регистрации: $e';
      notifyListeners();
      return false;
    }
  }

  /// Вход
  Future<bool> login({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _apiService.login(
        username: username,
        password: password,
      );

      _isLoading = false;
      
      if (result['success']) {
        _user = result['user'] as User;
        await _saveUser(_user!);
        notifyListeners();
        return true;
      } else {
        _error = result['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = 'Ошибка входа: $e';
      notifyListeners();
      return false;
    }
  }

  /// Выход
  Future<void> logout() async {
    await _apiService.logout();
    _user = null;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    
    notifyListeners();
  }

  /// Очистка ошибки
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
