import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/task_model.dart';
import '../../providers/task_provider.dart';

class FilterBottomSheet extends ConsumerStatefulWidget {
  const FilterBottomSheet({Key? key}) : super(key: key);

  @override
  ConsumerState<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends ConsumerState<FilterBottomSheet> {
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
    final filters = ref.watch(taskFiltersProvider);
    final categories = ref.watch(categoriesProvider);
    final sortBy = ref.watch(taskSortProvider);

    return DraggableScrollableSheet(
      expand: false,
      builder: (context, scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildSearchField(),
                const SizedBox(height: 16),
                _buildCategoryFilter(categories, filters),
                const SizedBox(height: 16),
                _buildPriorityFilter(filters),
                const SizedBox(height: 16),
                _buildStatusFilter(filters),
                const SizedBox(height: 16),
                _buildSortOptions(sortBy),
                const SizedBox(height: 16),
                _buildOverdueToggle(filters),
                const SizedBox(height: 24),
                _buildActionButtons(context, filters),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Filters & Sort',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        labelText: 'Search',
        hintText: 'Search tasks...',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      onChanged: (value) {
        ref.read(taskFiltersProvider.notifier).setSearchQuery(value);
      },
    );
  }

  Widget _buildCategoryFilter(
    List<String> categories,
    TaskFilters filters,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (categories.isEmpty)
          Text(
            'No categories',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey,
            ),
          )
        else
          Wrap(
            spacing: 8,
            children: categories
                .map((category) => FilterChip(
              label: Text(category),
              selected: filters.selectedCategory == category,
              onSelected: (selected) {
                ref
                    .read(taskFiltersProvider.notifier)
                    .setSelectedCategory(
                      selected ? category : null,
                    );
              },
            ))
                .toList(),
          ),
      ],
    );
  }

  Widget _buildPriorityFilter(TaskFilters filters) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priority',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: TaskPriority.values
              .map((priority) => FilterChip(
            label: Text(priority.label),
            selected: filters.selectedPriority == priority.value,
            onSelected: (selected) {
              ref
                  .read(taskFiltersProvider.notifier)
                  .setSelectedPriority(
                    selected ? priority.value : null,
                  );
            },
          ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildStatusFilter(TaskFilters filters) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: ['pending', 'inProgress', 'completed', 'cancelled']
              .map((status) => FilterChip(
            label: Text(status),
            selected: filters.selectedStatus == status,
            onSelected: (selected) {
              ref
                  .read(taskFiltersProvider.notifier)
                  .setSelectedStatus(selected ? status : null);
            },
          ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildSortOptions(String sortBy) {
    const sortOptions = [
      'createdAt',
      'priority',
      'dueDate',
      'title',
      'category',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sort By',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: sortOptions
              .map((option) => FilterChip(
            label: Text(option),
            selected: sortBy == option,
            onSelected: (selected) {
              if (selected) {
                ref.read(taskSortProvider.notifier).setSortBy(option);
              }
            },
          ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildOverdueToggle(TaskFilters filters) {
    return Row(
      children: [
        Checkbox(
          value: filters.showOverdueOnly,
          onChanged: (value) {
            ref
                .read(taskFiltersProvider.notifier)
                .setShowOverdueOnly(value ?? false);
          },
        ),
        const Text('Show overdue only'),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, TaskFilters filters) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () {
              ref.read(taskFiltersProvider.notifier).resetFilters();
              _searchController.clear();
              ref.read(taskSortProvider.notifier).setSortBy('createdAt');
            },
            child: const Text('Reset'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Apply'),
          ),
        ),
      ],
    );
  }
}
