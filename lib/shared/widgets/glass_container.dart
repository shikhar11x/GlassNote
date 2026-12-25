import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';

class GlassContainer extends StatelessWidget {
  const GlassContainer({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppConstants.cornerRadius),
        border: Border.all(color: cs.onSurface.withValues(alpha: 0.10)),
      ),
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}
