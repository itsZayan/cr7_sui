import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'task_model.g.dart';

enum TaskPriority {
  low(value: 0, label: 'Low'),
  medium(value: 1, label: 'Medium'),
  high(value: 2, label: 'High'),
  critical(value: 3, label: 'Critical');

  final int value;
  final String label;
  const TaskPriority({required this.value, required this.label});

  static TaskPriority fromValue(int value) {
    return TaskPriority.values.firstWhere(
      (e) => e.value == value,
      orElse: () => TaskPriority.medium,
    );
  }
}

enum TaskStatus {
  pending(label: 'Pending'),
  inProgress(label: 'In Progress'),
  completed(label: 'Completed'),
  cancelled(label: 'Cancelled');

  final String label;
  const TaskStatus({required this.label});

  static TaskStatus fromString(String value) {
    return TaskStatus.values.firstWhere(
      (e) => e.toString() == 'TaskStatus.$value',
      orElse: () => TaskStatus.pending,
    );
  }
}

@HiveType(typeId: 0)
@JsonSerializable()
class TaskModel extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String title;

  @HiveField(2)
  late String? description;

  @HiveField(3)
  late String? category;

  @HiveField(4)
  late List<String> tags;

  @HiveField(5)
  late int priority; // 0-3 for Low, Medium, High, Critical

  @HiveField(6)
  late String status; // pending, inProgress, completed, cancelled

  @HiveField(7)
  late DateTime? dueDate;

  @HiveField(8)
  late DateTime createdAt;

  @HiveField(9)
  late DateTime updatedAt;

  @HiveField(10)
  late DateTime? completedAt;

  @HiveField(11)
  late bool hasReminder;

  @HiveField(12)
  late DateTime? reminderTime;

  TaskModel({
    required this.id,
    required this.title,
    this.description,
    this.category,
    this.tags = const [],
    this.priority = 1,
    this.status = 'pending',
    this.dueDate,
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.hasReminder = false,
    this.reminderTime,
  });

  TaskPriority get priorityEnum => TaskPriority.fromValue(priority);

  TaskStatus get statusEnum => TaskStatus.values.firstWhere(
        (e) => e.name == status,
        orElse: () => TaskStatus.pending,
      );

  bool get isCompleted => status == 'completed';

  bool get isOverdue =>
      dueDate != null &&
      !isCompleted &&
      dueDate!.isBefore(DateTime.now());

  bool get isDueSoon =>
      dueDate != null &&
      !isCompleted &&
      dueDate!.isAfter(DateTime.now()) &&
      dueDate!.isBefore(DateTime.now().add(const Duration(days: 3)));

  TaskModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    List<String>? tags,
    int? priority,
    String? status,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    bool? hasReminder,
    DateTime? reminderTime,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: completedAt ?? this.completedAt,
      hasReminder: hasReminder ?? this.hasReminder,
      reminderTime: reminderTime ?? this.reminderTime,
    );
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      _$TaskModelFromJson(json);

  Map<String, dynamic> toJson() => _$TaskModelToJson(this);
}
