import 'package:material_ui/material_ui.dart';

abstract final class AppColors {
  static const navy = Color(0xFF1B1B1B);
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
          seedColor: const Color(0xFFF2C14E),
          brightness: dark ? Brightness.dark : Brightness.light,
        ).copyWith(
          primary: dark ? const Color(0xFFF2C14E) : const Color(0xFF7A5700),
          onPrimary: dark ? Colors.black : Colors.white,
          onSurface: dark ? const Color(0xFFF2F2F2) : const Color(0xFF1C1C1C),
          secondaryContainer: dark
              ? const Color(0xFF4A4A4A)
              : const Color(0xFFE2E2E2),
          onSecondaryContainer: dark
              ? const Color(0xFFF2F2F2)
              : const Color(0xFF1C1C1C),
          surface: dark ? AppColors.navy : const Color(0xFFEDEDED),
          surfaceContainer: dark ? const Color(0xFF262626) : Colors.white,
          surfaceContainerHigh: dark
              ? const Color(0xFF2E2E2E)
              : const Color(0xFFF7F7F7),
          onSurfaceVariant: dark
              ? const Color(0xFFA3A3A3)
              : const Color(0xFF606060),
          outlineVariant: dark
              ? const Color(0xFF3D3D3D)
              : const Color(0xFFDDDDDD),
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
      listTileTheme: ListTileThemeData(shape: round(14)),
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
