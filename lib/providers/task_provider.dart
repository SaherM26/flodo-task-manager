import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/task.dart';
import 'package:uuid/uuid.dart';

class TaskProvider extends ChangeNotifier {
  final Box<Task> _taskBox = Hive.box<Task>('tasks');
  final uuid = const Uuid();

  bool isLoading = false;

  List<Task> get tasks => _taskBox.values.toList();

  // CREATE TASK
  Future<void> addTask({
    required String title,
    required String description,
    required DateTime dueDate,
    required TaskStatus status,
    String? blockedByTaskId,
  }) async {
    isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    final task = Task(
      id: uuid.v4(),
      title: title,
      description: description,
      dueDate: dueDate,
      status: status,
      blockedByTaskId: blockedByTaskId,
    );

    await _taskBox.put(task.id, task);

    isLoading = false;
    notifyListeners();
  }

  // UPDATE TASK
  Future<void> updateTask(Task task) async {
    isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 2));

    await _taskBox.put(task.id, task);

    isLoading = false;
    notifyListeners();
  }

  // DELETE TASK
  Future<void> deleteTask(String id) async {
    await _taskBox.delete(id);
    notifyListeners();
  }

  // GET TASK BY ID
  Task? getTaskById(String id) {
    return _taskBox.get(id);
  }
}
