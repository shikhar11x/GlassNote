class AppSettings {
  const AppSettings({
    this.dark = true,
    this.noteColor = 0xFF242A42,
    this.noteWidth = 220,
    this.alwaysOnTop = true,
    this.saveDelayMs = 500,
    this.clock24h = false,
    this.clockSeconds = true,
    this.clockStyle = 0,
    this.focusMin = 25,
    this.shortMin = 5,
    this.longMin = 15,
    this.goalMin = 120,
  });

  final bool dark, alwaysOnTop, clock24h, clockSeconds;
  final int noteColor,
      saveDelayMs,
      clockStyle,
      focusMin,
      shortMin,
      longMin,
      goalMin;
  final double noteWidth;

  double get noteHeight => noteWidth - 30;

  AppSettings copyWith({
    bool? dark,
    bool? alwaysOnTop,
    bool? clock24h,
    bool? clockSeconds,
    int? noteColor,
    int? saveDelayMs,
    int? clockStyle,
    int? focusMin,
    int? shortMin,
    int? longMin,
    int? goalMin,
    double? noteWidth,
  }) => AppSettings(
    dark: dark ?? this.dark,
    alwaysOnTop: alwaysOnTop ?? this.alwaysOnTop,
    clock24h: clock24h ?? this.clock24h,
    clockSeconds: clockSeconds ?? this.clockSeconds,
    noteColor: noteColor ?? this.noteColor,
    saveDelayMs: saveDelayMs ?? this.saveDelayMs,
    clockStyle: clockStyle ?? this.clockStyle,
    focusMin: focusMin ?? this.focusMin,
    shortMin: shortMin ?? this.shortMin,
    longMin: longMin ?? this.longMin,
    goalMin: goalMin ?? this.goalMin,
    noteWidth: noteWidth ?? this.noteWidth,
  );

  Map<String, dynamic> toJson() => {
    'dark': dark,
    'alwaysOnTop': alwaysOnTop,
    'clock24h': clock24h,
    'clockSeconds': clockSeconds,
    'noteColor': noteColor,
    'saveDelayMs': saveDelayMs,
    'clockStyle': clockStyle,
    'focusMin': focusMin,
    'shortMin': shortMin,
    'longMin': longMin,
    'goalMin': goalMin,
    'noteWidth': noteWidth,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    dark: json['dark'] as bool? ?? true,
    alwaysOnTop: json['alwaysOnTop'] as bool? ?? true,
    clock24h: json['clock24h'] as bool? ?? false,
    clockSeconds: json['clockSeconds'] as bool? ?? true,
    noteColor: json['noteColor'] as int? ?? 0xFF242A42,
    saveDelayMs: json['saveDelayMs'] as int? ?? 500,
    clockStyle: json['clockStyle'] as int? ?? 0,
    focusMin: json['focusMin'] as int? ?? 25,
    shortMin: json['shortMin'] as int? ?? 5,
    longMin: json['longMin'] as int? ?? 15,
    goalMin: json['goalMin'] as int? ?? 120,
    noteWidth: (json['noteWidth'] as num?)?.toDouble() ?? 220,
  );
}
