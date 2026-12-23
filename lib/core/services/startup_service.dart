import 'dart:io';

/// Uses the current user's "Run" registry key, so no admin rights are needed.
abstract final class StartupService {
  static const _key = r'HKCU\Software\Microsoft\Windows\CurrentVersion\Run';
  static const _name = 'GlassNote';

  static Future<bool> isEnabled() async {
    final result = await Process.run('reg', ['query', _key, '/v', _name]);
    return result.exitCode == 0;
  }

  static Future<void> setEnabled(bool value) async {
    if (!value && !await isEnabled()) return;
    final result = await Process.run('reg', [
      if (value) ...[
        'add',
        _key,
        '/v',
        _name,
        '/t',
        'REG_SZ',
        '/d',
        '"${Platform.resolvedExecutable}"',
        '/f',
      ] else ...[
        'delete',
        _key,
        '/v',
        _name,
        '/f',
      ],
    ]);
    if (result.exitCode != 0) throw Exception(result.stderr);
  }
}
