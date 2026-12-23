import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

/// Front-camera controller used for hands-free tracking.
class CameraService {
  CameraController? _controller;
  bool _streaming = false;
  DateTime _lastFrameAt = DateTime.fromMillisecondsSinceEpoch(0);

  CameraController? get controller => _controller;
  bool get isReady => _controller?.value.isInitialized ?? false;
  bool get isStreaming => _streaming;

  Future<CameraDescription?> _findFrontCamera() async {
    final cameras = await availableCameras();
    if (cameras.isEmpty) return null;
    for (final camera in cameras) {
      if (camera.lensDirection == CameraLensDirection.front) return camera;
    }
    return cameras.first;
  }

  Future<CameraController?> start({
    required void Function(CameraImage image) onImage,
    void Function(String message)? onError,
  }) async {
    if (_controller != null && _controller!.value.isInitialized) {
      return _controller;
    }
    try {
      final camera = await _findFrontCamera();
      if (camera == null) {
        onError?.call('No camera was found on this device.');
        return null;
      }
      final controller = CameraController(
        camera,
        ResolutionPreset.low,
        enableAudio: false,
        imageFormatGroup: kIsWeb
            ? ImageFormatGroup.bgra8888
            : ImageFormatGroup.yuv420,
      );
      _controller = controller;
      await controller.initialize();
      await controller.startImageStream((image) {
        // Throttle to ~12 fps to keep UI responsive.
        final now = DateTime.now();
        if (now.difference(_lastFrameAt).inMilliseconds < 80) return;
        _lastFrameAt = now;
        onImage(image);
      });
      _streaming = true;
      return controller;
    } catch (e) {
      onError?.call('Camera unavailable: $e');
      await dispose();
      return null;
    }
  }

  Future<void> pause() async {
    final controller = _controller;
    if (controller == null || !_streaming) return;
    try {
      await controller.stopImageStream();
    } catch (_) {}
    _streaming = false;
  }

  Future<void> resume({
    required void Function(CameraImage image) onImage,
  }) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized || _streaming) {
      return;
    }
    await controller.startImageStream((image) {
      final now = DateTime.now();
      if (now.difference(_lastFrameAt).inMilliseconds < 80) return;
      _lastFrameAt = now;
      onImage(image);
    });
    _streaming = true;
  }

  Future<void> dispose() async {
    final controller = _controller;
    _controller = null;
    _streaming = false;
    if (controller == null) return;
    try {
      if (controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
    } catch (_) {}
    try {
      await controller.dispose();
    } catch (_) {}
  }
}
