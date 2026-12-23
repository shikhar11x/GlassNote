import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

class GlassContainer extends StatelessWidget {
  const GlassContainer({super.key, required this.child});
  final Widget child;

  Widget _glow(Alignment at, Color color, Widget inner) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: at,
        radius: 1.1,
        colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0)],
      ),
    ),
    child: inner,
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: cs.surface.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(AppConstants.cornerRadius),
        border: Border.all(color: cs.onSurface.withValues(alpha: 0.10)),
      ),
      child: _glow(
        Alignment.topLeft,
        AppColors.purple,
        _glow(
          Alignment.bottomRight,
          AppColors.orange,
          Material(type: MaterialType.transparency, child: child),
        ),
      ),
    );
  }
}
