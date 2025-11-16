# Task Manager

A complete, production-ready Flutter Task Manager mobile app with local storage backend using Hive and Material Design 3 components.

## Features

### Core Task Management
- **Add, Edit, Delete Tasks**: Full CRUD operations with persistent storage
- **Task Completion**: Mark tasks as complete/incomplete with visual indicators
- **Task Descriptions**: Add detailed descriptions to tasks
- **Rich Task Metadata**: Support for categories, tags, due dates, and reminders

### Task Organization
- **Categories**: Organize tasks by custom categories
- **Tags**: Add multiple tags to tasks for flexible organization
- **Priority Levels**: Low, Medium, High, Critical with visual color coding
- **Task Status**: Pending, In Progress, Completed, Cancelled states

### Advanced Filtering & Sorting
- **Search**: Full-text search across task titles and descriptions
- **Smart Filters**: 
  - Filter by category, priority, and status
  - Show overdue tasks only
  - Filter by due date ranges
  - Multi-tag filtering
- **Flexible Sorting**: Sort by priority, due date, creation date, title, or category

### Task Scheduling
- **Due Dates**: Set due dates for tasks
- **Reminders**: Enable optional reminders for tasks
- **Overdue Detection**: Automatic detection and highlighting of overdue tasks
- **Due Soon Alerts**: Visual indicators for tasks due within 3 days

### Statistics & Analytics
- **Dashboard**: Overview of task metrics
  - Total tasks count
  - Completed tasks count
  - Completion rate percentage
  - Pending tasks count
- **Task Breakdown**: 
  - Tasks by priority level
  - Tasks by status
  - Tasks by category
- **Alerts**: Quick view of overdue and due-soon tasks

### User Experience
- **Undo/Redo Support**: Revert task operations
- **Responsive Design**: Optimized for all mobile screen sizes
- **Material Design 3**: Modern, polished UI with proper theming
- **Dark Mode Support**: Full dark theme support
- **Persistent Storage**: Offline-first experience with Hive local database

## Project Structure

```
lib/
├── main.dart                          # App entry point
├── data/
│   ├── local/
│   │   └── hive_service.dart          # Hive database service
│   ├── models/
│   │   ├── task_model.dart            # Task data model with enums
│   │   └── task_model.g.dart          # Generated JSON serialization
│   └── repositories/
│       └── task_repository.dart       # Data access layer with CRUD operations
├── providers/
│   └── task_provider.dart             # Riverpod state management (notifiers and state classes)
└── presentation/
    ├── screens/
    │   ├── home_screen.dart           # Main navigation with bottom nav
    │   ├── task_list_screen.dart      # Task list with search & filters
    │   ├── add_edit_task_screen.dart  # Create/edit task form
    │   ├── statistics_screen.dart     # Analytics and metrics dashboard
    │   └── settings_screen.dart       # App settings and data management
    └── widgets/
        ├── task_list_item.dart        # Individual task list item
        └── filter_bottom_sheet.dart   # Filter and sort interface
```

## Technology Stack

- **Framework**: Flutter 3.10+
- **State Management**: Riverpod 2.4.0
- **Local Storage**: Hive 2.2.3 (NoSQL database)
- **Serialization**: JSON with `json_serializable`
- **UI**: Material Design 3
- **Date/Time**: `intl` package
- **ID Generation**: `uuid` package

## Getting Started

### Prerequisites
- Flutter SDK 3.10.0 or higher
- Dart SDK 3.0.0 or higher

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd task_manager
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Building for Production

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## Architecture

### Clean Architecture Principles
- **Models Layer** (`data/models/`): Data structures with enums and type definitions
- **Repository Layer** (`data/repositories/`): Business logic and data access
- **Service Layer** (`data/local/`): Database and external service integrations
- **State Management** (`providers/`): Riverpod notifiers and state classes
- **Presentation Layer** (`presentation/`): UI screens and widgets

### State Management with Riverpod
- **TasksNotifier**: Manages all tasks list
- **FilteredTasksNotifier**: Applies filters and sorting
- **FiltersNotifier**: Manages filter state
- **SortNotifier**: Manages sorting preferences
- **StatisticsNotifier**: Calculates and updates statistics
- **UndoRedoNotifier**: Handles undo/redo operations
- **CategoriesNotifier & TagsNotifier**: Manage taxonomy

### Database with Hive
- Non-relational NoSQL database for fast local storage
- Type-safe adapters generated with `build_runner`
- Full support for complex data types
- Hot reload and migration support

## API Reference

### TaskRepository Methods

#### CRUD Operations
- `createTask(TaskModel)`: Add a new task
- `getTaskById(String)`: Retrieve a task by ID
- `getAllTasks()`: Get all tasks
- `updateTask(TaskModel)`: Modify an existing task
- `deleteTask(String)`: Remove a task
- `deleteTasks(List<String>)`: Remove multiple tasks
- `clearAllTasks()`: Delete all tasks

#### Search & Filter
- `searchTasks(String)`: Full-text search
- `getTasksByCategory(String)`: Filter by category
- `getTasksByPriority(int)`: Filter by priority
- `getTasksByStatus(String)`: Filter by status
- `getTasksByTag(String)`: Filter by tag
- `getTasksForDateRange(DateTime, DateTime)`: Get tasks in date range
- `filterTasks({...})`: Apply multiple filters

#### Organization
- `getCategories()`: Get all unique categories
- `getAllTags()`: Get all unique tags
- `getTasksByTag(String)`: Tasks with specific tag

#### Sorting & Organizing
- `sortTasks(List<TaskModel>, {required String sortBy})`: Sort with multiple options
  - Options: `priority`, `dueDate`, `createdAt`, `category`, `title`

#### Statistics
- `getTotalTasksCount()`: Total number of tasks
- `getCompletedTasksCount()`: Number of completed tasks
- `getCompletionRate()`: Completion percentage
- `getTasksCountByStatus()`: Task distribution by status
- `getTasksCountByPriority()`: Task distribution by priority
- `getUpcomingTasksCount()`: Tasks due within 7 days

## Usage Examples

### Creating a Task
```dart
final task = TaskModel(
  id: '', // Empty - will be generated
  title: 'Complete project',
  description: 'Finish the Flutter app',
  category: 'Work',
  tags: ['flutter', 'mobile'],
  priority: 2, // High
  status: 'pending',
  dueDate: DateTime.now().add(const Duration(days: 3)),
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
);

await ref.read(allTasksProvider.notifier).addTask(task);
```

### Filtering Tasks
```dart
ref.read(taskFiltersProvider.notifier).setSelectedCategory('Work');
ref.read(taskFiltersProvider.notifier).setSelectedPriority(2);
ref.read(taskSortProvider.notifier).setSortBy('dueDate');

final filtered = ref.watch(allTasksProvider); // Gets filtered tasks
```

### Getting Statistics
```dart
final stats = ref.watch(taskStatisticsProvider);
print('Total: ${stats.totalTasks}');
print('Completed: ${stats.completedTasks}');
print('Rate: ${stats.completionRate * 100}%');
```

## Data Persistence

All tasks are automatically persisted to the device's local storage using Hive. The database is initialized on app startup and all operations are automatically synced.

### Hive Database Box
- **Box Name**: `'tasks'`
- **Type**: `TaskModel`
- **Location**: Device's application documents directory

## Future Enhancements

- Cloud synchronization (Firebase Firestore)
- Task attachments and notes
- Subtasks support
- Task templates
- Recurring tasks
- Team collaboration features
- Export to calendar integrations
- Custom notifications

## License

This project is licensed under the MIT License.

## Support

For issues, feature requests, or questions, please open an issue in the repository.
