# Quick Start Guide - Task Manager

Get up and running with the Task Manager app in minutes!

## Installation

### 1. Prerequisites
- **Flutter SDK**: 3.10.0 or higher ([Download](https://flutter.dev/docs/get-started/install))
- **Dart SDK**: 3.0.0 or higher (included with Flutter)
- **IDE**: VS Code, Android Studio, or IntelliJ IDEA
- **Device**: Physical device or emulator

### 2. Clone & Setup
```bash
# Clone the repository
git clone <repository-url>
cd task_manager

# Install dependencies
flutter pub get

# (Optional) Generate code
flutter pub run build_runner build
```

### 3. Run the App
```bash
# Run on connected device/emulator
flutter run

# Run in release mode (faster)
flutter run --release

# Run on specific device
flutter devices
flutter run -d <device_id>
```

## First Steps

### Creating Your First Task
1. Open the app
2. Tap the **+ (FAB)** button in the bottom-right
3. Fill in the task details:
   - **Title** (required): "Buy groceries"
   - **Priority**: Select Medium, High, or Critical
   - **Due Date**: Tap to pick a date
   - **Category**: E.g., "Shopping"
   - **Tags**: Add multiple tags like "groceries", "food"
   - **Reminder**: Toggle on and set time
4. Tap **Save**

### Managing Tasks
- **View Task**: Tap any task to open editor
- **Mark Complete**: Check the checkbox next to task
- **Delete Task**: Tap menu (⋮) → Delete
- **Filter**: Tap filter icon to filter by category, priority, status, etc.
- **Search**: Use search in filter sheet

### Exploring Screens

#### Tasks (First Tab)
- View all tasks
- Search and filter
- Quick complete/delete via menu
- Sort by various criteria

#### Statistics (Second Tab)
- Total task count
- Completion rate
- Overdue and due-soon alerts
- Breakdown by priority, status, category

#### Settings (Third Tab)
- Export data
- Clear all tasks
- App information

## Key Features in 60 Seconds

### Filtering
```
1. Open any screen with tasks
2. Tap filter icon (⊙)
3. Select filters:
   - Search by text
   - Category
   - Priority level
   - Status
4. Tap "Apply"
```

### Sorting
```
1. In filter sheet, select "Sort By":
   - Created Date (default)
   - Priority
   - Due Date
   - Title
   - Category
2. Tap "Apply"
```

### Priority Levels
- 🟢 **Low**: Can wait
- 🔵 **Medium**: Important but not urgent
- 🟡 **High**: Important and somewhat urgent
- 🔴 **Critical**: Urgent and important

### Task Status
- **Pending**: New task, not started
- **In Progress**: Currently working on it
- **Completed**: Done! ✓
- **Cancelled**: Not doing this anymore

## Common Tasks

### Complete a Task
```
1. Find task in list
2. Tap checkbox to mark complete
3. See strikethrough on completed task
```

### Set a Due Date
```
1. Create or edit task
2. Tap "Due Date" field
3. Pick date from calendar
4. Save task
```

### Add a Reminder
```
1. Create or edit task
2. Check "Enable Reminder"
3. Select reminder date/time
4. Save task
```

### View Statistics
```
1. Tap "Statistics" tab (chart icon)
2. See at a glance:
   - Total tasks count
   - Completion percentage
   - Overdue count
   - Priority breakdown
   - Status breakdown
```

### Filter by Category
```
1. Create tasks with categories (e.g., "Work", "Personal")
2. Tap filter icon
3. Select category
4. See only tasks in that category
```

## Tips & Tricks

### Pro Tips
1. **Use tags** for flexible organization beyond categories
2. **Set priorities** consistently for better sorting
3. **Use due dates** to stay on track
4. **Check statistics** regularly to monitor progress
5. **Archive completed tasks** by filtering to see only pending

### Keyboard Shortcuts (Mobile)
- **Swipe left** on task: Quick delete
- **Swipe right** on task: Mark complete
- **Long press**: Select multiple tasks

### Best Practices
✓ Keep titles short and descriptive
✓ Use categories for major grouping
✓ Use tags for cross-cutting concerns
✓ Set realistic due dates
✓ Review statistics weekly
✗ Don't mix urgent and non-urgent in categories
✗ Avoid creating too many categories (3-5 is ideal)

## Building for Mobile

### Build Android APK (Testing)
```bash
flutter build apk --release
# Output: build/app/outputs/apk/release/app-release.apk
```

### Build Android App Bundle (Publishing)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

### Build iOS App
```bash
flutter build ios --release
# Output: build/ios/iphoneos/Runner.app
```

### Deploy to Device
```bash
# Android
flutter install

# iOS (requires signing certificate)
flutter build ios --release
# Then open ios/Runner.xcworkspace in Xcode
```

## Troubleshooting

### App won't start
```bash
flutter clean
flutter pub get
flutter run
```

### Database issues
```bash
# Clear app data and try again
flutter run --purge-persistent-cache
```

### Hive errors
```bash
flutter pub run build_runner build
flutter clean
flutter run
```

### Slow performance
- Close other apps
- Use release build: `flutter run --release`
- Reduce number of tasks (>5000 tasks)

### Dark mode issues
- Go to Settings
- Restart the app
- Reinstall if problems persist

## What's Next?

### Learn More
- Read [README.md](README.md) for detailed documentation
- Check [ARCHITECTURE.md](ARCHITECTURE.md) for technical details
- Review [CONTRIBUTING.md](CONTRIBUTING.md) for development

### Contribute
- Found a bug? Create an issue
- Have a feature idea? Suggest it
- Want to code? See CONTRIBUTING.md

### Advanced Usage
- Export task data
- Set up categories for different projects
- Create task templates using categories
- Use tags for context-based filtering

## Keyboard Shortcuts Reference

| Action | Key/Gesture |
|--------|-------------|
| Go to Tasks | Tab navigation |
| Go to Statistics | Tab navigation |
| Go to Settings | Tab navigation |
| Add new task | Tap FAB (+) |
| Open filters | Tap filter icon |
| Edit task | Tap task item |
| Delete task | Tap menu, select Delete |
| Mark complete | Tap checkbox |
| Search | Type in search field |

## FAQ

**Q: Where is my data stored?**
A: All data is stored locally on your device using Hive database. Nothing is sent to the cloud.

**Q: Can I export my tasks?**
A: Yes! Go to Settings → Export Data (coming soon in v1.1).

**Q: How many tasks can I have?**
A: Theoretically unlimited, but performance is optimal with <10,000 tasks.

**Q: Is my data secure?**
A: Data is local to your device. For future cloud backup, use encryption.

**Q: Can I sync between devices?**
A: Currently no cloud sync. This is planned for v1.1.

**Q: How do I delete the app?**
A: Like any other app. Uninstall and all data is removed.

**Q: Can I backup my tasks?**
A: Use the export feature to create a backup file.

**Q: Is there a web version?**
A: Web deployment is possible but not currently published.

## Getting Help

- **Documentation**: Check [README.md](README.md)
- **Architecture**: See [ARCHITECTURE.md](ARCHITECTURE.md)
- **Development**: Read [CONTRIBUTING.md](CONTRIBUTING.md)
- **Issues**: Open an issue on GitHub

## Summary

You now know how to:
✓ Install and run the app
✓ Create and manage tasks
✓ Filter and search tasks
✓ View statistics
✓ Use all major features
✓ Build for mobile platforms

Enjoy using Task Manager! 📝✨
