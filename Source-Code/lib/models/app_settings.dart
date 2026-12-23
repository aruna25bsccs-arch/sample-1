import 'package:material_ui/material_ui.dart';

/// Offline-first user preferences for hands-free control.
@immutable
class AppSettings {
  const AppSettings({
    this.headSensitivity = 1.0,
    this.cursorSpeed = 1.0,
    this.smoothing = 0.35,
    this.blinkThreshold = 0.42,
    this.smileThreshold = 0.55,
    this.dwellMs = 900,
    this.scrollStep = 120.0,
    this.deadZone = 0.06,
    this.voiceBackupEnabled = true,
    this.demoMode = false,
    this.themeMode = ThemeMode.system,
    this.highContrast = false,
    this.gestureMapping = const {
      'blink': 'tap',
      'doubleBlink': 'doubleTap',
      'smile': 'select',
      'longBlink': 'back',
    },
  });

  /// Gain applied to head displacement before moving the cursor.
  final double headSensitivity;

  /// Multiplier for cursor velocity.
  final double cursorSpeed;

  /// Exponential smoothing factor (0 = raw, 1 = very smooth).
  final double smoothing;

  /// Normalized eye-closure score required for a blink.
  final double blinkThreshold;

  /// Normalized mouth-width score required for a smile.
  final double smileThreshold;

  /// Milliseconds the cursor must dwell on a target to activate it.
  final int dwellMs;

  /// Pixels scrolled per head-up / head-down gesture.
  final double scrollStep;

  /// Normalized head displacement ignored around the neutral point.
  final double deadZone;

  /// Enables the voice command backup mode.
  final bool voiceBackupEnabled;

  /// Uses simulated face signals when no front camera is available.
  final bool demoMode;

  /// Light, dark, or system theme.
  final ThemeMode themeMode;

  /// Increases borders and contrast for low-vision users.
  final bool highContrast;

  /// Maps gesture names to action names.
  final Map<String, String> gestureMapping;

  AppSettings copyWith({
    double? headSensitivity,
    double? cursorSpeed,
    double? smoothing,
    double? blinkThreshold,
    double? smileThreshold,
    int? dwellMs,
    double? scrollStep,
    double? deadZone,
    bool? voiceBackupEnabled,
    bool? demoMode,
    ThemeMode? themeMode,
    bool? highContrast,
    Map<String, String>? gestureMapping,
  }) {
    return AppSettings(
      headSensitivity: headSensitivity ?? this.headSensitivity,
      cursorSpeed: cursorSpeed ?? this.cursorSpeed,
      smoothing: smoothing ?? this.smoothing,
      blinkThreshold: blinkThreshold ?? this.blinkThreshold,
      smileThreshold: smileThreshold ?? this.smileThreshold,
      dwellMs: dwellMs ?? this.dwellMs,
      scrollStep: scrollStep ?? this.scrollStep,
      deadZone: deadZone ?? this.deadZone,
      voiceBackupEnabled: voiceBackupEnabled ?? this.voiceBackupEnabled,
      demoMode: demoMode ?? this.demoMode,
      themeMode: themeMode ?? this.themeMode,
      highContrast: highContrast ?? this.highContrast,
      gestureMapping: gestureMapping ?? this.gestureMapping,
    );
  }

  Map<String, dynamic> toJson() => {
        'headSensitivity': headSensitivity,
        'cursorSpeed': cursorSpeed,
        'smoothing': smoothing,
        'blinkThreshold': blinkThreshold,
        'smileThreshold': smileThreshold,
        'dwellMs': dwellMs,
        'scrollStep': scrollStep,
        'deadZone': deadZone,
        'voiceBackupEnabled': voiceBackupEnabled,
        'demoMode': demoMode,
        'themeMode': themeMode.name,
        'highContrast': highContrast,
        'gestureMapping': gestureMapping,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final rawMap = json['gestureMapping'];
    final mapped = <String, String>{
      ...defaultGestureMapping,
      if (rawMap is Map)
        for (final entry in rawMap.entries)
          if (entry.key is String && entry.value is String)
            entry.key as String: entry.value as String,
    };
    return AppSettings(
      headSensitivity: _asDouble(json['headSensitivity'], 1.0),
      cursorSpeed: _asDouble(json['cursorSpeed'], 1.0),
      smoothing: _asDouble(json['smoothing'], 0.35),
      blinkThreshold: _asDouble(json['blinkThreshold'], 0.42),
      smileThreshold: _asDouble(json['smileThreshold'], 0.55),
      dwellMs: _asInt(json['dwellMs'], 900),
      scrollStep: _asDouble(json['scrollStep'], 120.0),
      deadZone: _asDouble(json['deadZone'], 0.06),
      voiceBackupEnabled: _asBool(json['voiceBackupEnabled'], true),
      demoMode: _asBool(json['demoMode'], false),
      themeMode: themeModeFromName(json['themeMode'] as String?),
      highContrast: _asBool(json['highContrast'], false),
      gestureMapping: mapped,
    );
  }

  static const Map<String, String> defaultGestureMapping = {
    'blink': 'tap',
    'doubleBlink': 'doubleTap',
    'smile': 'select',
    'longBlink': 'back',
  };

  static double _asDouble(Object? value, double fallback) =>
      value is num ? value.toDouble().clamp(0.0, 10000.0) : fallback;

  static int _asInt(Object? value, int fallback) =>
      value is num ? value.round().clamp(100, 5000) : fallback;

  static bool _asBool(Object? value, bool fallback) =>
      value is bool ? value : fallback;
}

ThemeMode themeModeFromName(String? name) {
  switch (name) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    case 'system':
    default:
      return ThemeMode.system;
  }
}

/// Neutral head pose captured during calibration.
@immutable
class CalibrationProfile {
  const CalibrationProfile({
    required this.neutralX,
    required this.neutralY,
    required this.baselineBlink,
    required this.baselineSmile,
    required this.calibratedAt,
  });

  final double neutralX;
  final double neutralY;
  final double baselineBlink;
  final double baselineSmile;
  final DateTime calibratedAt;

  Map<String, dynamic> toJson() => {
        'neutralX': neutralX,
        'neutralY': neutralY,
        'baselineBlink': baselineBlink,
        'baselineSmile': baselineSmile,
        'calibratedAt': calibratedAt.toIso8601String(),
      };

  factory CalibrationProfile.fromJson(Map<String, dynamic> json) {
    return CalibrationProfile(
      neutralX: (json['neutralX'] as num?)?.toDouble() ?? 0.5,
      neutralY: (json['neutralY'] as num?)?.toDouble() ?? 0.5,
      baselineBlink: (json['baselineBlink'] as num?)?.toDouble() ?? 0.0,
      baselineSmile: (json['baselineSmile'] as num?)?.toDouble() ?? 0.0,
      calibratedAt: DateTime.tryParse(
              (json['calibratedAt'] as String?) ?? '') ??
          DateTime.now(),
    );
  }
}
