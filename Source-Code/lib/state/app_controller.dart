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
import '../services/keyboard_controller.dart';
import '../services/settings_repository.dart';
import '../services/voice_command_parser.dart';
import '../services/voice_service.dart';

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
  AppController(this._repository, {VoiceService? voiceService})
      : _voiceService = voiceService ?? VoiceService() {
    _settings = _repository.loadSettings();
    _calibration = _repository.loadCalibration();
    _events = _repository.loadEvents();
    _draft = _repository.loadDraft();
    _tracker.setCalibration(_calibration);
    _voiceService.onCommand = handleVoiceCommand;
    _voiceService.onListeningChanged = setVoiceListening;
    _voiceService.onStatusChanged = (message) {
      _voiceStatus = message;
      notifyListeners();
    };
  }

  final SettingsRepository _repository;
  final CameraService _cameraService = CameraService();
  final FaceTracker _tracker = FaceTracker();
  final CursorController _cursorController = CursorController();
  final KeyboardController _keyboardController = KeyboardController();
  final VoiceService _voiceService;
  Timer? _demoTimer;
  final math.Random _random = math.Random();

  String? _hoveredTargetId;
  String? get hoveredTargetId => _hoveredTargetId;

  double _keyboardDwellProgress = 0;
  DateTime? _lastKeyboardScanAt;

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
  String _voiceStatus = 'Voice recognition not initialized.';
  String _voiceTranscript = '';
  List<String> _voiceHistory = const <String>[];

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
  KeyboardController get keyboardController => _keyboardController;
  int get keyboardSelectedIndex => _keyboardController.selectedIndex;
  KeyboardKey get keyboardSelectedKey => _keyboardController.selectedKey;
  double get keyboardDwellProgress => _keyboardDwellProgress;
  GestureKind get lastGesture => _lastGesture;
  String? get lastVoiceCommand => _lastVoiceCommand;
  bool get voiceListening => _voiceListening;
  bool get voiceAvailable => _voiceService.available;
  String get voiceStatus => _voiceStatus;
  String get voiceTranscript => _voiceService.transcript.isNotEmpty
      ? _voiceService.transcript
      : _voiceTranscript;
  List<String> get voiceHistory => List.unmodifiable(_voiceHistory);

  CameraController? get cameraController => _cameraService.controller;

  bool get isTracking =>
      _cameraStatus == CameraStatus.running || _cameraStatus == CameraStatus.demo;

  Future<void> initialize() async {
    _voiceStatus = _voiceService.status;
    await _voiceService.initialize();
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
    _keyboardDwellProgress = 0;
    _lastKeyboardScanAt = null;
    _cursorController.reset();
    _keyboardController.resetDwell();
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

    if (_tabIndex == 2) {
      _handleKeyboardSignals(signals, gesture);
      return;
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
    if (_tabIndex == 2 &&
        (action == TapfreeAction.type || action == TapfreeAction.select)) {
      typeScannedKey(source: source);
      return;
    }
    _applyAction(action, gesture: GestureKind.neutral, confidence: 1.0, source: source);
  }

  /// Maps head directions and gesture actions to keyboard scanning and typing.
  void _handleKeyboardSignals(FaceSignals signals, GestureKind gesture) {
    final now = DateTime.now();
    switch (gesture) {
      case GestureKind.headLeft:
      case GestureKind.headRight:
      case GestureKind.headUp:
      case GestureKind.headDown:
        // Rate-limit head scans so one movement does not skip many keys.
        if (_lastKeyboardScanAt == null ||
            now.difference(_lastKeyboardScanAt!).inMilliseconds >= 450) {
          _lastKeyboardScanAt = now;
          final step = switch (gesture) {
            GestureKind.headLeft => -1,
            GestureKind.headRight => 1,
            GestureKind.headUp => -KeyboardController.columns,
            GestureKind.headDown => KeyboardController.columns,
            _ => 0,
          };
          moveKeyboardSelection(step);
        } else {
          notifyListeners();
        }
        return;
      case GestureKind.neutral:
        notifyListeners();
        return;
      default:
        break;
    }

    final action = actionForGesture(gesture) ?? TapfreeAction.type;
    switch (action) {
      case TapfreeAction.back:
        typeKey(KeyboardController.backspaceKey,
            gesture: gesture, confidence: signals.confidence, source: 'camera');
        break;
      case TapfreeAction.scrollUp:
        moveKeyboardSelection(-1);
        break;
      case TapfreeAction.scrollDown:
        moveKeyboardSelection(1);
        break;
      case TapfreeAction.pause:
        unawaited(stopTracking());
        break;
      case TapfreeAction.type:
      case TapfreeAction.select:
      case TapfreeAction.tap:
      case TapfreeAction.doubleTap:
        typeScannedKey(
            gesture: gesture, confidence: signals.confidence, source: 'camera');
        break;
      case TapfreeAction.move:
      case TapfreeAction.voice:
        notifyListeners();
        break;
    }
  }

  /// Moves the scan highlight by [delta] keys (positive = forward).
  void moveKeyboardSelection(int delta) {
    if (_keyboardController.moveSelection(delta)) {
      _keyboardDwellProgress = 0;
      notifyListeners();
    }
  }

  /// Types [key] into the persisted text buffer and records the event.
  void typeKey(
    KeyboardKey key, {
    GestureKind gesture = GestureKind.neutral,
    double confidence = 1.0,
    String source = 'manual',
  }) {
    setDraft(KeyboardController.applyKey(_draft, key));
    _keyboardController.resetDwell();
    _keyboardDwellProgress = 0;
    final action = switch (key.kind) {
      KeyboardKeyKind.backspace || KeyboardKeyKind.clear => TapfreeAction.back,
      _ => TapfreeAction.type,
    };
    recordGestureEvent(
      gesture: gesture,
      action: action,
      confidence: confidence,
      source: source,
    );
  }

  /// Types the currently highlighted keyboard key.
  void typeScannedKey({
    GestureKind gesture = GestureKind.neutral,
    double confidence = 1.0,
    String source = 'dwell',
  }) {
    typeKey(
      _keyboardController.selectedKey,
      gesture: gesture,
      confidence: confidence,
      source: source,
    );
  }

  /// Advances dwell on the highlighted key. Returns true when a key was typed.
  bool updateKeyboardDwell({required bool active, required DateTime now}) {
    if (!active) {
      final hadDwell = _keyboardDwellProgress > 0;
      _keyboardController.resetDwell();
      _keyboardDwellProgress = 0;
      if (hadDwell) notifyListeners();
      return false;
    }
    final progress =
        _keyboardController.dwellProgress(now: now, dwellMs: _settings.dwellMs);
    final activated =
        _keyboardController.shouldActivate(now: now, dwellMs: _settings.dwellMs);
    if (activated) {
      _keyboardDwellProgress = 0;
      typeScannedKey(source: 'dwell');
      return true;
    }
    if ((progress - _keyboardDwellProgress).abs() >= 0.01) {
      _keyboardDwellProgress = progress;
      notifyListeners();
    }
    return false;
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
        unawaited(startVoiceListening());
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

  Future<void> resetCalibration() async {
    _calibration = null;
    _tracker.setCalibration(null);
    await _repository.saveCalibration(null);
    setCameraStatus(_cameraStatus, message: 'Calibration cleared. Neutral position reset.');
    notifyListeners();
  }

  Future<void> resetSettings() async {
    _settings = const AppSettings();
    _calibration = null;
    _tracker.setCalibration(null);
    await _repository.saveSettings(_settings);
    await _repository.saveCalibration(null);
    _tracker.reset();
    resetDwell();
    setCameraStatus(_cameraStatus, message: 'Settings restored to defaults.');
    notifyListeners();
  }

  void setGestureMapping(String gesture, String action) {
    if (!AppSettings.defaultGestureMapping.containsKey(gesture)) return;
    updateSettings((s) {
      final map = Map<String, String>.from(s.gestureMapping);
      map[gesture] = action;
      return s.copyWith(gestureMapping: map);
    });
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
    unawaited(_voiceService.dispose());
    super.dispose();
  }

  void setTab(int index) {
    if (index == _tabIndex || index < 0 || index > 4) return;
    _tabIndex = index;
    _dwellProgress = 0;
    _keyboardDwellProgress = 0;
    _lastKeyboardScanAt = null;
    _cursorController.reset();
    _keyboardController.resetDwell();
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

  /// Starts live speech recognition when voice backup is enabled.
  Future<bool> startVoiceListening() async {
    if (!_settings.voiceBackupEnabled) {
      _voiceStatus =
          'Voice backup is off. Enable it in Settings or use the offline command pad.';
      notifyListeners();
      return false;
    }
    return _voiceService.start();
  }

  Future<void> stopVoiceListening() => _voiceService.stop();

  /// Runs a parsed or typed command through the same dispatch as live speech.
  void submitVoiceCommand(String phrase, {String source = 'manual'}) {
    handleVoiceCommand(parseVoiceCommand(phrase), source: source);
  }

  /// Applies a recognized voice command and updates history and event log.
  void handleVoiceCommand(
    VoiceCommand command, {
    String source = 'voice',
  }) {
    _voiceTranscript = command.spokenText;
    if (!command.recognized) {
      _lastVoiceCommand = null;
      _voiceStatus =
          'Did not recognize "$command.spokenText". Try a shorter command or the pad.';
      notifyListeners();
      return;
    }

    _lastVoiceCommand = command.summary;
    _voiceStatus = 'Command: ${command.summary}';
    _voiceHistory = [command.summary, ..._voiceHistory].take(8).toList();

    switch (command.kind) {
      case VoiceCommandKind.type:
        final text = command.typedText!.trim();
        final separator = _draft.isEmpty ||
                _draft.endsWith(' ') ||
                _draft.endsWith('\n')
            ? ''
            : ' ';
        setDraft('$_draft$separator$text');
        recordGestureEvent(
          gesture: GestureKind.neutral,
          action: TapfreeAction.type,
          confidence: 1.0,
          source: source,
        );
        return;
      case VoiceCommandKind.clear:
        setDraft('');
        recordGestureEvent(
          gesture: GestureKind.neutral,
          action: TapfreeAction.back,
          confidence: 1.0,
          source: source,
        );
        return;
      default:
        final action = command.action;
        if (action != null) {
          _applyAction(
            action,
            gesture: GestureKind.neutral,
            confidence: 1.0,
            source: source,
          );
        }
    }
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
