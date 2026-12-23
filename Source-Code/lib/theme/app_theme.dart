import 'package:material_ui/material_ui.dart';

/// Material 3 light and dark themes tuned for accessible hands-free use.
class AppTheme {
  static const Color seed = Color(0xFF0E7490);

  static ThemeData light({bool highContrast = false}) =>
      _build(Brightness.light, highContrast: highContrast);

  static ThemeData dark({bool highContrast = false}) =>
      _build(Brightness.dark, highContrast: highContrast);

  static ThemeData _build(Brightness brightness, {required bool highContrast}) {
    final base = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      contrastLevel: highContrast ? 1.0 : 0.0,
    );
    final border = highContrast ? base.outlineVariant : base.outline;
    final borderWidth = highContrast ? 2.0 : 1.0;

    return ThemeData(
      useMaterial3: true,
      colorScheme: base,
      visualDensity: VisualDensity.comfortable,
      scaffoldBackgroundColor: base.surface,
      focusColor: highContrast ? base.primary : base.primary.withValues(alpha: 0.4),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: base.surfaceContainerLow,
        indicatorColor: highContrast ? base.primaryContainer : base.secondaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: selected
                ? (highContrast ? base.onPrimaryContainer : base.onSecondaryContainer)
                : base.onSurfaceVariant,
          );
        }),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: base.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: border.withValues(alpha: highContrast ? 1.0 : 0.5),
            width: borderWidth,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          side: BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: base.primary,
        inactiveTrackColor: base.surfaceContainerHighest,
        thumbColor: base.primary,
        overlayColor: base.primary.withValues(alpha: highContrast ? 0.28 : 0.16),
        trackHeight: highContrast ? 8 : 4,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: base.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: border.withValues(alpha: highContrast ? 1.0 : 0.5),
            width: borderWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: base.primary, width: highContrast ? 3 : 2),
        ),
      ),
    );
  }
}
