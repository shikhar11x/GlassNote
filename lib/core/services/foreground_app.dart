import 'dart:ffi';

import 'package:ffi/ffi.dart';

/// Name of the program whose window is currently in front.
abstract final class ForegroundApp {
  static final _user = DynamicLibrary.open('user32.dll');
  static final _kernel = DynamicLibrary.open('kernel32.dll');

  static final _window = _user
      .lookupFunction<IntPtr Function(), int Function()>('GetForegroundWindow');
  static final _processId = _user
      .lookupFunction<
        Uint32 Function(IntPtr, Pointer<Uint32>),
        int Function(int, Pointer<Uint32>)
      >('GetWindowThreadProcessId');
  static final _open = _kernel
      .lookupFunction<
        IntPtr Function(Uint32, Int32, Uint32),
        int Function(int, int, int)
      >('OpenProcess');
  static final _path = _kernel
      .lookupFunction<
        Int32 Function(IntPtr, Uint32, Pointer<Utf16>, Pointer<Uint32>),
        int Function(int, int, Pointer<Utf16>, Pointer<Uint32>)
      >('QueryFullProcessImageNameW');
  static final _close = _kernel
      .lookupFunction<Int32 Function(IntPtr), int Function(int)>('CloseHandle');

  static String? name() {
    final window = _window();
    if (window == 0) return null;
    return using((arena) {
      final id = arena<Uint32>();
      _processId(window, id);
      final process = _open(0x1000, 0, id.value); // limited query only
      if (process == 0) return null;
      try {
        final size = arena<Uint32>()..value = 1024;
        final buffer = arena<Uint16>(1024).cast<Utf16>();
        if (_path(process, 0, buffer, size) == 0) return null;
        final file = buffer.toDartString(length: size.value).split('\\').last;
        return file.replaceAll(RegExp(r'\.exe$', caseSensitive: false), '');
      } finally {
        _close(process);
      }
    });
  }
}
