import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const navy = Color(0xFF0E0F13);
  static const purple = Color(0xFF8B5CF6);
  static const blue = Color(0xFF4F7DFF);
  static const cyan = Color(0xFF67E8F9);
  static const text = Color(0xFFF4F5F7);
  static const muted = Color(0xFF9A9EAB);
  static const orange = Color(0xFFFF7A2F);
  static const green = Color(0xFF5EE6A0);
}

abstract final class AppTheme {
  static ThemeData of(bool dark) {
    final cs =
        ColorScheme.fromSeed(
          seedColor: AppColors.green,
          brightness: dark ? Brightness.dark : Brightness.light,
        ).copyWith(
          primary: dark ? AppColors.green : const Color(0xFF0F7B4C),
          secondary: AppColors.orange,
          surface: dark ? AppColors.navy : const Color(0xFFF5F6F9),
          surfaceContainerHigh: dark ? const Color(0xFF1A1C22) : Colors.white,
        );
    final soft = cs.onSurface.withValues(alpha: 0.06);
    final line = cs.onSurface.withValues(alpha: 0.10);
    RoundedRectangleBorder round(double r) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));
    final button = ButtonStyle(
      shape: WidgetStatePropertyAll(round(12)),
      minimumSize: const WidgetStatePropertyAll(Size(88, 40)),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: cs,
      fontFamily: 'Segoe UI Variable Text',
      fontFamilyFallback: const ['Segoe UI'],
      scaffoldBackgroundColor: Colors.transparent,
      dividerColor: Colors.transparent,
      filledButtonTheme: FilledButtonThemeData(style: button),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: button.copyWith(
          side: WidgetStatePropertyAll(BorderSide(color: line)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(style: button),
      segmentedButtonTheme: SegmentedButtonThemeData(style: button),
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        side: BorderSide(color: line),
        backgroundColor: soft,
        selectedColor: cs.primary.withValues(alpha: 0.22),
        showCheckmark: false,
      ),
      listTileTheme: ListTileThemeData(
        shape: round(14),
        tileColor: cs.onSurface.withValues(alpha: 0.04),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: soft,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      checkboxTheme: CheckboxThemeData(shape: round(6)),
      dialogTheme: DialogThemeData(
        shape: round(22),
        backgroundColor: cs.surfaceContainerHigh,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: round(14),
      ),
      tooltipTheme: const TooltipThemeData(
        waitDuration: Duration(milliseconds: 500),
      ),
    );
  }
}
