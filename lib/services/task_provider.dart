import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class TaskProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Task> _tasks = [];
  List<User> _crewUsers = [];
  bool _isLoading = false;
  String? _error;

  List<Task> get tasks => _tasks;
  List<User> get crewUsers => _crewUsers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Фильтрация задач
  List<Task> get myTasks {
    final userId = _apiService.currentUser?.id;
    if (userId == null) return [];
    return _tasks.where((task) => task.assignedTo == userId).toList();
  }

  List<Task> get pendingTasks => _tasks.where((t) => t.isPending).toList();
  List<Task> get completedTasks => _tasks.where((t) => t.isCompleted).toList();
  List<Task> get overdueTasks => _tasks.where((t) => t.isOverdue).toList();

  /// Загрузка всех задач
  Future<void> loadTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tasks = await _apiService.getTasks();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Ошибка загрузки задач: $e';
      notifyListeners();
    }
  }

  /// Загрузка задач текущего пользователя
  Future<void> loadMyTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tasks = await _apiService.getMyTasks();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _error = 'Ошибка загрузки задач: $e';
      notifyListeners();
    }
  }

  /// Загрузка пользователей crew (для назначения задач)
  Future<void> loadCrewUsers() async {
    try {
      _crewUsers = await _apiService.getCrewUsers();
      notifyListeners();
    } catch (e) {
      debugPrint('Ошибка загрузки пользователей: $e');
    }
  }

  /// Создание новой задачи
  Future<bool> createTask({
    required String title,
    required String content,
    int? assignedTo,
    DateTime? deadline,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _apiService.createTask(
        title: title,
        content: content,
        assignedTo: assignedTo,
        deadline: deadline,
      );

      _isLoading = false;

      if (result['success']) {
        await loadTasks(); // Обновляем список задач
        return true;
      } else {
        _error = result['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _error = 'Ошибка создания задачи: $e';
      notifyListeners();
      return false;
    }
  }

  /// Отметка задачи как выполненной
  Future<bool> completeTask(int taskId) async {
    try {
      final result = await _apiService.completeTask(taskId);

      if (result['success']) {
        // Обновляем локальный список
        final index = _tasks.indexWhere((t) => t.id == taskId);
        if (index != -1) {
          _tasks[index] = Task(
            id: _tasks[index].id,
            taskInfoId: _tasks[index].taskInfoId,
            title: _tasks[index].title,
            content: _tasks[index].content,
            createdAt: _tasks[index].createdAt,
            authorName: _tasks[index].authorName,
            assignedByName: _tasks[index].assignedByName,
            assignedToName: _tasks[index].assignedToName,
            assignedTo: _tasks[index].assignedTo,
            deadline: _tasks[index].deadline,
            status: 'completed',
          );
        }
        notifyListeners();
        return true;
      } else {
        _error = result['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Ошибка: $e';
      notifyListeners();
      return false;
    }
  }

  /// Удаление задачи
  Future<bool> deleteTask(int taskId) async {
    try {
      final result = await _apiService.deleteTask(taskId);

      if (result['success']) {
        _tasks.removeWhere((t) => t.id == taskId);
        notifyListeners();
        return true;
      } else {
        _error = result['message'];
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Ошибка: $e';
      notifyListeners();
      return false;
    }
  }

  /// Очистка ошибки
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
