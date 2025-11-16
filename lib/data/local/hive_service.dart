import 'package:hive/hive.dart';
import '../models/task_model.dart';

class HiveService {
  static const String boxName = 'tasks';
  static late Box<TaskModel> _taskBox;

  static Future<void> initialize() async {
    try {
      Hive.registerAdapter(TaskModelAdapter());
      _taskBox = await Hive.openBox<TaskModel>(boxName);
    } catch (e) {
      print('Error initializing Hive: $e');
      rethrow;
    }
  }

  static Box<TaskModel> get taskBox => _taskBox;

  static Future<void> closeBox() async {
    await _taskBox.close();
  }

  static Future<void> clearAll() async {
    await _taskBox.clear();
  }
}
