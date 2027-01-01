import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum SignalMode {
  rfCarrier('RF', 'AM/Carrier'),
  fmSweep('FM', 'Freq Mod'),
  dspAdc('ADC', 'Quantized'),
  sineWave('SIN', 'Harmonic');

  const SignalMode(this.shortLabel, this.label);
  final String shortLabel;
  final String label;
}

/// Subtle blueprint grid + faint drifting pulse backdrop for the entire page.
class BlueprintGridPainter extends CustomPainter {
  BlueprintGridPainter({
    required this.gridColor,
    required this.accentColor,
    required this.scrollOffset,
    required this.isDark,
  });

  final Color gridColor;
  final Color accentColor;
  final double scrollOffset;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    const step = 40.0;
    final yShift = -(scrollOffset * 0.14) % step;

    final linePaint = Paint()
      ..color = gridColor.withValues(alpha: isDark ? 0.55 : 0.72)
      ..strokeWidth = 0.8;

    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), linePaint);
    }
    for (double y = yShift; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    // Soft radial ambient glow near top-right hero visual
    final glowRect = Rect.fromCircle(
      center: Offset(size.width * 0.78, size.height * 0.22),
      radius: math.max(size.width, size.height) * 0.42,
    );
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          accentColor.withValues(alpha: isDark ? 0.11 : 0.08),
          Colors.transparent,
        ],
      ).createShader(glowRect);
    canvas.drawRect(Offset.zero & size, glowPaint);
  }

  @override
  bool shouldRepaint(covariant BlueprintGridPainter oldDelegate) {
    return oldDelegate.scrollOffset != scrollOffset ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.isDark != isDark;
  }
}

/// Interactive oscilloscope hero panel showcasing RF / DSP / ADC signals.
class HeroOscilloscopePanel extends StatefulWidget {
  const HeroOscilloscopePanel({super.key});

  @override
  State<HeroOscilloscopePanel> createState() => _HeroOscilloscopePanelState();
}

class _HeroOscilloscopePanelState extends State<HeroOscilloscopePanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  SignalMode _mode = SignalMode.rfCarrier;
  bool _running = true;
  Offset _pointer = const Offset(0.55, 0.5);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 6000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlay() {
    setState(() {
      _running = !_running;
      if (_running) {
        _controller.repeat();
      } else {
        _controller.stop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.borderStrong.withValues(alpha: 0.7)),
        boxShadow: [
          BoxShadow(
            color: palette.accent.withValues(
              alpha: context.isDark ? 0.12 : 0.08,
            ),
            blurRadius: 36,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top instrument header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 10),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _running
                        ? palette.accentSecondary
                        : palette.accentAmber,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'LIVE SIGNAL LAB // ${_mode.label.toUpperCase()}',
                    overflow: TextOverflow.ellipsis,
                    style: AppFonts.monoStyle(
                      size: 11,
                      weight: FontWeight.w600,
                      color: palette.textSecondary,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: _running ? 'Freeze trace' : 'Resume trace',
                  visualDensity: VisualDensity.compact,
                  onPressed: _togglePlay,
                  icon: Icon(
                    _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 18,
                    color: palette.accent,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: palette.border),
          // Interactive waveform canvas
          SizedBox(
            height: 228,
            child: MouseRegion(
              onHover: (event) {
                final box = context.findRenderObject();
                if (box is RenderBox && box.hasSize) {
                  setState(() {
                    _pointer = Offset(
                      (event.localPosition.dx / box.size.width).clamp(
                        0.15,
                        1.0,
                      ),
                      (event.localPosition.dy / 228).clamp(0.15, 0.9),
                    );
                  });
                }
              },
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    _pointer = Offset(
                      (_pointer.dx + details.delta.dx / 320).clamp(0.15, 1.0),
                      (_pointer.dy + details.delta.dy / 228).clamp(0.15, 0.9),
                    );
                  });
                },
                child: ClipRect(
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => CustomPaint(
                      size: Size.infinite,
                      painter: _OscilloscopePainter(
                        phase: _controller.value * math.pi * 2,
                        mode: _mode,
                        pointer: _pointer,
                        palette: palette,
                        isDark: context.isDark,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Divider(height: 1, color: palette.border),
          // Mode selector + live telemetry readout
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: SignalMode.values.map((m) {
                    final selected = _mode == m;
                    return InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => setState(() => _mode = m),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? palette.accent.withValues(alpha: 0.16)
                              : palette.surfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: selected ? palette.accent : palette.border,
                          ),
                        ),
                        child: Text(
                          m.shortLabel,
                          style: AppFonts.monoStyle(
                            size: 10.8,
                            weight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected
                                ? palette.accent
                                : palette.textMuted,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                Text(
                  'f=${(1.2 + _pointer.dx * 3.8).toStringAsFixed(1)}kHz  '
                  'A=${(1.2 - _pointer.dy * 0.7).toStringAsFixed(2)}V',
                  style: AppFonts.monoStyle(
                    size: 10.8,
                    color: palette.accentAmber,
                  ),
                ),
              ],
            ),
          ),
          // Compact stack summary line inside instrument
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: palette.surfaceElevated.withValues(alpha: 0.65),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(19),
              ),
            ),
            child: Wrap(
              spacing: 14,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Wrap(
                  spacing: 12,
                  children: [
                    Text(
                      'CH1: RF/DSP',
                      style: AppFonts.monoStyle(
                        size: 10.3,
                        color: palette.accent,
                      ),
                    ),
                    Text(
                      'CH2: MCU/MQTT',
                      style: AppFonts.monoStyle(
                        size: 10.3,
                        color: palette.accentSecondary,
                      ),
                    ),
                  ],
                ),
                Text(
                  'DRAG / HOVER',
                  style: AppFonts.monoStyle(size: 10, color: palette.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OscilloscopePainter extends CustomPainter {
  _OscilloscopePainter({
    required this.phase,
    required this.mode,
    required this.pointer,
    required this.palette,
    required this.isDark,
  });

  final double phase;
  final SignalMode mode;
  final Offset pointer;
  final AppPalette palette;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = isDark ? const Color(0xFF060B10) : const Color(0xFFEFF5F9);
    canvas.drawRect(Offset.zero & size, bgPaint);

    // Scope graticule
    final minorGrid = Paint()
      ..color = palette.gridLine.withValues(alpha: isDark ? 0.9 : 1.0)
      ..strokeWidth = 0.8;
    const cols = 8;
    const rows = 6;
    for (int i = 1; i < cols; i++) {
      final x = size.width * i / cols;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), minorGrid);
    }
    for (int j = 1; j < rows; j++) {
      final y = size.height * j / rows;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), minorGrid);
    }

    final midY = size.height / 2;
    final axisPaint = Paint()
      ..color = palette.borderStrong.withValues(alpha: 0.7)
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(0, midY), Offset(size.width, midY), axisPaint);

    final amp = size.height * (0.20 + (1.0 - pointer.dy) * 0.19);
    final freqScale = 0.75 + pointer.dx * 1.15;

    // Secondary reference envelope / harmonic (CH2)
    final ch2Path = Path();
    const samples = 180;
    for (int i = 0; i <= samples; i++) {
      final u = i / samples;
      final x = u * size.width;
      final y =
          midY +
          math.sin(u * math.pi * 4 * freqScale - phase * 0.7) * (amp * 0.42);
      if (i == 0) {
        ch2Path.moveTo(x, y);
      } else {
        ch2Path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      ch2Path,
      Paint()
        ..color = palette.accentSecondary.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Primary modulated trace (CH1)
    final ch1Path = Path();
    double sampleY(double u) {
      switch (mode) {
        case SignalMode.rfCarrier:
          final env = 0.55 + 0.45 * math.sin(u * math.pi * 3 - phase);
          return math.sin(u * math.pi * 24 * freqScale - phase * 3) * env;
        case SignalMode.fmSweep:
          final mod = math.sin(u * math.pi * 3.5 - phase) * 2.6;
          return math.sin(u * math.pi * 10 * freqScale + mod - phase * 2);
        case SignalMode.dspAdc:
          final analog =
              math.sin(u * math.pi * 4 * freqScale - phase) * 0.8 +
              math.sin(u * math.pi * 8 * freqScale - phase * 1.5) * 0.2;
          const levels = 4.0;
          return (analog * levels).round() / levels;
        case SignalMode.sineWave:
          return math.sin(u * math.pi * 5 * freqScale - phase) * 0.78 +
              math.sin(u * math.pi * 15 * freqScale - phase * 2) * 0.22;
      }
    }

    for (int i = 0; i <= samples; i++) {
      final u = i / samples;
      final x = u * size.width;
      final y = midY - sampleY(u) * amp;
      if (i == 0) {
        ch1Path.moveTo(x, y);
      } else {
        ch1Path.lineTo(x, y);
      }
    }

    // Soft glow behind primary signal
    canvas.drawPath(
      ch1Path,
      Paint()
        ..color = palette.accent.withValues(alpha: isDark ? 0.26 : 0.16)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6.0
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.drawPath(
      ch1Path,
      Paint()
        ..color = palette.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.1
        ..strokeJoin = StrokeJoin.round,
    );

    // Sampling stem dots in ADC mode
    if (mode == SignalMode.dspAdc) {
      final stemPaint = Paint()
        ..color = palette.accentAmber.withValues(alpha: 0.75)
        ..strokeWidth = 1.2;
      final dotPaint = Paint()..color = palette.accentAmber;
      for (int i = 0; i <= 24; i++) {
        final u = i / 24;
        final x = u * size.width;
        final y = midY - sampleY(u) * amp;
        canvas.drawLine(Offset(x, midY), Offset(x, y), stemPaint);
        canvas.drawCircle(Offset(x, y), 2.7, dotPaint);
      }
    }

    // Live trigger marker traveling along x
    final triggerU = (phase / (math.pi * 2)) % 1.0;
    final tx = triggerU * size.width;
    final ty = midY - sampleY(triggerU) * amp;
    canvas.drawLine(
      Offset(tx, 0),
      Offset(tx, size.height),
      Paint()
        ..color = palette.accentAmber.withValues(alpha: 0.22)
        ..strokeWidth = 1,
    );
    canvas.drawCircle(
      Offset(tx, ty),
      4.5,
      Paint()..color = palette.accentAmber,
    );
  }

  @override
  bool shouldRepaint(covariant _OscilloscopePainter oldDelegate) {
    return oldDelegate.phase != phase ||
        oldDelegate.mode != mode ||
        oldDelegate.pointer != pointer ||
        oldDelegate.isDark != isDark;
  }
}
