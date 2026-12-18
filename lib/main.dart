import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'controllers/todo_controller.dart';
import 'data/todo_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final controller = TodoController(
    SharedPreferencesTodoRepository(preferences),
  );
  await controller.load();
  runApp(TodoApp(controller: controller));
}
