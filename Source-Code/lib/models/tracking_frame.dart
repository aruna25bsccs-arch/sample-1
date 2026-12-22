import 'dart:ui';

import 'package:flutter/foundation.dart';

/// Output of one analyzed front-camera frame.
@immutable
class FaceSignals {
  const FaceSignals({
    required this.centroid,
    required this.blinkScore,
    required this.smileScore,
    required this.confidence,
    required this.timestamp,
    this.faceDetected = true,
  });

  /// Face centroid in normalized coordinates [0..1] of the frame.
  /// Inverted horizontally so moving your head right moves the cursor right.
  final Offset centroid;

  /// 0 = eyes open, 1 = eyes closed.
  final double blinkScore;

  /// 0 = neutral mouth, 1 = wide smile.
  final double smileScore;

  /// Detection confidence [0..1].
  final double confidence;

  final DateTime timestamp;
  final bool faceDetected;

  static FaceSignals get empty => FaceSignals(
        centroid: const Offset(0.5, 0.5),
        blinkScore: 0,
        smileScore: 0,
        confidence: 0,
        timestamp: DateTime.fromMillisecondsSinceEpoch(0),
        faceDetected: false,
      );

  Offset deltaFrom(CalibrationReference reference) =>
      centroid - reference.neutral;

  bool isBlink(double threshold) =>
      faceDetected && confidence > 0.25 && blinkScore >= threshold;

  bool isSmile(double threshold) =>
      faceDetected && confidence > 0.25 && smileScore >= threshold;
}

/// Simple neutral reference used by [FaceSignals.deltaFrom].
@immutable
class CalibrationReference {
  const CalibrationReference(this.neutral);

  final Offset neutral;
}
