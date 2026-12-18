import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/database_service.dart';

class TaskProvider extends ChangeNotifier {
  final DatabaseService _database = DatabaseService.instance;

  List<Task> _tasks = [];

  bool _isLoading = false;
  String? _error;

  List<Task> get tasks => _tasks;

  bool get isLoading => _isLoading;

  String? get error => _error;

  int get totalTasks => _tasks.length;

  int get completedTasks =>
      _tasks.where((task) => task.isDone).length;

  int get pendingTasks =>
      _tasks.where((task) => !task.isDone).length;

  Future<void> loadTasks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _tasks = await _database.getTasks();
    } catch (e) {
      _error = 'Gagal memuat data tugas.';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    try {
      await _database.insertTask(task);
      await loadTasks();
    } catch (e) {
      _error = 'Gagal menyimpan tugas.';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      await _database.updateTask(task);
      await loadTasks();
    } catch (e) {
      _error = 'Gagal memperbarui tugas.';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await _database.deleteTask(id);
      await loadTasks();
    } catch (e) {
      _error = 'Gagal menghapus tugas.';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> toggleTask(Task task) async {
    final updatedTask = task.copyWith(
      isDone: !task.isDone,
    );

    await updateTask(updatedTask);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
