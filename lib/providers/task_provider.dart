import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/task_model.dart';
import '../data/repositories/task_repository.dart';

final taskRepositoryProvider = Provider((ref) => TaskRepository());

final allTasksProvider = StateNotifierProvider<TasksNotifier, List<TaskModel>>(
  (ref) {
    final repository = ref.watch(taskRepositoryProvider);
    return TasksNotifier(repository);
  },
);

final filteredTasksProvider =
    StateNotifierProvider<FilteredTasksNotifier, List<TaskModel>>(
  (ref) {
    final tasks = ref.watch(allTasksProvider);
    final filters = ref.watch(taskFiltersProvider);
    final sortBy = ref.watch(taskSortProvider);
    return FilteredTasksNotifier(
      tasks: tasks,
      filters: filters,
      sortBy: sortBy,
      repository: ref.watch(taskRepositoryProvider),
    );
  },
);

final taskFiltersProvider =
    StateNotifierProvider<FiltersNotifier, TaskFilters>(
  (ref) => FiltersNotifier(),
);

final taskSortProvider = StateNotifierProvider<SortNotifier, String>(
  (ref) => SortNotifier(),
);

final taskStatisticsProvider = StateNotifierProvider<StatisticsNotifier, TaskStatistics>(
  (ref) {
    final tasks = ref.watch(allTasksProvider);
    final repository = ref.watch(taskRepositoryProvider);
    return StatisticsNotifier(tasks, repository);
  },
);

final taskSearchProvider =
    StateNotifierProvider<SearchNotifier, String>(
  (ref) => SearchNotifier(),
);

final selectedCategoryProvider =
    StateNotifierProvider<SelectedCategoryNotifier, String?>(
  (ref) => SelectedCategoryNotifier(),
);

final categoriesProvider = StateNotifierProvider<CategoriesNotifier, List<String>>(
  (ref) {
    final tasks = ref.watch(allTasksProvider);
    final repository = ref.watch(taskRepositoryProvider);
    return CategoriesNotifier(tasks, repository);
  },
);

final tagsProvider = StateNotifierProvider<TagsNotifier, List<String>>(
  (ref) {
    final tasks = ref.watch(allTasksProvider);
    final repository = ref.watch(taskRepositoryProvider);
    return TagsNotifier(tasks, repository);
  },
);

final undoRedoProvider =
    StateNotifierProvider<UndoRedoNotifier, UndoRedoState>(
  (ref) => UndoRedoNotifier(ref.watch(taskRepositoryProvider)),
);

// Notifiers and State Classes

class TasksNotifier extends StateNotifier<List<TaskModel>> {
  final TaskRepository _repository;

  TasksNotifier(this._repository) : super(_repository.getAllTasks());

  Future<void> loadAllTasks() async {
    state = _repository.getAllTasks();
  }

  Future<TaskModel> addTask(TaskModel task) async {
    final newTask = await _repository.createTask(task);
    state = [...state, newTask];
    return newTask;
  }

  Future<void> updateTask(TaskModel task) async {
    await _repository.updateTask(task);
    state = [
      for (final t in state)
        if (t.id == task.id) task else t,
    ];
  }

  Future<void> deleteTask(String id) async {
    await _repository.deleteTask(id);
    state = state.where((task) => task.id != id).toList();
  }

  Future<void> toggleTaskCompletion(String id) async {
    final task = state.firstWhere((t) => t.id == id);
    final updatedTask = task.copyWith(
      status: task.isCompleted ? 'pending' : 'completed',
      completedAt: task.isCompleted ? null : DateTime.now(),
    );
    await updateTask(updatedTask);
  }

  Future<void> clearAllTasks() async {
    await _repository.clearAllTasks();
    state = [];
  }
}

class FilteredTasksNotifier extends StateNotifier<List<TaskModel>> {
  final TaskRepository _repository;

  FilteredTasksNotifier({
    required List<TaskModel> tasks,
    required TaskFilters filters,
    required String sortBy,
    required this.repository,
  })  : _repository = repository,
        super(_applyFiltersAndSort(tasks, filters, sortBy, _repository));

  final TaskRepository repository;

  static List<TaskModel> _applyFiltersAndSort(
    List<TaskModel> tasks,
    TaskFilters filters,
    String sortBy,
    TaskRepository repository,
  ) {
    var result = tasks;

    // Apply search
    if (filters.searchQuery.isNotEmpty) {
      final query = filters.searchQuery.toLowerCase();
      result = result
          .where((task) =>
              task.title.toLowerCase().contains(query) ||
              (task.description?.toLowerCase().contains(query) ?? false))
          .toList();
    }

    // Apply category filter
    if (filters.selectedCategory != null) {
      result = result
          .where((task) => task.category == filters.selectedCategory)
          .toList();
    }

    // Apply priority filter
    if (filters.selectedPriority != null) {
      result =
          result.where((task) => task.priority == filters.selectedPriority).toList();
    }

    // Apply status filter
    if (filters.selectedStatus != null) {
      result = result.where((task) => task.status == filters.selectedStatus).toList();
    }

    // Apply tag filters
    if (filters.selectedTags.isNotEmpty) {
      result = result
          .where((task) =>
              filters.selectedTags.any((tag) => task.tags.contains(tag)))
          .toList();
    }

    // Apply overdue filter
    if (filters.showOverdueOnly) {
      result = result.where((task) => task.isOverdue).toList();
    }

    // Apply sort
    result = repository.sortTasks(result, sortBy: sortBy);

    return result;
  }

  void updateFilters(TaskFilters filters, String sortBy) {
    state = _applyFiltersAndSort(state, filters, sortBy, _repository);
  }
}

class FiltersNotifier extends StateNotifier<TaskFilters> {
  FiltersNotifier() : super(const TaskFilters());

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setSelectedCategory(String? category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setSelectedPriority(int? priority) {
    state = state.copyWith(selectedPriority: priority);
  }

  void setSelectedStatus(String? status) {
    state = state.copyWith(selectedStatus: status);
  }

  void setSelectedTags(List<String> tags) {
    state = state.copyWith(selectedTags: tags);
  }

  void setShowOverdueOnly(bool show) {
    state = state.copyWith(showOverdueOnly: show);
  }

  void resetFilters() {
    state = const TaskFilters();
  }
}

class SortNotifier extends StateNotifier<String> {
  SortNotifier() : super('createdAt');

  void setSortBy(String sortBy) {
    state = sortBy;
  }
}

class StatisticsNotifier extends StateNotifier<TaskStatistics> {
  final TaskRepository _repository;

  StatisticsNotifier(List<TaskModel> tasks, this._repository)
      : super(_calculateStatistics(tasks, _repository));

  static TaskStatistics _calculateStatistics(
    List<TaskModel> tasks,
    TaskRepository repository,
  ) {
    return TaskStatistics(
      totalTasks: tasks.length,
      completedTasks: tasks.where((t) => t.isCompleted).length,
      completionRate: tasks.isEmpty
          ? 0.0
          : tasks.where((t) => t.isCompleted).length / tasks.length,
      pendingTasks: tasks.where((t) => !t.isCompleted).length,
      overdueTasks: tasks.where((t) => t.isOverdue).length,
      dueSoonTasks: tasks.where((t) => t.isDueSoon).length,
      criticalTasks: tasks.where((t) => t.priority == 3).length,
      tasksByPriority: repository.getTasksCountByPriority(),
      tasksByStatus: repository.getTasksCountByStatus(),
    );
  }

  void updateStatistics(List<TaskModel> tasks) {
    state = _calculateStatistics(tasks, _repository);
  }
}

class SearchNotifier extends StateNotifier<String> {
  SearchNotifier() : super('');

  void setSearchQuery(String query) {
    state = query;
  }

  void clearSearch() {
    state = '';
  }
}

class SelectedCategoryNotifier extends StateNotifier<String?> {
  SelectedCategoryNotifier() : super(null);

  void setCategory(String? category) {
    state = category;
  }
}

class CategoriesNotifier extends StateNotifier<List<String>> {
  final TaskRepository _repository;

  CategoriesNotifier(List<TaskModel> tasks, this._repository)
      : super(_repository.getCategories());

  void updateCategories(List<TaskModel> tasks) {
    state = _repository.getCategories();
  }
}

class TagsNotifier extends StateNotifier<List<String>> {
  final TaskRepository _repository;

  TagsNotifier(List<TaskModel> tasks, this._repository)
      : super(_repository.getAllTags());

  void updateTags(List<TaskModel> tasks) {
    state = _repository.getAllTags();
  }
}

class UndoRedoNotifier extends StateNotifier<UndoRedoState> {
  final TaskRepository _repository;

  UndoRedoNotifier(this._repository)
      : super(const UndoRedoState(undoStack: [], redoStack: []));

  void addToHistory(TaskModel task, String action) {
    final newHistory = UndoRedoAction(
      task: task,
      action: action,
      timestamp: DateTime.now(),
    );
    state = state.copyWith(
      undoStack: [...state.undoStack, newHistory],
      redoStack: [],
    );
  }

  Future<void> undo() async {
    if (state.undoStack.isEmpty) return;
    final lastAction = state.undoStack.last;
    final newUndoStack = state.undoStack.toList()..removeLast();

    // Perform the opposite action
    switch (lastAction.action) {
      case 'add':
        await _repository.deleteTask(lastAction.task.id);
        break;
      case 'delete':
        await _repository.createTask(lastAction.task);
        break;
      case 'update':
        // This would need the previous state, simplified for now
        await _repository.updateTask(lastAction.task);
        break;
    }

    state = state.copyWith(
      undoStack: newUndoStack,
      redoStack: [...state.redoStack, lastAction],
    );
  }

  Future<void> redo() async {
    if (state.redoStack.isEmpty) return;
    final lastAction = state.redoStack.last;
    final newRedoStack = state.redoStack.toList()..removeLast();

    // Perform the action again
    switch (lastAction.action) {
      case 'add':
        await _repository.createTask(lastAction.task);
        break;
      case 'delete':
        await _repository.deleteTask(lastAction.task.id);
        break;
      case 'update':
        await _repository.updateTask(lastAction.task);
        break;
    }

    state = state.copyWith(
      undoStack: [...state.undoStack, lastAction],
      redoStack: newRedoStack,
    );
  }
}

// State Classes

class TaskFilters {
  final String searchQuery;
  final String? selectedCategory;
  final int? selectedPriority;
  final String? selectedStatus;
  final List<String> selectedTags;
  final bool showOverdueOnly;

  const TaskFilters({
    this.searchQuery = '',
    this.selectedCategory,
    this.selectedPriority,
    this.selectedStatus,
    this.selectedTags = const [],
    this.showOverdueOnly = false,
  });

  TaskFilters copyWith({
    String? searchQuery,
    String? selectedCategory,
    int? selectedPriority,
    String? selectedStatus,
    List<String>? selectedTags,
    bool? showOverdueOnly,
  }) {
    return TaskFilters(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedPriority: selectedPriority ?? this.selectedPriority,
      selectedStatus: selectedStatus ?? this.selectedStatus,
      selectedTags: selectedTags ?? this.selectedTags,
      showOverdueOnly: showOverdueOnly ?? this.showOverdueOnly,
    );
  }
}

class TaskStatistics {
  final int totalTasks;
  final int completedTasks;
  final double completionRate;
  final int pendingTasks;
  final int overdueTasks;
  final int dueSoonTasks;
  final int criticalTasks;
  final Map<int, int> tasksByPriority;
  final Map<String, int> tasksByStatus;

  const TaskStatistics({
    required this.totalTasks,
    required this.completedTasks,
    required this.completionRate,
    required this.pendingTasks,
    required this.overdueTasks,
    required this.dueSoonTasks,
    required this.criticalTasks,
    required this.tasksByPriority,
    required this.tasksByStatus,
  });

  TaskStatistics copyWith({
    int? totalTasks,
    int? completedTasks,
    double? completionRate,
    int? pendingTasks,
    int? overdueTasks,
    int? dueSoonTasks,
    int? criticalTasks,
    Map<int, int>? tasksByPriority,
    Map<String, int>? tasksByStatus,
  }) {
    return TaskStatistics(
      totalTasks: totalTasks ?? this.totalTasks,
      completedTasks: completedTasks ?? this.completedTasks,
      completionRate: completionRate ?? this.completionRate,
      pendingTasks: pendingTasks ?? this.pendingTasks,
      overdueTasks: overdueTasks ?? this.overdueTasks,
      dueSoonTasks: dueSoonTasks ?? this.dueSoonTasks,
      criticalTasks: criticalTasks ?? this.criticalTasks,
      tasksByPriority: tasksByPriority ?? this.tasksByPriority,
      tasksByStatus: tasksByStatus ?? this.tasksByStatus,
    );
  }
}

class UndoRedoState {
  final List<UndoRedoAction> undoStack;
  final List<UndoRedoAction> redoStack;

  const UndoRedoState({
    required this.undoStack,
    required this.redoStack,
  });

  UndoRedoState copyWith({
    List<UndoRedoAction>? undoStack,
    List<UndoRedoAction>? redoStack,
  }) {
    return UndoRedoState(
      undoStack: undoStack ?? this.undoStack,
      redoStack: redoStack ?? this.redoStack,
    );
  }
}

class UndoRedoAction {
  final TaskModel task;
  final String action; // 'add', 'delete', 'update'
  final DateTime timestamp;

  UndoRedoAction({
    required this.task,
    required this.action,
    required this.timestamp,
  });
}
