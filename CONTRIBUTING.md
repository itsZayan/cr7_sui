# Contributing to Task Manager

## Development Setup

### Prerequisites
- Flutter SDK 3.10.0 or higher
- Dart SDK 3.0.0 or higher
- Android Studio or VS Code with Flutter extension
- Xcode (for iOS development on macOS)

### Local Development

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

4. Run tests:
```bash
flutter test
```

## Code Style Guidelines

### Dart/Flutter Standards
- Follow [Effective Dart](https://dart.dev/guides/language/effective-dart) guidelines
- Use `flutter analyze` to check code quality
- Format code with `dart format`
- Use `flutter pub run custom_lint` for advanced linting

### Naming Conventions
- Classes: `PascalCase` (e.g., `TaskListScreen`)
- Functions/variables: `camelCase` (e.g., `calculateStats()`)
- Constants: `camelCase` with const keyword
- Private members: prefix with `_` (e.g., `_taskBox`)
- Files: `snake_case.dart` (e.g., `task_list_screen.dart`)

### File Organization
```
lib/
├── data/
│   ├── local/        # Database services
│   ├── models/       # Data models
│   └── repositories/ # Data access layer
├── presentation/
│   ├── screens/      # Full-screen widgets
│   └── widgets/      # Reusable UI components
├── providers/        # State management
└── main.dart
```

### Import Organization
1. Dart imports
2. Flutter imports
3. Package imports
4. Relative imports

Example:
```dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/task_model.dart';
```

## Coding Patterns

### State Management with Riverpod
```dart
final taskNotifierProvider = StateNotifierProvider<TaskNotifier, TaskState>(
  (ref) => TaskNotifier(ref.watch(repositoryProvider)),
);

class TaskNotifier extends StateNotifier<TaskState> {
  final TaskRepository _repository;
  
  TaskNotifier(this._repository) : super(const TaskState());
  
  Future<void> doSomething() async {
    try {
      // Implementation
      state = state.copyWith(...);
    } catch (e) {
      // Error handling
    }
  }
}
```

### Widget Best Practices
```dart
class MyWidget extends ConsumerWidget {
  const MyWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(myProvider);
    
    return Column(
      children: [
        // Implementation
      ],
    );
  }
}
```

### Error Handling
```dart
try {
  await repository.operation();
} catch (e) {
  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e')),
    );
  }
}
```

## Testing Guidelines

### Unit Tests
- Test business logic thoroughly
- Mock external dependencies
- Test edge cases and error scenarios

### Widget Tests
- Test widget rendering
- Test user interactions
- Test state changes

### Test File Location
```
test/
├── data/
│   ├── models/
│   └── repositories/
├── providers/
└── presentation/
    ├── screens/
    └── widgets/
```

### Running Tests
```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/data/models/task_model_test.dart

# Run tests with coverage
flutter test --coverage
```

## Git Workflow

### Branch Naming
- Feature: `feature/short-description`
- Bug fix: `fix/short-description`
- Documentation: `docs/short-description`
- Performance: `perf/short-description`

### Commit Message Format
```
<type>(<scope>): <subject>

<body>

<footer>
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `chore`

Examples:
```
feat(task): add priority filtering
fix(ui): resolve overflow issue in task list
docs: update architecture documentation
refactor(providers): simplify state notifiers
```

### Pull Request Process
1. Create feature branch from main
2. Make changes following code guidelines
3. Write/update tests
4. Ensure `flutter analyze` passes
5. Format code with `dart format`
6. Create PR with clear description
7. Address review feedback
8. Merge when approved

## Performance Best Practices

### Memory Management
- Dispose of controllers and listeners
- Use `const` constructors when possible
- Implement `==` and `hashCode` for value equality

### Rendering Performance
- Use `const` widgets
- Implement `shouldRebuild` in Riverpod selectors
- Use `ListView.builder` for large lists
- Avoid rebuilds with proper state management

### Database Performance
- Use indexes for frequently queried fields
- Batch operations when possible
- Close resources properly

## Documentation

### Code Documentation
- Comment complex logic
- Use doc comments (`///`) for public APIs
- Include examples in doc comments

Example:
```dart
/// Creates a task with the given parameters.
/// 
/// Returns a [TaskModel] with generated ID and timestamps.
/// 
/// ```dart
/// final task = createTask(
///   title: 'My Task',
///   priority: 2,
/// );
/// ```
Future<TaskModel> createTask({
  required String title,
  int priority = 1,
}) async {
  // Implementation
}
```

### README Updates
- Update README.md for new features
- Document API changes
- Include usage examples

## Release Process

### Version Numbering
Follow [Semantic Versioning](https://semver.org/):
- MAJOR.MINOR.PATCH
- Example: 1.2.3

### Release Checklist
- [ ] Update version in pubspec.yaml
- [ ] Update CHANGELOG.md
- [ ] Update README if needed
- [ ] Run all tests
- [ ] Verify no warnings
- [ ] Tag release in git
- [ ] Build release APK/AAB for Android
- [ ] Build release app for iOS

## Common Development Tasks

### Add a New Feature
1. Create feature branch
2. Add model/data layer changes
3. Add repository methods
4. Add state management (providers/notifiers)
5. Add UI screens/widgets
6. Add tests
7. Update documentation
8. Create PR

### Add a New Screen
1. Create new file in `presentation/screens/`
2. Extend `ConsumerWidget` or `ConsumerStatefulWidget`
3. Add route to navigation
4. Add to `HomeScreen` if applicable
5. Create corresponding test file

### Modify Database Schema
1. Update TaskModel
2. Update task_model.g.dart if needed
3. Update repository methods
4. Add migration logic if needed
5. Update tests

## Troubleshooting

### Common Issues

**Issue**: "No package 'flutter' found"
```bash
flutter pub get
flutter clean
```

**Issue**: Hive adapter not found
```bash
flutter clean
flutter pub get
flutter pub run build_runner build
```

**Issue**: State not updating
- Check if Riverpod provider is being watched
- Verify state is immutable (copyWith pattern)
- Check for circular dependencies

**Issue**: Widget rendering issues
- Check constraints
- Verify layout widgets
- Use `flutter run -v` for detailed logs

## Getting Help

- Check ARCHITECTURE.md for design patterns
- Review existing implementations
- Check Flutter documentation
- Ask in pull request reviews

## Code Review Checklist

When reviewing code, ensure:
- [ ] Code follows style guidelines
- [ ] Logic is sound and efficient
- [ ] Error handling is adequate
- [ ] Tests are included
- [ ] Documentation is updated
- [ ] No console warnings/errors
- [ ] Performance implications considered
- [ ] Accessibility considerations met

## Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [Riverpod Documentation](https://riverpod.dev)
- [Hive Documentation](https://docs.hivedb.dev/)
- [Material Design 3](https://m3.material.io/)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)

## License

By contributing to this project, you agree that your contributions will be licensed under the same MIT License as the project.
