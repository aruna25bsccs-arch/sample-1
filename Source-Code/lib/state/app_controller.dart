import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import '../models/gesture_event.dart';
import '../models/tracking_frame.dart';
import '../services/camera_service.dart';
import '../services/cursor_controller.dart';
import '../services/face_tracker.dart';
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
    _tracker.setCalibration(_calibration);
  }

  final SettingsRepository _repository;
  final CameraService _cameraService = CameraService();
  final FaceTracker _tracker = FaceTracker();
  final CursorController _cursorController = CursorController();
  Timer? _demoTimer;
  final math.Random _random = math.Random();

  String? _hoveredTargetId;
  String? get hoveredTargetId => _hoveredTargetId;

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

  CameraController? get cameraController => _cameraService.controller;

  bool get isTracking =>
      _cameraStatus == CameraStatus.running || _cameraStatus == CameraStatus.demo;

  Future<void> initialize() async {
    // Platform camera/voice setup is attached in milestones M2 and M5.
    notifyListeners();
  }

  Future<void> startTracking() async {
    if (isTracking) return;
    setCameraStatus(CameraStatus.initializing, message: 'Starting front camera...');

    if (_settings.demoMode) {
      _startDemoMode();
      return;
    }

    final controller = await _cameraService.start(
      onImage: _handleCameraImage,
      onError: (message) {
        setCameraStatus(CameraStatus.error, message: message);
      },
    );

    if (controller == null) {
      if (_cameraStatus != CameraStatus.error) {
        setCameraStatus(
          CameraStatus.unavailable,
          message: 'No front camera found. Turn on Demo mode in Settings to simulate signals.',
        );
      }
      return;
    }

    setCameraStatus(CameraStatus.running, message: 'Tracking head movement and facial gestures.');
  }

  Future<void> stopTracking() async {
    _demoTimer?.cancel();
    _demoTimer = null;
    await _cameraService.pause();
    setCameraStatus(CameraStatus.idle, message: 'Tracking paused. Start again when you are ready.');
    _dwellProgress = 0;
    _lastGesture = GestureKind.neutral;
    notifyListeners();
  }

  Future<void> toggleTracking() async {
    if (isTracking) {
      await stopTracking();
    } else {
      await startTracking();
    }
  }

  Future<void> setDemoMode(bool enabled) async {
    updateSettings((s) => s.copyWith(demoMode: enabled));
    if (enabled) {
      await _cameraService.dispose();
      _startDemoMode();
    } else if (_cameraStatus == CameraStatus.demo) {
      await stopTracking();
    }
  }

  void _startDemoMode() {
    _demoTimer?.cancel();
    _demoTimer = Timer.periodic(const Duration(milliseconds: 120), (_) {
      final t = DateTime.now().millisecondsSinceEpoch / 900.0;
      final signal = FaceSignals(
        centroid: Offset(
          0.5 + math.sin(t) * 0.18,
          0.5 + math.cos(t * 0.8) * 0.12,
        ),
        blinkScore: (_random.nextDouble() > 0.93) ? 0.85 : 0.08,
        smileScore: 0.2 + (math.sin(t / 2) + 1) * 0.18,
        confidence: 0.92,
        timestamp: DateTime.now(),
        faceDetected: true,
      );
      _handleSignals(signal);
    });
    setCameraStatus(CameraStatus.demo, message: 'Demo mode: simulated face signals (no camera).');
  }

  void _handleCameraImage(CameraImage image) {
    try {
      final signals = _tracker.analyze(image, _settings);
      _handleSignals(signals);
    } catch (_) {
      // Ignore malformed frames; keep the stream alive.
    }
  }

  void _handleSignals(FaceSignals signals) {
    _faceSignals = signals;
    final gesture = _tracker.classify(signals, _settings);
    _lastGesture = gesture;

    if (signals.faceDetected) {
      final neutral = _calibration == null
          ? const Offset(0.5, 0.5)
          : Offset(_calibration!.neutralX, _calibration!.neutralY);
      final delta = signals.centroid - neutral;
      final dz = _settings.deadZone;
      final dx = delta.dx.abs() < dz ? 0.0 : delta.dx;
      final dy = delta.dy.abs() < dz ? 0.0 : delta.dy;
      _cursor = Offset(
        (_cursor.dx + dx * 0.045 * _settings.cursorSpeed * _settings.headSensitivity)
            .clamp(0.0, 1.0),
        (_cursor.dy + dy * 0.045 * _settings.cursorSpeed * _settings.headSensitivity)
            .clamp(0.0, 1.0),
      );
    }

    if (gesture == GestureKind.blink ||
        gesture == GestureKind.doubleBlink ||
        gesture == GestureKind.longBlink ||
        gesture == GestureKind.smile) {
      final action = actionForGesture(gesture) ?? TapfreeAction.tap;
      _applyAction(action, gesture: gesture, confidence: signals.confidence, source: 'camera');
    } else {
      notifyListeners();
    }
  }

  void performAction(TapfreeAction action, {String source = 'ui'}) {
    _applyAction(action, gesture: GestureKind.neutral, confidence: 1.0, source: source);
  }

  void _applyAction(
    TapfreeAction action, {
    required GestureKind gesture,
    required double confidence,
    required String source,
  }) {
    switch (action) {
      case TapfreeAction.scrollUp:
        _cursor = Offset(_cursor.dx, (_cursor.dy - 0.08).clamp(0.0, 1.0));
        break;
      case TapfreeAction.scrollDown:
        _cursor = Offset(_cursor.dx, (_cursor.dy + 0.08).clamp(0.0, 1.0));
        break;
      case TapfreeAction.back:
        if (_draft.isNotEmpty) {
          _draft = _draft.substring(0, _draft.length - 1);
          unawaited(_repository.saveDraft(_draft));
        }
        break;
      case TapfreeAction.pause:
        unawaited(stopTracking());
        break;
      case TapfreeAction.move:
      case TapfreeAction.tap:
      case TapfreeAction.doubleTap:
      case TapfreeAction.select:
      case TapfreeAction.type:
      case TapfreeAction.voice:
        break;
    }
    recordGestureEvent(gesture: gesture, action: action, confidence: confidence, source: source);
  }

  Future<void> calibrate() async {
    if (!_faceSignals.faceDetected) {
      setCameraStatus(
        _cameraStatus,
        message: 'Face not detected yet. Look at the camera, then calibrate.',
      );
      return;
    }
    final profile = _tracker.calibrate(_faceSignals);
    await saveCalibration(profile);
    setCameraStatus(_cameraStatus, message: 'Calibration saved. Neutral head position updated.');
  }

  /// Updates dwell progress for [targetId] (null when not over a target).
  /// When dwell completes, triggers [TapfreeAction.tap] and returns true.
  bool updateDwell(String? targetId) {
    final now = DateTime.now();
    final progress = _cursorController.dwellProgress(
      id: targetId,
      now: now,
      dwellMs: _settings.dwellMs,
    );
    final activated = _cursorController.shouldActivate(
      id: targetId,
      now: now,
      dwellMs: _settings.dwellMs,
    );
    final hoverChanged = _hoveredTargetId != targetId;
    final progressChanged = (progress - _dwellProgress).abs() >= 0.01;
    _hoveredTargetId = targetId;
    _dwellProgress = activated ? 0 : progress;
    if (activated) {
      _applyAction(TapfreeAction.tap, gesture: GestureKind.neutral, confidence: 1.0, source: 'dwell');
      return true;
    }
    if (hoverChanged || progressChanged) {
      notifyListeners();
    }
    return false;
  }

  void resetDwell() {
    _cursorController.reset();
    _hoveredTargetId = null;
    _dwellProgress = 0;
  }

  @override
  void dispose() {
    _demoTimer?.cancel();
    unawaited(_cameraService.dispose());
    super.dispose();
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
