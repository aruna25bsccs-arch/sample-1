import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/gesture_event.dart';

/// Offline-only persistence of settings, calibration, draft text and history.
class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _settingsKey = 'tapfree.settings.v1';
  static const _calibrationKey = 'tapfree.calibration.v1';
  static const _eventsKey = 'tapfree.events.v1';
  static const _draftKey = 'tapfree.draft.v1';
  static const _maxEvents = 40;

  static Future<SettingsRepository> open() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsRepository(prefs);
  }

  AppSettings loadSettings() {
    final raw = _prefs.getString(_settingsKey);
    if (raw == null || raw.isEmpty) return const AppSettings();
    try {
      return AppSettings.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map<String, dynamic>),
      );
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) =>
      _prefs.setString(_settingsKey, jsonEncode(settings.toJson()));

  CalibrationProfile? loadCalibration() {
    final raw = _prefs.getString(_calibrationKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return CalibrationProfile.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map<String, dynamic>),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCalibration(CalibrationProfile? profile) {
    if (profile == null) return _prefs.remove(_calibrationKey);
    return _prefs.setString(_calibrationKey, jsonEncode(profile.toJson()));
  }

  List<GestureEvent> loadEvents() {
    final raw = _prefs.getString(_eventsKey);
    if (raw == null || raw.isEmpty) return const <GestureEvent>[];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(GestureEvent.fromJson)
          .toList(growable: false);
    } catch (_) {
      return const <GestureEvent>[];
    }
  }

  Future<void> saveEvents(List<GestureEvent> events) => _prefs.setString(
        _eventsKey,
        jsonEncode(events.take(_maxEvents).map((e) => e.toJson()).toList()),
      );

  String loadDraft() => _prefs.getString(_draftKey) ?? '';

  Future<void> saveDraft(String draft) => _prefs.setString(_draftKey, draft);
}
