import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/task_model.dart';
import '../../providers/task_provider.dart';
import '../widgets/task_list_item.dart';
import '../widgets/filter_bottom_sheet.dart';
import 'add_edit_task_screen.dart';

class TaskListScreen extends ConsumerStatefulWidget {
  const TaskListScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends ConsumerState<TaskListScreen> {
  late TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(allTasksProvider);
    final filters = ref.watch(taskFiltersProvider);
    final sortBy = ref.watch(taskSortProvider);

    // Apply filters and sorting
    var filteredTasks = tasks;
    if (filters.searchQuery.isNotEmpty) {
      filteredTasks = filteredTasks
          .where((task) =>
              task.title.toLowerCase().contains(filters.searchQuery.toLowerCase()) ||
              (task.description?.toLowerCase().contains(filters.searchQuery.toLowerCase()) ?? false))
          .toList();
    }

    if (filters.selectedCategory != null) {
      filteredTasks = filteredTasks
          .where((task) => task.category == filters.selectedCategory)
          .toList();
    }

    if (filters.selectedStatus != null) {
      filteredTasks = filteredTasks
          .where((task) => task.status == filters.selectedStatus)
          .toList();
    }

    if (filters.showOverdueOnly) {
      filteredTasks = filteredTasks.where((task) => task.isOverdue).toList();
    }

    // Apply sorting
    final repository = ref.watch(taskRepositoryProvider);
    filteredTasks = repository.sortTasks(filteredTasks, sortBy: sortBy);

    return Scaffold(
      appBar: _buildAppBar(context),
      body: filteredTasks.isEmpty
          ? _buildEmptyState()
          : _buildTaskList(context, filteredTasks),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('Tasks'),
      elevation: 0,
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list),
          onPressed: () => _showFilterSheet(context),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Colors.grey[600],
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create your first task to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(BuildContext context, List<TaskModel> tasks) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: tasks.length,
      itemBuilder: (context, index) {
        final task = tasks[index];
        return TaskListItem(
          task: task,
          onTap: () => _editTask(context, task),
          onToggleComplete: () => _toggleTaskCompletion(task),
          onDelete: () => _deleteTask(context, task),
        );
      },
    );
  }

  void _editTask(BuildContext context, TaskModel task) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddEditTaskScreen(task: task),
      ),
    );
  }

  void _toggleTaskCompletion(TaskModel task) {
    ref.read(allTasksProvider.notifier).toggleTaskCompletion(task.id);
  }

  Future<void> _deleteTask(BuildContext context, TaskModel task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(allTasksProvider.notifier).deleteTask(task.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task deleted')),
        );
      }
    }
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const FilterBottomSheet(),
    );
  }
}
