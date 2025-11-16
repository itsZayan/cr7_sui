# Task Manager App - Architecture Documentation

## Overview

The Task Manager app is built with a clean, scalable architecture using Flutter with Material Design 3. It follows best practices for state management, data persistence, and separation of concerns.

## Architecture Layers

### 1. Data Layer (`lib/data/`)

#### Models (`data/models/`)
- **TaskModel**: Core data structure representing a task
  - Fields: id, title, description, category, tags, priority, status, dueDate, createdAt, updatedAt, completedAt, hasReminder, reminderTime
  - Enums: TaskPriority (Low, Medium, High, Critical), TaskStatus (pending, inProgress, completed, cancelled)
  - JSON serialization with `json_serializable`
  - Hive adapter for local storage

#### Repository (`data/repositories/`)
- **TaskRepository**: Single source of truth for task data
  - CRUD operations (Create, Read, Update, Delete)
  - Search and filter methods
  - Sorting capabilities
  - Statistics calculations
  - Direct interaction with HiveService

#### Local Storage Service (`data/local/`)
- **HiveService**: Manages Hive database initialization and access
  - Type-safe database access
  - Box management
  - Adapter registration

### 2. State Management Layer (`lib/providers/`)

Uses **Riverpod** for state management with the following notifiers:

#### Core Notifiers
- **TasksNotifier**: Manages the complete list of tasks
  - Load all tasks from repository
  - Add, update, delete tasks
  - Toggle task completion
  - Clear all tasks
  - Extends: `StateNotifier<List<TaskModel>>`

- **FilteredTasksNotifier**: Applies filters and sorting to tasks
  - Combines TasksNotifier, FiltersNotifier, and SortNotifier
  - Dynamic filtering based on search, category, priority, status, tags
  - Apply sorting
  - Extends: `StateNotifier<List<TaskModel>>`

#### Supporting Notifiers
- **FiltersNotifier**: Manages filter state
  - Search query
  - Selected category, priority, status
  - Selected tags
  - Show overdue only toggle
  - Reset filters

- **SortNotifier**: Manages sorting preference
  - Default: 'createdAt'
  - Options: priority, dueDate, title, category

- **StatisticsNotifier**: Calculates task statistics
  - Total tasks, completed tasks, pending tasks
  - Completion rate
  - Overdue and due-soon counts
  - Critical task count
  - Tasks by priority and status

- **SearchNotifier**: Manages search query

- **SelectedCategoryNotifier**: Manages selected category filter

- **CategoriesNotifier**: Manages list of unique categories

- **TagsNotifier**: Manages list of unique tags

- **UndoRedoNotifier**: Implements undo/redo functionality
  - Maintains undo and redo stacks
  - Performs opposite actions on undo
  - Restores actions on redo

#### State Classes
- **TaskFilters**: Immutable filter configuration
  - searchQuery, selectedCategory, selectedPriority, selectedStatus, selectedTags, showOverdueOnly

- **TaskStatistics**: Immutable statistics data
  - Contains all metrics for dashboard display

- **UndoRedoState**: Immutable undo/redo state
  - Maintains history stacks

- **UndoRedoAction**: Records task changes
  - task, action (add/delete/update), timestamp

### 3. Presentation Layer (`lib/presentation/`)

#### Screens (`presentation/screens/`)

1. **HomeScreen**
   - Main entry point with navigation
   - PageView with 3 main screens
   - BottomNavigationBar for navigation
   - FloatingActionButton for adding tasks
   - Manages page state and transitions

2. **TaskListScreen**
   - Displays list of tasks
   - Integrates filtering and search
   - AppBar with filter button
   - Empty state when no tasks
   - Task items with quick actions
   - Edit task on item tap
   - Delete with confirmation
   - Toggle completion on checkbox

3. **AddEditTaskScreen**
   - Create new or edit existing task
   - Form with all task fields:
     - Title (required)
     - Description
     - Priority selector
     - Status dropdown
     - Category
     - Due date picker
     - Tags management
     - Reminder configuration
   - Validation before save
   - Success feedback

4. **StatisticsScreen**
   - Dashboard with key metrics
   - Overview cards (total, completed, pending, rate)
   - Alert section (overdue, due-soon)
   - Priority breakdown chart
   - Status breakdown chart
   - Category breakdown chart
   - Progress bars with percentages

5. **SettingsScreen**
   - Data management options
   - Export functionality
   - Clear all tasks with confirmation
   - About section with version info

#### Widgets (`presentation/widgets/`)

1. **TaskListItem**
   - Individual task card
   - Checkbox for completion
   - Title with strikethrough if completed
   - Description preview
   - Metadata display (category, priority, due date)
   - Color-coded status indicators
   - Popup menu for actions
   - Tap to edit

2. **FilterBottomSheet**
   - Modal for filtering and sorting
   - Search field
   - Category filter chips
   - Priority filter chips
   - Status filter chips
   - Sort options
   - Overdue toggle
   - Reset and Apply buttons

## Data Flow

### Task Creation
```
UI (AddEditTaskScreen)
  → Create TaskModel
  → Call allTasksProvider.notifier.addTask()
  → TasksNotifier adds task via repository
  → Repository calls HiveService to persist
  → UI updates with new task list
```

### Task Filtering
```
User sets filters (FilterBottomSheet)
  → Update taskFiltersProvider
  → FilteredTasksNotifier watches filters + tasks
  → Applies filters to task list
  → UI rebuilds with filtered tasks
```

### Task Deletion
```
User deletes task (TaskListItem)
  → Show confirmation dialog
  → Call allTasksProvider.notifier.deleteTask()
  → TasksNotifier removes task via repository
  → Repository calls HiveService to delete
  → UI updates automatically
  → Show success snackbar
```

## Database Design

### Hive Schema
- **Box Name**: 'tasks'
- **TypeId**: 0 (TaskModel)
- **Fields with TypeId**:
  - 0: id (String)
  - 1: title (String)
  - 2: description (String?)
  - 3: category (String?)
  - 4: tags (List<String>)
  - 5: priority (int)
  - 6: status (String)
  - 7: dueDate (DateTime?)
  - 8: createdAt (DateTime)
  - 9: updatedAt (DateTime)
  - 10: completedAt (DateTime?)
  - 11: hasReminder (bool)
  - 12: reminderTime (DateTime?)

### Indexing Strategy
- Primary key: id (string UUID)
- Quick lookups by id via Hive box
- Category filtering via repository filtering
- Tag filtering via list iteration

## State Management Strategy

### Provider Relationships
```
taskRepositoryProvider
├── allTasksProvider
│   ├── filteredTasksProvider
│   ├── taskStatisticsProvider
│   ├── categoriesProvider
│   └── tagsProvider
├── taskFiltersProvider
├── taskSortProvider
├── taskSearchProvider
├── selectedCategoryProvider
└── undoRedoProvider
```

### Reactive Updates
- Changes to `allTasksProvider` automatically update dependent providers
- `filteredTasksProvider` watches multiple sources and recomputes
- Statistics are recalculated on task changes
- UI automatically rebuilds on state changes

## Error Handling

### Current Implementation
- Try-catch blocks in task operations
- User feedback via SnackBar
- Confirmation dialogs for destructive actions
- Input validation before save

### Future Improvements
- Custom exception types
- Error state in Riverpod providers
- Retry mechanisms
- Error logging

## Performance Considerations

### Optimizations
1. Task list uses ListView with item reuse
2. Filtering done client-side (all data in memory)
3. Hive provides fast local access (O(1) key lookup)
4. Riverpod prevents unnecessary rebuilds
5. StateNotifier with immutable state

### Scalability
- Current architecture supports ~10,000 tasks efficiently
- For larger datasets, consider pagination
- Add indexes for category/priority filtering
- Implement virtual scrolling for huge lists

## Security

### Current Implementation
- All data stored locally (no external transmission)
- No encryption at rest
- No authentication

### Future Improvements
- Encrypt sensitive data in Hive
- Add user authentication
- Implement backup encryption
- Secure cloud sync

## Testing Strategy

### Unit Tests
- Repository CRUD operations
- Model serialization/deserialization
- Filter and sort logic
- Statistics calculations

### Widget Tests
- UI component rendering
- User interactions
- State updates
- Navigation

### Integration Tests
- Full app workflows
- Database persistence
- State management flow

## Deployment

### Build Variants
- **Debug**: Full debugging, verbose logging
- **Release**: Optimizations, minification, proguard

### Platform Specifics
- **Android**: Minimum SDK 21, Target SDK 34
- **iOS**: Minimum iOS 11.0
- **Web**: Flutter web with responsive design

## Future Architecture Improvements

1. **MVVM Pattern**: Add ViewModel layer for complex screens
2. **Repository Pattern Enhancement**: Add caching layer
3. **Dependency Injection**: Use GetIt or similar
4. **Custom State Management**: Consider BLoC for more complex flows
5. **API Integration**: Add remote data source layer
6. **Offline-First Sync**: Implement conflict resolution
7. **Performance Monitoring**: Add analytics and crash reporting
8. **Feature Flags**: Add feature toggles for gradual rollout

## Code Organization Principles

1. **Single Responsibility**: Each class has one reason to change
2. **Dependency Inversion**: Depend on abstractions, not concrete implementations
3. **Don't Repeat Yourself**: Reusable widgets and utilities
4. **Immutability**: State objects are immutable
5. **Naming Conventions**: Clear, descriptive names for all entities
6. **Modular Structure**: Independent features that can be tested in isolation
