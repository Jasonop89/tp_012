import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

/// Full-viewport smooth scroll-driven JPG frame sequence background.
/// Preloads all 96 frames into GPU-ready [ui.Image] objects and uses
/// exponential damping + sub-frame crossfading driven by [scrollController].
class ScrollFrameBackground extends StatefulWidget {
  const ScrollFrameBackground({super.key, required this.scrollController});

  final ScrollController scrollController;

  @override
  State<ScrollFrameBackground> createState() => _ScrollFrameBackgroundState();
}

class _ScrollFrameBackgroundState extends State<ScrollFrameBackground>
    with SingleTickerProviderStateMixin {
  static const int _frameCount = 96;
  static const String _folder = 'lib/a_smooth_video_ee4ad7b3-jpg-frames';
  static const double _smoothingRate = 11.0;

  final List<ui.Image?> _frames = List<ui.Image?>.filled(_frameCount, null);

  late final Ticker _ticker;
  Duration? _lastTick;
  double _targetFrame = 0;
  double _displayFrame = 0;
  bool _disposed = false;

  static String _assetPath(int index) {
    final padded = (index + 1).toString().padLeft(3, '0');
    return '$_folder/ezgif-frame-$padded.jpg';
  }

  @override
  void initState() {
    super.initState();
    widget.scrollController.addListener(_onScroll);
    _ticker = createTicker(_onTick)..start();
    unawaited(_preloadFrames());
  }

  @override
  void didUpdateWidget(covariant ScrollFrameBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scrollController != widget.scrollController) {
      oldWidget.scrollController.removeListener(_onScroll);
      widget.scrollController.addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    widget.scrollController.removeListener(_onScroll);
    _ticker.dispose();
    for (var i = 0; i < _frames.length; i++) {
      _frames[i]?.dispose();
      _frames[i] = null;
    }
    super.dispose();
  }

  void _onScroll() {
    if (!widget.scrollController.hasClients) return;
    final maxExtent = widget.scrollController.position.maxScrollExtent;
    if (maxExtent <= 0) return;
    final progress = (widget.scrollController.offset / maxExtent).clamp(
      0.0,
      1.0,
    );
    _targetFrame = progress * (_frameCount - 1);
  }

  void _onTick(Duration elapsed) {
    final prev = _lastTick;
    _lastTick = elapsed;
    if (prev == null) return;

    final dt = (elapsed - prev).inMicroseconds / 1000000.0;
    if (dt <= 0) return;

    final diff = _targetFrame - _displayFrame;
    if (diff.abs() < 0.0005) {
      if (_displayFrame != _targetFrame) {
        setState(() => _displayFrame = _targetFrame);
      }
      return;
    }

    final factor = 1.0 - math.exp(-dt * _smoothingRate);
    setState(() {
      _displayFrame += diff * factor;
    });
  }

  Future<void> _preloadFrames() async {
    await _decodeFrame(0);
    if (_disposed) return;

    const batchSize = 8;
    for (var start = 1; start < _frameCount; start += batchSize) {
      if (_disposed) return;
      final end = math.min(start + batchSize, _frameCount);
      await Future.wait([for (var i = start; i < end; i++) _decodeFrame(i)]);
    }
  }

  Future<void> _decodeFrame(int index) async {
    try {
      final data = await rootBundle.load(_assetPath(index));
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      final frameInfo = await codec.getNextFrame();
      codec.dispose();

      if (_disposed) {
        frameInfo.image.dispose();
        return;
      }

      _frames[index] = frameInfo.image;
      if (index == 0 && mounted) {
        setState(() {});
      }
    } catch (_) {
      // Skip individual frame errors cleanly so scrolling stays fluid.
    }
  }

  int _findNearestLoadedIndex(int preferred) {
    if (_frames[preferred] != null) return preferred;
    for (var offset = 1; offset < _frameCount; offset++) {
      final lower = preferred - offset;
      if (lower >= 0 && _frames[lower] != null) return lower;
      final upper = preferred + offset;
      if (upper < _frameCount && _frames[upper] != null) return upper;
    }
    return -1;
  }

  @override
  Widget build(BuildContext context) {
    final baseIndex = _displayFrame.floor().clamp(0, _frameCount - 1);
    final nextIndex = math.min(baseIndex + 1, _frameCount - 1);
    final blend = (_displayFrame - baseIndex).clamp(0.0, 1.0);

    final resolvedBase = _findNearestLoadedIndex(baseIndex);
    final primaryImage = resolvedBase >= 0 ? _frames[resolvedBase] : null;
    final secondaryImage =
        (nextIndex != baseIndex &&
            resolvedBase == baseIndex &&
            _frames[nextIndex] != null)
        ? _frames[nextIndex]
        : null;

    return ColoredBox(
      color: Colors.black,
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _FrameSequencePainter(
            primaryImage: primaryImage,
            secondaryImage: secondaryImage,
            blend: blend,
          ),
        ),
      ),
    );
  }
}

class _FrameSequencePainter extends CustomPainter {
  const _FrameSequencePainter({
    required this.primaryImage,
    required this.secondaryImage,
    required this.blend,
  });

  final ui.Image? primaryImage;
  final ui.Image? secondaryImage;
  final double blend;

  static Rect _coverRect(Size canvasSize, ui.Image image) {
    final srcRatio = image.width / image.height;
    final dstRatio = canvasSize.width / canvasSize.height;

    late final double drawWidth;
    late final double drawHeight;
    if (dstRatio > srcRatio) {
      drawWidth = canvasSize.width;
      drawHeight = canvasSize.width / srcRatio;
    } else {
      drawHeight = canvasSize.height;
      drawWidth = canvasSize.height * srcRatio;
    }

    return Rect.fromLTWH(
      (canvasSize.width - drawWidth) * 0.5,
      (canvasSize.height - drawHeight) * 0.5,
      drawWidth,
      drawHeight,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (primaryImage == null) return;

    final src = Rect.fromLTWH(
      0,
      0,
      primaryImage!.width.toDouble(),
      primaryImage!.height.toDouble(),
    );
    final dst = _coverRect(size, primaryImage!);
    canvas.drawImageRect(
      primaryImage!,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.medium,
    );

    if (secondaryImage != null && blend > 0.01) {
      final secSrc = Rect.fromLTWH(
        0,
        0,
        secondaryImage!.width.toDouble(),
        secondaryImage!.height.toDouble(),
      );
      final secDst = _coverRect(size, secondaryImage!);
      canvas.drawImageRect(
        secondaryImage!,
        secSrc,
        secDst,
        Paint()
          ..filterQuality = FilterQuality.medium
          ..color = Color.fromRGBO(255, 255, 255, blend),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FrameSequencePainter oldDelegate) {
    return oldDelegate.primaryImage != primaryImage ||
        oldDelegate.secondaryImage != secondaryImage ||
        oldDelegate.blend != blend;
  }
}
