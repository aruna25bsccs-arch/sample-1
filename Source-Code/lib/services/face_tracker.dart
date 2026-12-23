import 'dart:math' as math;
import 'dart:ui';

import 'package:camera/camera.dart';

import '../models/app_settings.dart';
import '../models/gesture_event.dart';
import '../models/tracking_frame.dart';

/// Pure-Dart, offline face-signal estimator.
///
/// It uses a lightweight skin-luma centroid and eye/mouth luminance heuristics
/// on the Y plane. The result is not medical-grade face recognition; it is a
/// deterministic, explainable signal that the user calibrates and tunes.
class FaceTracker {
  CalibrationProfile? _calibration;
  FaceSignals _smoothed = FaceSignals.empty;
  double _blinkHoldMs = 0;
  DateTime _lastSample = DateTime.now();
  DateTime? _lastBlinkAt;
  bool _wasBlinking = false;

  CalibrationProfile? get calibration => _calibration;

  void setCalibration(CalibrationProfile? profile) {
    _calibration = profile;
  }

  CalibrationProfile calibrate(FaceSignals signals) {
    final profile = CalibrationProfile(
      neutralX: signals.centroid.dx,
      neutralY: signals.centroid.dy,
      baselineBlink: signals.blinkScore,
      baselineSmile: signals.smileScore,
      calibratedAt: DateTime.now(),
    );
    _calibration = profile;
    return profile;
  }

  void reset() {
    _smoothed = FaceSignals.empty;
    _blinkHoldMs = 0;
    _lastBlinkAt = null;
    _wasBlinking = false;
  }

  FaceSignals analyze(CameraImage image, AppSettings settings) {
    if (image.planes.isEmpty) return FaceSignals.empty;
    final plane = image.planes.first;
    final bytes = plane.bytes;
    final width = image.width;
    final height = image.height;
    final rowStride = plane.bytesPerRow;
    final pixelStride = plane.bytesPerPixel ?? 1;
    final uvRowStride =
        image.planes.length > 1 ? image.planes[1].bytesPerRow : 0;
    final uvPixelStride = image.planes.length > 1
        ? (image.planes[1].bytesPerPixel ?? 1)
        : 0;
    final uBytes = image.planes.length > 1 ? image.planes[1].bytes : null;
    final vBytes = image.planes.length > 2 ? image.planes[2].bytes : null;

    var sumX = 0.0;
    var sumY = 0.0;
    var sumW = 0.0;
    var sumLuma = 0.0;
    var sumLumaSq = 0.0;
    var count = 0;

    // Coarse scan keeps this usable on web/mobile debug frames.
    for (var y = 0; y < height; y += 4) {
      final row = y * rowStride;
      final uvRow = (y ~/ 2) * uvRowStride;
      for (var x = 0; x < width; x += 4) {
        final index = row + x * pixelStride;
        if (index >= bytes.length) continue;
        final yVal = bytes[index];
        var skinScore = 0.0;
        if (uBytes != null && vBytes != null) {
          final uvIndex = uvRow + (x ~/ 2) * uvPixelStride;
          if (uvIndex < uBytes.length && uvIndex < vBytes.length) {
            final u = uBytes[uvIndex].toDouble();
            final v = vBytes[uvIndex].toDouble();
            final du = (u - 102).abs();
            final dv = (v - 145).abs();
            skinScore = (1 - ((du + dv) / 120)).clamp(0.0, 1.0);
          }
        } else {
          // Y-only fallback: prefer mid-bright pixels in the center.
          final l = yVal / 255.0;
          skinScore = (1 - (l - 0.62).abs() * 2.2).clamp(0.0, 1.0);
        }
        if (skinScore < 0.35) continue;

        // Mirror X so the user's rightward movement maps right on screen.
        final nx = 1.0 - (x / width);
        final ny = y / height;
        final w = skinScore;
        sumX += nx * w;
        sumY += ny * w;
        sumW += w;
        sumLuma += yVal;
        sumLumaSq += yVal * yVal;
        count++;
      }
    }

    if (sumW < 20 || count < 20) {
      final empty = FaceSignals(
        centroid: _smoothed.faceDetected
            ? _smoothed.centroid
            : const Offset(0.5, 0.5),
        blinkScore: 0,
        smileScore: 0,
        confidence: 0,
        timestamp: DateTime.now(),
        faceDetected: false,
      );
      _smoothed = _smooth(empty, settings);
      return _smoothed;
    }

    final centroid = Offset(
      (sumX / sumW).clamp(0.0, 1.0),
      (sumY / sumW).clamp(0.0, 1.0),
    );

    final mean = sumLuma / count;
    final variance = (sumLumaSq / count) - (mean * mean);
    final stddev = math.sqrt(math.max(0, variance));
    final confidence = (sumW / (count * 0.9)).clamp(0.0, 1.0);

    final eyeLuma = _regionMeanLuma(
      bytes: bytes,
      width: width,
      height: height,
      rowStride: rowStride,
      pixelStride: pixelStride,
      center: centroid.translate(0, -0.11),
      boxWidth: 0.30,
      boxHeight: 0.12,
    );
    final mouthLuma = _regionMeanLuma(
      bytes: bytes,
      width: width,
      height: height,
      rowStride: rowStride,
      pixelStride: pixelStride,
      center: centroid.translate(0, 0.19),
      boxWidth: 0.28,
      boxHeight: 0.11,
    );
    final cheekLuma = _regionMeanLuma(
      bytes: bytes,
      width: width,
      height: height,
      rowStride: rowStride,
      pixelStride: pixelStride,
      center: centroid,
      boxWidth: 0.24,
      boxHeight: 0.14,
    );

    // Blink: eye region goes darker relative to the face.
    final blinkRaw = ((cheekLuma - eyeLuma - 6) / 35).clamp(0.0, 1.0);
    // Smile: mouth region brightens and contrast rises as teeth/lips widen.
    final smileRaw =
        (((mouthLuma - cheekLuma + 10) / 42) + ((stddev - 18) / 70))
            .clamp(0.0, 1.0);

    final baselineBlink = _calibration?.baselineBlink ?? 0.08;
    final baselineSmile = _calibration?.baselineSmile ?? 0.15;
    final blinkScore = (blinkRaw - baselineBlink * 0.6).clamp(0.0, 1.0);
    final smileScore = (smileRaw - baselineSmile * 0.5).clamp(0.0, 1.0);

    final raw = FaceSignals(
      centroid: centroid,
      blinkScore: blinkScore,
      smileScore: smileScore,
      confidence: confidence,
      timestamp: DateTime.now(),
      faceDetected: true,
    );
    _smoothed = _smooth(raw, settings);
    return _smoothed;
  }

  /// Updates blink hold timing and returns a discrete gesture, if any.
  GestureKind classify(FaceSignals signals, AppSettings settings) {
    final now = DateTime.now();
    final dtMs = now.difference(_lastSample).inMilliseconds.clamp(0, 200).toDouble();
    _lastSample = now;

    if (signals.isBlink(settings.blinkThreshold)) {
      _blinkHoldMs += dtMs;
      _wasBlinking = true;
      return GestureKind.neutral;
    }

    GestureKind gesture = GestureKind.neutral;
    if (_wasBlinking) {
      final hold = _blinkHoldMs;
      _blinkHoldMs = 0;
      _wasBlinking = false;
      if (hold >= 700) {
        gesture = GestureKind.longBlink;
        _lastBlinkAt = null;
      } else if (hold >= 80) {
        final sinceLast = _lastBlinkAt == null
            ? 9999
            : now.difference(_lastBlinkAt!).inMilliseconds;
        if (sinceLast <= 450) {
          gesture = GestureKind.doubleBlink;
          _lastBlinkAt = null;
        } else {
          gesture = GestureKind.blink;
          _lastBlinkAt = now;
        }
      }
    }

    if (gesture == GestureKind.neutral && signals.isSmile(settings.smileThreshold)) {
      gesture = GestureKind.smile;
    }

    if (gesture == GestureKind.neutral && _calibration != null) {
      final delta = signals.centroid -
          Offset(_calibration!.neutralX, _calibration!.neutralY);
      final dz = settings.deadZone;
      if (delta.dx.abs() > dz || delta.dy.abs() > dz) {
        if (delta.dx.abs() > delta.dy.abs()) {
          gesture = delta.dx < 0 ? GestureKind.headLeft : GestureKind.headRight;
        } else {
          gesture = delta.dy < 0 ? GestureKind.headUp : GestureKind.headDown;
        }
      }
    }
    return gesture;
  }

  FaceSignals _smooth(FaceSignals next, AppSettings settings) {
    if (!_smoothed.faceDetected) return next;
    final t = (1 - settings.smoothing).clamp(0.12, 1.0);
    Offset lerp(Offset a, Offset b) => Offset(
          a.dx + (b.dx - a.dx) * t,
          a.dy + (b.dy - a.dy) * t,
        );
    double ld(double a, double b) => a + (b - a) * t;
    return FaceSignals(
      centroid: lerp(_smoothed.centroid, next.centroid),
      blinkScore: ld(_smoothed.blinkScore, next.blinkScore),
      smileScore: ld(_smoothed.smileScore, next.smileScore),
      confidence: ld(_smoothed.confidence, next.confidence),
      timestamp: next.timestamp,
      faceDetected: next.faceDetected,
    );
  }

  double _regionMeanLuma({
    required List<int> bytes,
    required int width,
    required int height,
    required int rowStride,
    required int pixelStride,
    required Offset center,
    required double boxWidth,
    required double boxHeight,
  }) {
    final left = ((center.dx - boxWidth / 2) * width).round().clamp(0, width - 1);
    final right = ((center.dx + boxWidth / 2) * width).round().clamp(0, width - 1);
    final top = ((center.dy - boxHeight / 2) * height).round().clamp(0, height - 1);
    final bottom = ((center.dy + boxHeight / 2) * height).round().clamp(0, height - 1);
    var sum = 0.0;
    var n = 0;
    for (var y = top; y <= bottom; y += 2) {
      final row = y * rowStride;
      for (var x = left; x <= right; x += 2) {
        final idx = row + x * pixelStride;
        if (idx >= bytes.length) continue;
        sum += bytes[idx];
        n++;
      }
    }
    return n == 0 ? 0 : sum / n;
  }
}
