import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/task_provider.dart';
import '../../data/models/task_model.dart';

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(allTasksProvider);
    final repository = ref.watch(taskRepositoryProvider);

    final totalTasks = tasks.length;
    final completedTasks = tasks.where((t) => t.isCompleted).length;
    final pendingTasks = tasks.where((t) => !t.isCompleted).length;
    final overdueTasks = tasks.where((t) => t.isOverdue).length;
    final dueSoonTasks = tasks.where((t) => t.isDueSoon).length;

    final completionRate = totalTasks == 0 ? 0.0 : completedTasks / totalTasks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildOverviewCards(
              context,
              totalTasks,
              completedTasks,
              pendingTasks,
              completionRate,
            ),
            const SizedBox(height: 24),
            _buildAlertSection(context, overdueTasks, dueSoonTasks),
            const SizedBox(height: 24),
            _buildPriorityBreakdown(context, tasks),
            const SizedBox(height: 24),
            _buildStatusBreakdown(context, tasks),
            const SizedBox(height: 24),
            _buildCategoryBreakdown(context, repository, tasks),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCards(
    BuildContext context,
    int total,
    int completed,
    int pending,
    double completionRate,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Overview',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildStatCard(
              context,
              'Total Tasks',
              total.toString(),
              Colors.blue,
            ),
            _buildStatCard(
              context,
              'Completed',
              completed.toString(),
              Colors.green,
            ),
            _buildStatCard(
              context,
              'Pending',
              pending.toString(),
              Colors.orange,
            ),
            _buildStatCard(
              context,
              'Completion Rate',
              '${(completionRate * 100).toStringAsFixed(1)}%',
              Colors.purple,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.1),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertSection(
    BuildContext context,
    int overdueTasks,
    int dueSoonTasks,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Alerts',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        if (overdueTasks > 0)
          _buildAlertCard(
            context,
            'Overdue Tasks',
            overdueTasks.toString(),
            Colors.red,
            Icons.warning,
          ),
        if (overdueTasks > 0 && dueSoonTasks > 0)
          const SizedBox(height: 8),
        if (dueSoonTasks > 0)
          _buildAlertCard(
            context,
            'Due Soon',
            dueSoonTasks.toString(),
            Colors.amber,
            Icons.schedule,
          ),
        if (overdueTasks == 0 && dueSoonTasks == 0)
          Center(
            child: Text(
              'No alerts',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ),
      ],
    );
  }

  Widget _buildAlertCard(
    BuildContext context,
    String label,
    String count,
    Color color,
    IconData icon,
  ) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: color.withOpacity(0.1),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelMedium),
              Text(
                count,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityBreakdown(BuildContext context, List<TaskModel> tasks) {
    final priorityCounts = <String, int>{};
    for (final task in tasks) {
      final label = task.priorityEnum.label;
      priorityCounts[label] = (priorityCounts[label] ?? 0) + 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tasks by Priority',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        if (priorityCounts.isEmpty)
          Center(
            child: Text(
              'No tasks',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          )
        else
          Column(
            children: priorityCounts.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildBreakdownRow(context, entry.key, entry.value, tasks.length),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildStatusBreakdown(BuildContext context, List<TaskModel> tasks) {
    final statusCounts = <String, int>{};
    for (final task in tasks) {
      statusCounts[task.status] = (statusCounts[task.status] ?? 0) + 1;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tasks by Status',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        if (statusCounts.isEmpty)
          Center(
            child: Text(
              'No tasks',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          )
        else
          Column(
            children: statusCounts.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildBreakdownRow(context, entry.key, entry.value, tasks.length),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildCategoryBreakdown(
    BuildContext context,
    TaskRepository repository,
    List<TaskModel> tasks,
  ) {
    final categories = repository.getCategories();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tasks by Category',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        if (categories.isEmpty)
          Center(
            child: Text(
              'No categories',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          )
        else
          Column(
            children: categories.map((category) {
              final count = tasks.where((t) => t.category == category).length;
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildBreakdownRow(context, category, count, tasks.length),
              );
            }).toList(),
          ),
      ],
    );
  }

  Widget _buildBreakdownRow(
    BuildContext context,
    String label,
    int count,
    int total,
  ) {
    final percentage = total == 0 ? 0.0 : (count / total);

    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Text(label, style: Theme.of(context).textTheme.labelMedium),
        ),
        Expanded(
          flex: 3,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 50,
          child: Text(
            '$count (${(percentage * 100).toStringAsFixed(0)}%)',
            style: Theme.of(context).textTheme.labelSmall,
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
