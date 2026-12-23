import 'package:camera/camera.dart';
import 'package:material_ui/material_ui.dart';

import '../models/gesture_event.dart';
import '../models/tracking_frame.dart';
import '../state/app_controller.dart';
import 'gesture_badge.dart';

/// Live camera preview with a tracking HUD overlay.
class CameraTrackingPreview extends StatelessWidget {
  const CameraTrackingPreview({
    super.key,
    required this.controller,
    this.cameraController,
  });

  final AppController controller;
  final CameraController? cameraController;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final signals = controller.faceSignals;
    final status = controller.cameraStatus;

    return AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            border: Border.all(color: scheme.outlineVariant),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _buildPreview(context),
              if (signals.faceDetected)
                CustomPaint(
                  painter: _TrackingOverlayPainter(
                    centroid: signals.centroid,
                    neutral: controller.calibration == null
                        ? const Offset(0.5, 0.5)
                        : Offset(
                            controller.calibration!.neutralX,
                            controller.calibration!.neutralY,
                          ),
                    color: scheme.primary,
                    neutralColor: scheme.tertiary,
                  ),
                ),
              Positioned(
                left: 12,
                top: 12,
                child: GestureBadge(
                  label: status.label,
                  active: controller.isTracking,
                  icon: controller.isTracking
                      ? Icons.visibility
                      : Icons.videocam_off_outlined,
                ),
              ),
              Positioned(
                right: 12,
                top: 12,
                child: GestureBadge(
                  label: controller.lastGesture.label,
                  active: controller.lastGesture != GestureKind.neutral,
                  icon: Icons.face_outlined,
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: _SignalHud(signals: signals),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (cameraController != null && cameraController!.value.isInitialized) {
      return FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: cameraController!.value.previewSize?.height ?? 320,
          height: cameraController!.value.previewSize?.width ?? 240,
          child: CameraPreview(cameraController!),
        ),
      );
    }

    // Fallback when camera is unavailable (demo / permission denied).
    return Container(
      color: scheme.surfaceContainerHigh,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              controller.settings.demoMode
                  ? Icons.face_retouching_natural
                  : Icons.camera_alt_outlined,
              size: 56,
              color: scheme.primary,
            ),
            const SizedBox(height: 10),
            Text(
              controller.settings.demoMode
                  ? 'Demo mode: simulated face signals'
                  : 'Camera preview unavailable',
              style: Theme.of(context).textTheme.titleSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                controller.cameraMessage,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignalHud extends StatelessWidget {
  const _SignalHud({required this.signals});

  final FaceSignals signals;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: scheme.surface.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _meter(context, 'Confidence', signals.confidence, scheme.primary),
          const SizedBox(height: 6),
          _meter(context, 'Blink', signals.blinkScore, scheme.tertiary),
          const SizedBox(height: 6),
          _meter(context, 'Smile', signals.smileScore, scheme.secondary),
        ],
      ),
    );
  }

  Widget _meter(BuildContext context, String label, double value, Color color) {
    final pct = (value.clamp(0.0, 1.0) * 100).round();
    return Row(
      children: [
        SizedBox(width: 76, child: Text(label, style: Theme.of(context).textTheme.labelMedium)),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: value.clamp(0.0, 1.0),
              minHeight: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.14),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 36,
          child: Text('$pct%', textAlign: TextAlign.right, style: Theme.of(context).textTheme.labelSmall),
        ),
      ],
    );
  }
}

class _TrackingOverlayPainter extends CustomPainter {
  _TrackingOverlayPainter({
    required this.centroid,
    required this.neutral,
    required this.color,
    required this.neutralColor,
  });

  final Offset centroid;
  final Offset neutral;
  final Color color;
  final Color neutralColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(centroid.dx * size.width, centroid.dy * size.height);
    final neutralPoint = Offset(neutral.dx * size.width, neutral.dy * size.height);

    final neutralPaint = Paint()
      ..color = neutralColor.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(neutralPoint, 12, neutralPaint);
    canvas.drawLine(
      neutralPoint.translate(-18, 0),
      neutralPoint.translate(18, 0),
      neutralPaint,
    );
    canvas.drawLine(
      neutralPoint.translate(0, -18),
      neutralPoint.translate(0, 18),
      neutralPaint,
    );

    final linePaint = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..strokeWidth = 2;
    canvas.drawLine(neutralPoint, center, linePaint);

    final fill = Paint()..color = color.withValues(alpha: 0.25);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, 22, fill);
    canvas.drawCircle(center, 22, stroke);
    canvas.drawCircle(center, 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TrackingOverlayPainter oldDelegate) {
    return oldDelegate.centroid != centroid ||
        oldDelegate.neutral != neutral ||
        oldDelegate.color != color;
  }
}
