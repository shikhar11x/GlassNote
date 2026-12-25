import 'package:flutter_acrylic/flutter_acrylic.dart';
import 'package:material_ui/material_ui.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../../features/settings/models/app_settings.dart';
import '../constants/app_constants.dart';
import 'storage_service.dart';
import 'window_shape.dart';

abstract final class WindowService {
  static const _miniSize = Size(340, 340);

  static final mini = ValueNotifier(false);
  static late final StorageService _storage;
  static bool _hasTray = false;

  static Future<void> initialize(StorageService storage) async {
    _storage = storage;
    mini.value = storage.mini['on'] as bool? ?? false;
    await Window.initialize();
    await windowManager.ensureInitialized();

    const options = WindowOptions(
      size: AppConstants.windowSize,
      center: true,
      title: AppConstants.appName,
      backgroundColor: Colors.transparent,
      titleBarStyle: TitleBarStyle.hidden,
      windowButtonVisibility: false,
    );

    await windowManager.waitUntilReadyToShow(options, () async {
      await windowManager.setMaximizable(false);
      if (mini.value) {
        await _shape();
        await windowManager.setMinimumSize(_miniSize);
        final saved = _miniBounds;
        if (saved != null && await _reachable(saved)) {
          await windowManager.setBounds(saved.topLeft & _miniSize);
        } else {
          await windowManager.setSize(_miniSize);
        }
      } else {
        await windowManager.setMinimumSize(AppConstants.minWindowSize);
        final saved = storage.windowBounds;
        if (saved != null && await _reachable(saved)) {
          await windowManager.setBounds(saved);
        }
      }
      await _apply(storage.settings.value);
      storage.settings.addListener(() => _apply(storage.settings.value));
      final events = _Events();
      windowManager.addListener(events);
      await windowManager.setPreventClose(true);
      await _createTray(events);
      await show();
    });
  }

  static Rect? get _miniBounds {
    final b = (_storage.mini['bounds'] as List?)?.cast<num>();
    if (b == null) return null;
    return Rect.fromLTWH(
      b[0].toDouble(),
      b[1].toDouble(),
      b[2].toDouble(),
      b[3].toDouble(),
    );
  }

  static Future<void> toggleMini() async {
    if (await windowManager.isMinimized()) return;
    await _remember();
    final current = await windowManager.getBounds();
    mini.value = !mini.value;
    _storage.mini['on'] = mini.value;
    _storage.saveMini(_storage.mini);

    if (mini.value) {
      await _shape();
      await windowManager.setMinimumSize(_miniSize);
      var position = _miniBounds?.topLeft;
      if (position == null || !await _reachable(position & _miniSize)) {
        position = Offset(current.right - _miniSize.width, current.top);
      }
      await windowManager.setBounds(position & _miniSize);
    } else {
      await _shape();
      final full = _storage.windowBounds;
      if (full != null && await _reachable(full)) {
        await windowManager.setBounds(full);
      } else {
        await windowManager.setSize(AppConstants.windowSize);
        await windowManager.center();
      }
      await windowManager.setMinimumSize(AppConstants.minWindowSize);
    }
    await _apply(_storage.settings.value);
  }

  static Future<void> _shape() async {
    if (mini.value) {
      await windowManager.setAsFrameless();
      await windowManager.setHasShadow(false);
      await windowManager.setResizable(false);
    } else {
      await windowManager.setHasShadow(true);
      await windowManager.setTitleBarStyle(
        TitleBarStyle.hidden,
        windowButtonVisibility: false,
      );
      await windowManager.setResizable(true);
    }
  }

  // The widget and the dashboard remember separate positions.
  static Future<void> _remember() async {
    if (await windowManager.isMinimized()) return;
    final r = await windowManager.getBounds();
    if (mini.value) {
      _storage.mini['bounds'] = [r.left, r.top, r.width, r.height];
      _storage.saveMini(_storage.mini);
    } else {
      _storage.saveWindow(r);
    }
  }

  static Future<bool> _reachable(Rect saved) async {
    try {
      final header = Rect.fromLTWH(
        saved.left,
        saved.top,
        saved.width,
        AppConstants.headerHeight,
      );
      final displays = await screenRetriever.getAllDisplays();
      return displays.any((display) {
        final area =
            (display.visiblePosition ?? Offset.zero) &
            (display.visibleSize ?? display.size);
        final overlap = header.intersect(area);
        return overlap.width > 80 && overlap.height > 20;
      });
    } catch (error) {
      debugPrint('Could not check screens: $error');
      return false;
    }
  }

  static Future<void> _apply(AppSettings settings) async {
    try {
      // Only the small widget floats above other apps.
      await windowManager.setAlwaysOnTop(mini.value && settings.alwaysOnTop);
      await Window.setEffect(
        effect: mini.value ? WindowEffect.transparent : WindowEffect.acrylic,
        color: mini.value
            ? Colors.transparent
            : Color(settings.dark ? 0xCC101113 : 0xCCF3F4FA),
        dark: settings.dark,
      );
    } catch (error) {
      debugPrint('Could not apply window settings: $error');
    }
    WindowShape.apply(round: mini.value);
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
    WindowShape.apply(round: mini.value);
  }

  static Future<void> hide() async {
    await _remember();
    await _storage.flush();
    await windowManager.hide();
  }

  static Future<void> exit() async {
    try {
      await _remember();
      await _storage.flush();
      if (_hasTray) await trayManager.destroy();
    } finally {
      await windowManager.destroy();
    }
  }

  static Future<void> startDragging() => windowManager.startDragging();
  static Future<void> minimize() => windowManager.minimize();
  static Future<void> close() => windowManager.close();
}

class _Events with WindowListener, TrayListener {
  @override
  void onWindowMoved() {
    WindowShape.apply(round: WindowService.mini.value);
    WindowService._remember();
  }

  @override
  void onWindowResized() => WindowService._remember();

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
