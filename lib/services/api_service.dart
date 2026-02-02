import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';
import '../models/task.dart';

class ApiService {
  // ВАЖНО: Замените на URL вашего веб-приложения
  // Для локальной разработки: http://10.0.2.2:5000 (Android эмулятор)
  // Для реального сервера: https://your-app.onrender.com
  static const String baseUrl = 'http://10.0.2.2:5000';
  
  String? _token;
  User? _currentUser;

  // Геттеры
  bool get isAuthenticated => _token != null;
  User? get currentUser => _currentUser;

  // Вспомогательные методы для работы с заголовками
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  // ========== АУТЕНТИФИКАЦИЯ ==========

  /// Регистрация нового пользователя
  Future<Map<String, dynamic>> register({
    required String username,
    required String password,
    required String role,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
          'role': role,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': data['message'] ?? 'Регистрация успешна'};
      } else {
        return {'success': false, 'message': data['error'] ?? 'Ошибка регистрации'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Ошибка подключения: $e'};
    }
  }

  /// Вход в систему
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Сохраняем токен и данные пользователя
        _token = data['token'];
        _currentUser = User.fromJson(data['user']);
        
        return {
          'success': true,
          'user': _currentUser,
          'message': 'Вход выполнен успешно'
        };
      } else {
        return {'success': false, 'message': data['error'] ?? 'Ошибка входа'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Ошибка подключения: $e'};
    }
  }

  /// Выход из системы
  Future<void> logout() async {
    _token = null;
    _currentUser = null;
  }

  // ========== ЗАДАЧИ ==========

  /// Получить список всех задач
  Future<List<Task>> getTasks() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/tasks'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Task.fromJson(json)).toList();
      } else {
        throw Exception('Не удалось загрузить задачи');
      }
    } catch (e) {
      throw Exception('Ошибка загрузки задач: $e');
    }
  }

  /// Получить задачи, назначенные текущему пользователю
  Future<List<Task>> getMyTasks() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/tasks/my'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Task.fromJson(json)).toList();
      } else {
        throw Exception('Не удалось загрузить задачи');
      }
    } catch (e) {
      throw Exception('Ошибка загрузки задач: $e');
    }
  }

  /// Создать новую задачу (только для team_leader)
  Future<Map<String, dynamic>> createTask({
    required String title,
    required String content,
    int? assignedTo,
    DateTime? deadline,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/tasks'),
        headers: _headers,
        body: jsonEncode({
          'title': title,
          'task': content,
          'assigned_to': assignedTo,
          'deadline': deadline?.toIso8601String(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': 'Задача создана'};
      } else {
        return {'success': false, 'message': data['error'] ?? 'Ошибка создания задачи'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Ошибка: $e'};
    }
  }

  /// Отметить задачу как выполненную
  Future<Map<String, dynamic>> completeTask(int taskId) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/tasks/$taskId/complete'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Задача отмечена как выполненная'};
      } else {
        final data = jsonDecode(response.body);
        return {'success': false, 'message': data['error'] ?? 'Ошибка'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Ошибка: $e'};
    }
  }

  /// Удалить задачу (только для team_leader)
  Future<Map<String, dynamic>> deleteTask(int taskId) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/api/tasks/$taskId'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Задача удалена'};
      } else {
        final data = jsonDecode(response.body);
        return {'success': false, 'message': data['error'] ?? 'Ошибка удаления'};
      }
    } catch (e) {
      return {'success': false, 'message': 'Ошибка: $e'};
    }
  }

  // ========== ПОЛЬЗОВАТЕЛИ ==========

  /// Получить список всех пользователей с ролью crew (для назначения задач)
  Future<List<User>> getCrewUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/api/users/crew'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => User.fromJson(json)).toList();
      } else {
        throw Exception('Не удалось загрузить пользователей');
      }
    } catch (e) {
      throw Exception('Ошибка загрузки пользователей: $e');
    }
  }
}
