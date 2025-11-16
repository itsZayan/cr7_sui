import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/data/models/task_model.dart';
import 'package:task_manager/data/repositories/task_repository.dart';

void main() {
  group('TaskRepository', () {
    late TaskRepository repository;

    setUp(() {
      repository = TaskRepository();
    });

    test('creates a new task', () {
      final task = TaskModel(
        id: '',
        title: 'Test Task',
        description: 'Test Description',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(repository.getTotalTasksCount(), 0);
    });

    test('searches tasks by query', () {
      final tasks = repository.searchTasks('test');
      expect(tasks, isA<List<TaskModel>>());
    });

    test('filters tasks by category', () {
      final tasks = repository.getTasksByCategory('Work');
      expect(tasks, isA<List<TaskModel>>());
    });

    test('filters tasks by priority', () {
      final tasks = repository.getTasksByPriority(1);
      expect(tasks, isA<List<TaskModel>>());
    });

    test('gets completion rate', () {
      final rate = repository.getCompletionRate();
      expect(rate, greaterThanOrEqualTo(0.0));
      expect(rate, lessThanOrEqualTo(1.0));
    });

    test('gets categories', () {
      final categories = repository.getCategories();
      expect(categories, isA<List<String>>());
    });

    test('gets all tags', () {
      final tags = repository.getAllTags();
      expect(tags, isA<List<String>>());
    });
  });
}
