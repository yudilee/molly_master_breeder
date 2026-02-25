import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../database/db_helper.dart';
import '../models/task_reminder.dart';
import '../services/notification_service.dart';

class TaskProvider with ChangeNotifier {
  List<TaskReminder> _tasks = [];
  final _dbHelper = DBHelper();

  List<TaskReminder> get tasks => [..._tasks];

  List<TaskReminder> get pendingTasks =>
      _tasks.where((t) => !t.isCompleted).toList();

  List<TaskReminder> getTasksForDate(DateTime date) {
    return _tasks.where((t) {
      return t.dueDate.year == date.year &&
          t.dueDate.month == date.month &&
          t.dueDate.day == date.day;
    }).toList();
  }

  Future<void> fetchTasks() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('tasks', orderBy: 'due_date ASC');
    _tasks = maps.map((m) => TaskReminder.fromMap(m)).toList();
    notifyListeners();
  }

  Future<void> addTask(TaskReminder task) async {
    final newTask = task.copyWith(id: const Uuid().v4());
    final db = await _dbHelper.database;
    await db.insert('tasks', newTask.toMap());
    _tasks.add(newTask);
    _tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
    
    if (!newTask.isCompleted) {
      await NotificationService().scheduleTaskNotification(newTask);
    }
    
    notifyListeners();
  }

  Future<void> updateTask(TaskReminder task) async {
    final db = await _dbHelper.database;
    await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      _tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));
      
      if (task.isCompleted) {
        await NotificationService().cancelScheduledNotification(task);
      } else {
        await NotificationService().scheduleTaskNotification(task);
      }
      
      notifyListeners();
    }
  }

  Future<void> toggleTaskCompletion(String id) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final updatedTask = _tasks[index].copyWith(isCompleted: !_tasks[index].isCompleted);
      await updateTask(updatedTask);
    }
  }

  Future<void> deleteTask(String id) async {
    final taskIndex = _tasks.indexWhere((t) => t.id == id);
    if (taskIndex != -1) {
      await NotificationService().cancelScheduledNotification(_tasks[taskIndex]);
    }

    final db = await _dbHelper.database;
    await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  Future<void> clearAll() async {
    for (var task in _tasks) {
      await NotificationService().cancelScheduledNotification(task);
    }
    final db = await _dbHelper.database;
    await db.delete('tasks');
    _tasks = [];
    notifyListeners();
  }
}
