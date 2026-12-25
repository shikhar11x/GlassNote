import 'package:material_ui/material_ui.dart';

import '../../../shared/widgets/page_body.dart';
import '../../../core/services/startup_service.dart';

class SystemSection extends StatefulWidget {
  const SystemSection({super.key});

  @override
  State<SystemSection> createState() => _SystemSectionState();
}

class _SystemSectionState extends State<SystemSection> {
  bool _startup = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final value = await StartupService.isEnabled();
    if (mounted) setState(() => _startup = value);
  }

  Future<void> _toggle(bool value) async {
    try {
      await StartupService.setEnabled(value);
    } catch (error) {
      debugPrint('Startup setting failed: $error');
    }
    await _refresh();
  }

  @override
  Widget build(BuildContext context) => SettingRow(
    'Start with Windows',
    Switch(value: _startup, onChanged: _toggle),
  );
}
