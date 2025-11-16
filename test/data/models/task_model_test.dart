import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/data/models/task_model.dart';

void main() {
  group('TaskModel', () {
    test('creates a task with default values', () {
      final task = TaskModel(
        id: '1',
        title: 'Test Task',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(task.id, '1');
      expect(task.title, 'Test Task');
      expect(task.priority, 1);
      expect(task.status, 'pending');
      expect(task.isCompleted, false);
    });

    test('task is completed when status is completed', () {
      final task = TaskModel(
        id: '1',
        title: 'Test Task',
        status: 'completed',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(task.isCompleted, true);
    });

    test('task is overdue when due date is in past', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final task = TaskModel(
        id: '1',
        title: 'Test Task',
        dueDate: yesterday,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(task.isOverdue, true);
    });

    test('task is due soon when due within 3 days', () {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      final task = TaskModel(
        id: '1',
        title: 'Test Task',
        dueDate: tomorrow,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(task.isDueSoon, true);
    });

    test('copyWith creates new task with updated fields', () {
      final task = TaskModel(
        id: '1',
        title: 'Original',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final updated = task.copyWith(title: 'Updated');
      expect(updated.title, 'Updated');
      expect(updated.id, task.id);
    });

    test('TaskPriority enum has correct values', () {
      expect(TaskPriority.low.value, 0);
      expect(TaskPriority.medium.value, 1);
      expect(TaskPriority.high.value, 2);
      expect(TaskPriority.critical.value, 3);
    });

    test('JSON serialization works correctly', () {
      final task = TaskModel(
        id: '1',
        title: 'Test Task',
        description: 'Description',
        category: 'Work',
        tags: ['tag1', 'tag2'],
        priority: 2,
        status: 'inProgress',
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
      );

      final json = task.toJson();
      expect(json['id'], '1');
      expect(json['title'], 'Test Task');
      expect(json['tags'], ['tag1', 'tag2']);

      final restored = TaskModel.fromJson(json);
      expect(restored.title, task.title);
      expect(restored.tags, task.tags);
    });
  });
}
