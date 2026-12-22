import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import '../models/gesture_event.dart';
import '../models/tracking_frame.dart';
import '../services/settings_repository.dart';

enum CameraStatus {
  idle,
  initializing,
  running,
  denied,
  unavailable,
  demo,
  error,
}

extension CameraStatusLabel on CameraStatus {
  String get label {
    switch (this) {
      case CameraStatus.idle:
        return 'Not started';
      case CameraStatus.initializing:
        return 'Starting camera';
      case CameraStatus.running:
        return 'Tracking active';
      case CameraStatus.denied:
        return 'Camera permission denied';
      case CameraStatus.unavailable:
        return 'No front camera found';
      case CameraStatus.demo:
        return 'Demo mode (simulated)';
      case CameraStatus.error:
        return 'Camera error';
    }
  }
}

/// Single source of truth for settings, tracking state, cursor and history.
class AppController extends ChangeNotifier {
  AppController(this._repository) {
    _settings = _repository.loadSettings();
    _calibration = _repository.loadCalibration();
    _events = _repository.loadEvents();
    _draft = _repository.loadDraft();
  }

  final SettingsRepository _repository;

  late AppSettings _settings;
  CalibrationProfile? _calibration;
  late List<GestureEvent> _events;
  late String _draft;
  int _tabIndex = 0;

  CameraStatus _cameraStatus = CameraStatus.idle;
  String _cameraMessage = 'Start tracking to use the front camera.';
  FaceSignals _faceSignals = FaceSignals.empty;
  Offset _cursor = const Offset(0.5, 0.5);
  double _dwellProgress = 0;
  GestureKind _lastGesture = GestureKind.neutral;
  String? _lastVoiceCommand;
  bool _voiceListening = false;

  AppSettings get settings => _settings;
  CalibrationProfile? get calibration => _calibration;
  List<GestureEvent> get events => List.unmodifiable(_events);
  String get draft => _draft;
  int get tabIndex => _tabIndex;
  CameraStatus get cameraStatus => _cameraStatus;
  String get cameraMessage => _cameraMessage;
  FaceSignals get faceSignals => _faceSignals;
  Offset get cursor => _cursor;
  double get dwellProgress => _dwellProgress;
  GestureKind get lastGesture => _lastGesture;
  String? get lastVoiceCommand => _lastVoiceCommand;
  bool get voiceListening => _voiceListening;

  bool get isTracking =>
      _cameraStatus == CameraStatus.running || _cameraStatus == CameraStatus.demo;

  Future<void> initialize() async {
    // Platform camera/voice setup is attached in milestones M2 and M5.
    notifyListeners();
  }

  void setTab(int index) {
    if (index == _tabIndex || index < 0 || index > 4) return;
    _tabIndex = index;
    notifyListeners();
  }

  void updateSettings(AppSettings Function(AppSettings) update) {
    _settings = update(_settings);
    unawaited(_repository.saveSettings(_settings));
    notifyListeners();
  }

  void setCameraStatus(CameraStatus status, {String? message}) {
    _cameraStatus = status;
    _cameraMessage = message ?? status.label;
    notifyListeners();
  }

  void setFaceSignals(FaceSignals signals) {
    _faceSignals = signals;
    notifyListeners();
  }

  void setCursor(Offset cursor) {
    _cursor = Offset(
      cursor.dx.clamp(0.0, 1.0),
      cursor.dy.clamp(0.0, 1.0),
    );
    notifyListeners();
  }

  void setDwellProgress(double progress) {
    final clamped = progress.clamp(0.0, 1.0);
    if ((clamped - _dwellProgress).abs() < 0.01) return;
    _dwellProgress = clamped;
    notifyListeners();
  }

  void setLastGesture(GestureKind gesture) {
    _lastGesture = gesture;
    notifyListeners();
  }

  void setVoiceListening(bool listening) {
    _voiceListening = listening;
    notifyListeners();
  }

  void setLastVoiceCommand(String? command) {
    _lastVoiceCommand = command;
    notifyListeners();
  }

  void setDraft(String value) {
    _draft = value;
    unawaited(_repository.saveDraft(value));
    notifyListeners();
  }

  Future<void> saveCalibration(CalibrationProfile profile) async {
    _calibration = profile;
    await _repository.saveCalibration(profile);
    notifyListeners();
  }

  TapfreeAction? actionForGesture(GestureKind gesture) {
    final name = _settings.gestureMapping[gesture.name];
    return ActionLabel.fromName(name);
  }

  void recordGestureEvent({
    required GestureKind gesture,
    required TapfreeAction action,
    double confidence = 1,
    String source = 'camera',
  }) {
    final event = GestureEvent(
      gesture: gesture,
      action: action,
      confidence: confidence,
      timestamp: DateTime.now(),
      source: source,
    );
    _events = [event, ..._events].take(40).toList();
    unawaited(_repository.saveEvents(_events));
    notifyListeners();
  }

  Future<void> clearEvents() async {
    _events = const <GestureEvent>[];
    await _repository.saveEvents(_events);
    notifyListeners();
  }
}
