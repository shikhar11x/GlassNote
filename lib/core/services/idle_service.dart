import 'dart:ffi';

import 'package:ffi/ffi.dart';

final class _LastInputInfo extends Struct {
  @Uint32()
  external int size;
  @Uint32()
  external int time;
}

/// Asks Windows how long since the last keyboard or mouse input.
abstract final class IdleService {
  static final _lastInput = DynamicLibrary.open('user32.dll')
      .lookupFunction<
        Int32 Function(Pointer<_LastInputInfo>),
        int Function(Pointer<_LastInputInfo>)
      >('GetLastInputInfo');
  static final _tickCount = DynamicLibrary.open('kernel32.dll')
      .lookupFunction<Uint32 Function(), int Function()>('GetTickCount');

  static Duration idleTime() {
    final info = calloc<_LastInputInfo>();
    try {
      info.ref.size = sizeOf<_LastInputInfo>();
      if (_lastInput(info) == 0) return Duration.zero;
      return Duration(
        milliseconds: (_tickCount() - info.ref.time) & 0xFFFFFFFF,
      );
    } finally {
      calloc.free(info);
    }
  }
}
