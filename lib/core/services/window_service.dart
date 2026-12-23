import 'package:flutter_acrylic/flutter_acrylic.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../../features/settings/models/app_settings.dart';
import '../constants/app_constants.dart';
import 'storage_service.dart';

abstract final class WindowService {
  static late final StorageService _storage;
  static bool _hasTray = false;

  static Future<void> initialize(StorageService storage) async {
    _storage = storage;
    await Window.initialize();
    await windowManager.ensureInitialized();

    const options = WindowOptions(
      size: AppConstants.windowSize,
      minimumSize: AppConstants.minWindowSize,
      center: true,
      title: AppConstants.appName,
      backgroundColor: Colors.transparent,
      titleBarStyle: TitleBarStyle.hidden,
      windowButtonVisibility: false,
      alwaysOnTop: true,
    );

    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.setMaximizable(false);
      await _restoreBounds(storage.windowBounds);
      await _apply(storage.settings.value);
      storage.settings.addListener(() => _apply(storage.settings.value));
      final events = _Events();
      windowManager.addListener(events);
      await windowManager.setPreventClose(true);
      await _createTray(events);
      await show();
    });
  }

  static Future<void> _createTray(TrayListener listener) async {
    try {
      await trayManager.setIcon('assets/app_icon.ico');
      await trayManager.setToolTip(AppConstants.appName);
      await trayManager.setContextMenu(
        Menu(
          items: [
            MenuItem(key: 'show', label: 'Show GlassNote'),
            MenuItem(key: 'hide', label: 'Hide'),
            MenuItem.separator(),
            MenuItem(key: 'exit', label: 'Exit'),
          ],
        ),
      );
      trayManager.addListener(listener);
      _hasTray = true;
    } catch (error) {
      debugPrint('Tray unavailable: $error');
    }
  }

  static Future<void> show() async {
    if (await windowManager.isMinimized()) await windowManager.restore();
    await windowManager.show();
    await windowManager.focus();
  }

  static Future<void> hide() async {
    await _save();
    await windowManager.hide();
  }

  static Future<void> exit() async {
    try {
      await _save();
      if (_hasTray) await trayManager.destroy();
    } finally {
      await windowManager.destroy();
    }
  }

  static Future<void> _save() async {
    if (!await windowManager.isMinimized()) {
      _storage.saveWindow(await windowManager.getBounds());
    }
    await _storage.flush();
  }

  static Future<void> _restoreBounds(Rect? saved) async {
    if (saved == null) return;
    try {
      final header = Rect.fromLTWH(
        saved.left,
        saved.top,
        saved.width,
        AppConstants.headerHeight,
      );
      final displays = await screenRetriever.getAllDisplays();
      final reachable = displays.any((display) {
        final area =
            (display.visiblePosition ?? Offset.zero) &
            (display.visibleSize ?? display.size);
        final overlap = header.intersect(area);
        return overlap.width > 80 && overlap.height > 20;
      });
      if (reachable) await windowManager.setBounds(saved);
    } catch (error) {
      debugPrint('Could not restore window position: $error');
    }
  }

  static Future<void> _apply(AppSettings settings) async {
    try {
      await windowManager.setAlwaysOnTop(settings.alwaysOnTop);
      await Window.setEffect(
        effect: WindowEffect.acrylic,
        color: Color(settings.dark ? 0xCC101113 : 0xCCF3F4FA),
        dark: settings.dark,
      );
    } catch (error) {
      debugPrint('Could not apply window settings: $error');
    }
  }

  static Future<void> startDragging() => windowManager.startDragging();
  static Future<void> minimize() => windowManager.minimize();
  static Future<void> close() => windowManager.close();
}

class _Events with WindowListener, TrayListener {
  Future<void> _remember() async {
    if (await windowManager.isMinimized()) return;
    WindowService._storage.saveWindow(await windowManager.getBounds());
  }

  @override
  void onWindowMoved() => _remember();

  @override
  void onWindowResized() => _remember();

  @override
  void onWindowClose() =>
      WindowService._hasTray ? WindowService.hide() : WindowService.exit();

  @override
  void onTrayIconMouseDown() => WindowService.show();

  @override
  void onTrayIconRightMouseDown() => trayManager.popUpContextMenu();

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'show':
        WindowService.show();
      case 'hide':
        WindowService.hide();
      case 'exit':
        WindowService.exit();
    }
  }
}
