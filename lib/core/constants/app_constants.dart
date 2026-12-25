import 'dart:ui';

abstract final class AppConstants {
  static const appName = 'GlassNote';
  static const windowSize = Size(1100, 720);
  static const minWindowSize = Size(320, 360);
  static const cornerRadius = 8.0; // matches Windows 11 window corners
  static const headerHeight = 48.0;
  static const spacing = 12.0;
  static const noteColors = {
    'Yellow': 0xFF242A42,
    'Lavender': 0xFF46306B,
    'Blue': 0xFF1F3F73,
    'Mint': 0xFF164E57,
    'Pink': 0xFF5A2A4A,
    'Cream': 0xFF33353B,
  };
}
