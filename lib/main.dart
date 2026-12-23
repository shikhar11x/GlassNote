import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/services/storage_service.dart';
import 'core/services/window_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  await storage.load();
  await WindowService.initialize(storage);
  runApp(GlassNoteApp(storage: storage));
}
