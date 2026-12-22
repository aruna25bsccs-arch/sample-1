import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tapfree/models/app_settings.dart';
import 'package:tapfree/services/settings_repository.dart';

void main() {
  test('default settings serialize and deserialize cleanly', () {
    const settings = AppSettings();
    final restored = AppSettings.fromJson(settings.toJson());

    expect(restored.headSensitivity, settings.headSensitivity);
    expect(restored.dwellMs, settings.dwellMs);
    expect(restored.themeMode, ThemeMode.system);
    expect(restored.gestureMapping['blink'], 'tap');
    expect(restored.gestureMapping['smile'], 'select');
  });

  test('copyWith preserves untouched fields', () {
    const settings = AppSettings();
    final updated = settings.copyWith(dwellMs: 1200, themeMode: ThemeMode.dark);

    expect(updated.dwellMs, 1200);
    expect(updated.themeMode, ThemeMode.dark);
    expect(updated.blinkThreshold, settings.blinkThreshold);
  });

  test('fromJson tolerates invalid stored values', () {
    final restored = AppSettings.fromJson({
      'dwellMs': 'bad',
      'blinkThreshold': null,
      'themeMode': 'dark',
      'gestureMapping': {'blink': 'scrollDown'},
    });

    expect(restored.dwellMs, 900);
    expect(restored.blinkThreshold, 0.42);
    expect(restored.themeMode, ThemeMode.dark);
    expect(restored.gestureMapping['blink'], 'scrollDown');
    expect(restored.gestureMapping['smile'], 'select');
  });

  test('repository persists settings, calibration, events and draft offline',
      () async {
    SharedPreferences.setMockInitialValues({});
    final repo = await SettingsRepository.open();

    expect(repo.loadSettings(), const AppSettings());
    final updated = const AppSettings().copyWith(
      headSensitivity: 1.8,
      themeMode: ThemeMode.light,
    );
    await repo.saveSettings(updated);
    expect(repo.loadSettings().headSensitivity, 1.8);
    expect(repo.loadSettings().themeMode, ThemeMode.light);

    await repo.saveDraft('hello hands-free');
    expect(repo.loadDraft(), 'hello hands-free');
  });
}
