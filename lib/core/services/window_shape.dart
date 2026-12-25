import 'dart:ffi';

import 'package:ffi/ffi.dart';

final class _Rect extends Struct {
  @Int32()
  external int left, top, right, bottom;
}

final class _Point extends Struct {
  @Int32()
  external int x, y;
}

/// Cuts the window into a circle, or restores the normal rectangle.
abstract final class WindowShape {
  static final _user = DynamicLibrary.open('user32.dll');
  static final _find = _user.lookupFunction<
      IntPtr Function(Pointer<Utf16>, Pointer<Utf16>),
      int Function(Pointer<Utf16>, Pointer<Utf16>)>('FindWindowW');
  static final _windowRect = _user.lookupFunction<
      Int32 Function(IntPtr, Pointer<_Rect>),
      int Function(int, Pointer<_Rect>)>('GetWindowRect');
  static final _clientRect = _user.lookupFunction<
      Int32 Function(IntPtr, Pointer<_Rect>),
      int Function(int, Pointer<_Rect>)>('GetClientRect');
  static final _toScreen = _user.lookupFunction<
      Int32 Function(IntPtr, Pointer<_Point>),
      int Function(int, Pointer<_Point>)>('ClientToScreen');
  static final _setRegion = _user.lookupFunction<
      Int32 Function(IntPtr, IntPtr, Int32),
      int Function(int, int, int)>('SetWindowRgn');
  static final _ellipse = DynamicLibrary.open('gdi32.dll').lookupFunction<
      IntPtr Function(Int32, Int32, Int32, Int32),
      int Function(int, int, int, int)>('CreateEllipticRgn');

  static void apply({required bool round}) => using((arena) {
        final window = _find(
          'FLUTTER_RUNNER_WIN32_WINDOW'.toNativeUtf16(allocator: arena),
          'GlassNote'.toNativeUtf16(allocator: arena),
        );
        if (window == 0) return;
        if (!round) {
          _setRegion(window, 0, 1);
          return;
        }
        final outer = arena<_Rect>(), inner = arena<_Rect>();
        final origin = arena<_Point>();
        _windowRect(window, outer);
        _clientRect(window, inner);
        _toScreen(window, origin);
        // The circle covers only the drawing area, not the frame around it.
        final x = origin.ref.x - outer.ref.left;
        final y = origin.ref.y - outer.ref.top;
        _setRegion(
          window,
          _ellipse(
              x, y, x + inner.ref.right + 1, y + inner.ref.bottom + 1),
          1,
        );
      });
}