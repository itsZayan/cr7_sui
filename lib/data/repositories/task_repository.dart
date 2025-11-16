import 'package:uuid/uuid.dart';
import '../models/task_model.dart';
import '../local/hive_service.dart';

class TaskRepository {
  final _taskBox = HiveService.taskBox;

  // Create
  Future<TaskModel> createTask(TaskModel task) async {
    final newTask = task.copyWith(
      id: task.id.isEmpty ? const Uuid().v4() : task.id,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await _taskBox.put(newTask.id, newTask);
    return newTask;
  }

  // Read
  TaskModel? getTaskById(String id) {
    return _taskBox.get(id);
  }

  List<TaskModel> getAllTasks() {
    return _taskBox.values.toList();
  }

  // Update
  Future<TaskModel> updateTask(TaskModel task) async {
    final updatedTask = task.copyWith(updatedAt: DateTime.now());
    await _taskBox.put(updatedTask.id, updatedTask);
    return updatedTask;
  }

  // Delete
  Future<void> deleteTask(String id) async {
    await _taskBox.delete(id);
  }

  // Delete multiple
  Future<void> deleteTasks(List<String> ids) async {
    for (final id in ids) {
      await _taskBox.delete(id);
    }
  }

  // Get tasks by category
  List<TaskModel> getTasksByCategory(String category) {
    return _taskBox.values
        .where((task) => task.category == category)
        .toList();
  }

  // Get tasks by priority
  List<TaskModel> getTasksByPriority(int priority) {
    return _taskBox.values.where((task) => task.priority == priority).toList();
  }

  // Get tasks by status
  List<TaskModel> getTasksByStatus(String status) {
    return _taskBox.values.where((task) => task.status == status).toList();
  }

  // Get overdue tasks
  List<TaskModel> getOverdueTasks() {
    return _taskBox.values.where((task) => task.isOverdue).toList();
  }

  // Get due soon tasks
  List<TaskModel> getDueSoonTasks() {
    return _taskBox.values.where((task) => task.isDueSoon).toList();
  }

  // Get completed tasks
  List<TaskModel> getCompletedTasks() {
    return _taskBox.values.where((task) => task.isCompleted).toList();
  }

  // Get pending tasks
  List<TaskModel> getPendingTasks() {
    return _taskBox.values.where((task) => !task.isCompleted).toList();
  }

  // Search tasks
  List<TaskModel> searchTasks(String query) {
    final lowerQuery = query.toLowerCase();
    return _taskBox.values
        .where((task) =>
            task.title.toLowerCase().contains(lowerQuery) ||
            (task.description?.toLowerCase().contains(lowerQuery) ?? false))
        .toList();
  }

  // Get unique categories
  List<String> getCategories() {
    final categories = <String>{};
    for (final task in _taskBox.values) {
      if (task.category != null && task.category!.isNotEmpty) {
        categories.add(task.category!);
      }
    }
    return categories.toList()..sort();
  }

  // Get all tags
  List<String> getAllTags() {
    final tags = <String>{};
    for (final task in _taskBox.values) {
      tags.addAll(task.tags);
    }
    return tags.toList()..sort();
  }

  // Get tasks by tags
  List<TaskModel> getTasksByTag(String tag) {
    return _taskBox.values.where((task) => task.tags.contains(tag)).toList();
  }

  // Get tasks for date range
  List<TaskModel> getTasksForDateRange(DateTime start, DateTime end) {
    return _taskBox.values
        .where((task) =>
            task.dueDate != null &&
            task.dueDate!.isAfter(start) &&
            task.dueDate!.isBefore(end.add(const Duration(days: 1))))
        .toList();
  }

  // Sort tasks
  List<TaskModel> sortTasks(
    List<TaskModel> tasks, {
    required String sortBy,
  }) {
    final sorted = List<TaskModel>.from(tasks);
    switch (sortBy) {
      case 'priority':
        sorted.sort((a, b) => b.priority.compareTo(a.priority));
        break;
      case 'dueDate':
        sorted.sort((a, b) {
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
      case 'createdAt':
        sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'category':
        sorted.sort((a, b) =>
            (a.category ?? '').compareTo(b.category ?? ''));
        break;
      case 'title':
        sorted.sort((a, b) => a.title.compareTo(b.title));
        break;
    }
    return sorted;
  }

  // Filter tasks with multiple criteria
  List<TaskModel> filterTasks({
    String? category,
    int? priority,
    String? status,
    List<String>? tags,
    bool? isOverdue,
  }) {
    var results = _taskBox.values.toList();

    if (category != null) {
      results = results.where((task) => task.category == category).toList();
    }

    if (priority != null) {
      results = results.where((task) => task.priority == priority).toList();
    }

    if (status != null) {
      results = results.where((task) => task.status == status).toList();
    }

    if (tags != null && tags.isNotEmpty) {
      results = results
          .where((task) =>
              tags.any((tag) => task.tags.contains(tag)))
          .toList();
    }

    if (isOverdue == true) {
      results = results.where((task) => task.isOverdue).toList();
    }

    return results;
  }

  // Statistics
  int getTotalTasksCount() => _taskBox.length;

  int getCompletedTasksCount() =>
      _taskBox.values.where((task) => task.isCompleted).length;

  double getCompletionRate() {
    final total = getTotalTasksCount();
    if (total == 0) return 0.0;
    return getCompletedTasksCount() / total;
  }

  Map<String, int> getTasksCountByStatus() {
    final counts = <String, int>{};
    for (final task in _taskBox.values) {
      counts[task.status] = (counts[task.status] ?? 0) + 1;
    }
    return counts;
  }

  Map<int, int> getTasksCountByPriority() {
    final counts = <int, int>{};
    for (final task in _taskBox.values) {
      counts[task.priority] = (counts[task.priority] ?? 0) + 1;
    }
    return counts;
  }

  int getUpcomingTasksCount() {
    final now = DateTime.now();
    final tomorrow = now.add(const Duration(days: 1));
    return _taskBox.values
        .where((task) =>
            task.dueDate != null &&
            task.dueDate!.isAfter(now) &&
            task.dueDate!.isBefore(tomorrow.add(const Duration(days: 6))))
        .length;
  }

  // Clear all tasks
  Future<void> clearAllTasks() async {
    await _taskBox.clear();
  }
}
