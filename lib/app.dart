import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/services/storage_service.dart';
import 'core/services/window_service.dart';
import 'core/theme/app_theme.dart';
import 'features/notes/screens/desktop_notes_screen.dart';

class GlassNoteApp extends StatelessWidget {
  const GlassNoteApp({super.key, required this.storage});

  final StorageService storage;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: storage.settings,
      builder: (context, settings, _) => MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.of(settings.dark),
        builder: (context, child) => ValueListenableBuilder(
          valueListenable: WindowService.mini,
          child: child,
          builder: (context, mini, child) => ClipRRect(
            borderRadius: BorderRadius.circular(mini ? 170 : 0),
            child: child,
          ),
        ),
        home: DesktopNotesScreen(storage: storage),
      ),
    );
  }
}
