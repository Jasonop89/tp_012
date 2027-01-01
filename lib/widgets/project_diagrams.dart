import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/cv_data.dart';
import '../theme/app_theme.dart';

/// Bespoke animated engineering diagram rendered for each project.
class ProjectVisualDiagram extends StatefulWidget {
  const ProjectVisualDiagram({
    super.key,
    required this.type,
    required this.accent,
    this.height = 172,
    this.interactive = false,
  });

  final ProjectVisualType type;
  final Color accent;
  final double height;
  final bool interactive;

  @override
  State<ProjectVisualDiagram> createState() => _ProjectVisualDiagramState();
}

class _ProjectVisualDiagramState extends State<ProjectVisualDiagram>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _adcBits = 3;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = context.isDark;

    return Container(
      width: double.infinity,
      height: widget.height,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF070C12) : const Color(0xFFEEF4F8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _controller.value;
                return CustomPaint(
                  size: Size.infinite,
                  painter: switch (widget.type) {
                    ProjectVisualType.espHomeIr => _EspHomeIrPainter(
                      t: t,
                      accent: widget.accent,
                      palette: palette,
                    ),
                    ProjectVisualType.fastApiLinux => _FastApiLinuxPainter(
                      t: t,
                      accent: widget.accent,
                      palette: palette,
                    ),
                    ProjectVisualType.systemsC => _SystemsCPainter(
                      t: t,
                      accent: widget.accent,
                      palette: palette,
                    ),
                    ProjectVisualType.neuroDaqBci => _NeuroDaqPainter(
                      t: t,
                      accent: widget.accent,
                      palette: palette,
                    ),
                    ProjectVisualType.matlabAdc => _MatlabAdcPainter(
                      t: t,
                      bits: _adcBits.round(),
                      accent: widget.accent,
                      palette: palette,
                    ),
                    ProjectVisualType.flutterGameCv => _LostAtSeaPainter(
                      t: t,
                      accent: widget.accent,
                      palette: palette,
                    ),
                  },
                );
              },
            ),
          ),
          // Interactive bit-depth slider for MATLAB ADC simulator
          if (widget.type == ProjectVisualType.matlabAdc)
            Positioned(
              left: 10,
              right: 10,
              bottom: 6,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: palette.surface.withValues(alpha: 0.88),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: widget.accent.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      '${_adcBits.round()}-BIT '
                      '(${1 << _adcBits.round()} LVL)',
                      style: AppFonts.monoStyle(
                        size: 9.8,
                        weight: FontWeight.w700,
                        color: widget.accent,
                      ),
                    ),
                    Expanded(
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 2.5,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 6,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 12,
                          ),
                          activeTrackColor: widget.accent,
                          inactiveTrackColor: palette.borderStrong,
                          thumbColor: widget.accent,
                        ),
                        child: Slider(
                          min: 2,
                          max: 6,
                          divisions: 4,
                          value: _adcBits,
                          onChanged: (v) => setState(() => _adcBits = v),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

void _drawMiniGrid(Canvas canvas, Size size, AppPalette palette) {
  final p = Paint()
    ..color = palette.gridLine.withValues(alpha: 0.65)
    ..strokeWidth = 0.7;
  const step = 22.0;
  for (double x = 0; x < size.width; x += step) {
    canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
  }
  for (double y = 0; y < size.height; y += step) {
    canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
  }
}

void _drawNodeBox(
  Canvas canvas,
  Rect rect,
  String title,
  String subtitle,
  Color accent,
  AppPalette palette,
) {
  final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));
  canvas.drawRRect(rrect, Paint()..color = palette.surface);
  canvas.drawRRect(
    rrect,
    Paint()
      ..color = accent.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2,
  );

  final titlePainter = TextPainter(
    text: TextSpan(
      text: title,
      style: AppFonts.monoStyle(
        size: 9.2,
        weight: FontWeight.w700,
        color: palette.textPrimary,
        letterSpacing: 0.2,
      ),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout(maxWidth: rect.width - 6);
  titlePainter.paint(
    canvas,
    Offset(rect.center.dx - titlePainter.width / 2, rect.top + 10),
  );

  final subPainter = TextPainter(
    text: TextSpan(
      text: subtitle,
      style: AppFonts.monoStyle(size: 7.8, color: accent, letterSpacing: 0.2),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
  )..layout(maxWidth: rect.width - 6);
  subPainter.paint(
    canvas,
    Offset(rect.center.dx - subPainter.width / 2, rect.top + 24),
  );
}

void _drawTinyLabel(
  Canvas canvas,
  Offset pos,
  String text,
  Color color, {
  double size = 8.4,
  FontWeight weight = FontWeight.w600,
}) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: AppFonts.monoStyle(
        size: size,
        weight: weight,
        color: color,
        letterSpacing: 0.4,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, pos);
}

/// 1. ESPHome IR Climate Controller: HAOS <-> MQTT <-> ESP32-C6 -> 38kHz IR arcs
class _EspHomeIrPainter extends CustomPainter {
  _EspHomeIrPainter({
    required this.t,
    required this.accent,
    required this.palette,
  });

  final double t;
  final Color accent;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    _drawMiniGrid(canvas, size, palette);
    final cy = size.height * 0.50;
    final boxH = 46.0;
    final w = size.width;
    final boxW = (w * 0.22).clamp(62.0, 92.0);

    final haRect = Rect.fromCenter(
      center: Offset(w * 0.16, cy),
      width: boxW,
      height: boxH,
    );
    final mqttRect = Rect.fromCenter(
      center: Offset(w * 0.44, cy),
      width: boxW,
      height: boxH,
    );
    final espRect = Rect.fromCenter(
      center: Offset(w * 0.72, cy),
      width: boxW,
      height: boxH,
    );

    // Connecting lines
    final linePaint = Paint()
      ..color = palette.borderStrong
      ..strokeWidth = 1.6;
    canvas.drawLine(haRect.centerRight, mqttRect.centerLeft, linePaint);
    canvas.drawLine(mqttRect.centerRight, espRect.centerLeft, linePaint);

    // Traveling MQTT packet dots
    final p1 = (t * 2) % 1.0;
    final x1 = haRect.right + (mqttRect.left - haRect.right) * p1;
    canvas.drawCircle(Offset(x1, cy), 3.6, Paint()..color = accent);

    final p2 = (t * 2 + 0.5) % 1.0;
    final x2 = mqttRect.right + (espRect.left - mqttRect.right) * p2;
    canvas.drawCircle(
      Offset(x2, cy),
      3.6,
      Paint()..color = palette.accentSecondary,
    );

    _drawNodeBox(canvas, haRect, 'HOME ASST', 'LOCAL OS', accent, palette);
    _drawNodeBox(
      canvas,
      mqttRect,
      'MOSQUITTO',
      'MQTT LAN',
      palette.accentSecondary,
      palette,
    );
    _drawNodeBox(
      canvas,
      espRect,
      'ESP32-C6',
      'TSAL6100',
      palette.accentAmber,
      palette,
    );

    // Pulsing 38kHz IR emission arcs
    final origin = Offset(espRect.right + 4, cy);
    for (int i = 0; i < 3; i++) {
      final prog = (t * 1.5 + i / 3) % 1.0;
      final radius = 8 + prog * (w * 0.16);
      canvas.drawArc(
        Rect.fromCircle(center: origin, radius: radius),
        -math.pi * 0.34,
        math.pi * 0.68,
        false,
        Paint()
          ..color = palette.accentAmber.withValues(alpha: (1 - prog) * 0.85)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    _drawTinyLabel(
      canvas,
      Offset(12, 12),
      'ZERO-CLOUD LOCAL LOOP // 38 kHz IR',
      accent,
    );
    _drawTinyLabel(
      canvas,
      Offset(12, size.height - 20),
      'STATUS: NO EXTERNAL INTERNET REQUIRED',
      palette.accentSecondary,
      size: 7.8,
    );
  }

  @override
  bool shouldRepaint(covariant _EspHomeIrPainter old) => old.t != t;
}

/// 2. FastAPI Persistent Service on Linux VM
class _FastApiLinuxPainter extends CustomPainter {
  _FastApiLinuxPainter({
    required this.t,
    required this.accent,
    required this.palette,
  });

  final double t;
  final Color accent;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    _drawMiniGrid(canvas, size, palette);
    final w = size.width;
    final cy = size.height * 0.50;

    // Outer VirtualBox VM boundary
    final vmRect = Rect.fromLTWH(w * 0.31, 28, w * 0.63, size.height - 56);
    final vmRRect = RRect.fromRectAndRadius(vmRect, const Radius.circular(10));
    canvas.drawRRect(vmRRect, Paint()..color = accent.withValues(alpha: 0.05));
    canvas.drawRRect(
      vmRRect,
      Paint()
        ..color = accent.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    _drawTinyLabel(
      canvas,
      Offset(vmRect.left + 8, vmRect.top + 6),
      'VIRTUALBOX // LINUX VM',
      accent,
      size: 7.6,
    );

    final winRect = Rect.fromCenter(
      center: Offset(w * 0.145, cy),
      width: (w * 0.21).clamp(58.0, 86.0),
      height: 46,
    );
    final sysRect = Rect.fromCenter(
      center: Offset(w * 0.48, cy + 5),
      width: (w * 0.22).clamp(62.0, 88.0),
      height: 46,
    );
    final apiRect = Rect.fromCenter(
      center: Offset(w * 0.78, cy + 5),
      width: (w * 0.22).clamp(62.0, 88.0),
      height: 46,
    );

    final linkPaint = Paint()
      ..color = palette.borderStrong
      ..strokeWidth = 1.6;
    canvas.drawLine(
      Offset(winRect.right, cy + 5),
      sysRect.centerLeft,
      linkPaint,
    );
    canvas.drawLine(sysRect.centerRight, apiRect.centerLeft, linkPaint);

    // HTTP request pulse dot
    final reqProg = (t * 1.4) % 1.0;
    final startX = winRect.right;
    final endX = apiRect.left;
    final dotX = startX + (endX - startX) * reqProg;
    canvas.drawCircle(Offset(dotX, cy + 5), 3.8, Paint()..color = accent);

    _drawNodeBox(
      canvas,
      winRect,
      'WINDOWS',
      'HOST HTTP',
      palette.accent,
      palette,
    );
    _drawNodeBox(canvas, sysRect, 'SYSTEMD', 'ACTIVE', accent, palette);
    _drawNodeBox(
      canvas,
      apiRect,
      'FASTAPI',
      ':8000 ASGI',
      palette.accentAmber,
      palette,
    );

    // Blinking active heartbeat dot inside systemd
    final beat = 0.5 + 0.5 * math.sin(t * math.pi * 6);
    canvas.drawCircle(
      Offset(sysRect.right - 8, sysRect.top + 8),
      3.0,
      Paint()..color = accent.withValues(alpha: 0.45 + 0.55 * beat),
    );

    _drawTinyLabel(
      canvas,
      const Offset(12, 11),
      'UNIT: fastapi.service // RESTART=ALWAYS',
      accent,
      size: 7.9,
    );
    _drawTinyLabel(
      canvas,
      Offset(12, size.height - 19),
      'GET /health -> 200 OK',
      palette.textMuted,
      size: 7.8,
    );
  }

  @override
  bool shouldRepaint(covariant _FastApiLinuxPainter old) => old.t != t;
}

/// 3. Systems Programming in C: Memory segments + my_strlen pointer sweep
class _SystemsCPainter extends CustomPainter {
  _SystemsCPainter({
    required this.t,
    required this.accent,
    required this.palette,
  });

  final double t;
  final Color accent;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    _drawMiniGrid(canvas, size, palette);
    _drawTinyLabel(
      canvas,
      const Offset(12, 11),
      'WSL UBUNTU // GCC -fsanitize=address,undefined',
      accent,
      size: 7.8,
    );

    // Left: Memory layout stack diagram
    final segments = [
      ('STACK', palette.accentAmber),
      ('HEAP', palette.accent),
      ('BSS', palette.accentSecondary),
      ('DATA', const Color(0xFFA78BFA)),
      ('TEXT', palette.textMuted),
    ];
    final segW = math.min(92.0, size.width * 0.27);
    final segH = (size.height - 52) / segments.length;
    for (int i = 0; i < segments.length; i++) {
      final r = Rect.fromLTWH(14, 34 + i * segH, segW, segH - 4);
      final isActive = ((t * 5).floor() % segments.length) == i;
      final rr = RRect.fromRectAndRadius(r, const Radius.circular(4));
      canvas.drawRRect(
        rr,
        Paint()
          ..color = segments[i].$2.withValues(alpha: isActive ? 0.26 : 0.10),
      );
      canvas.drawRRect(
        rr,
        Paint()
          ..color = segments[i].$2.withValues(alpha: isActive ? 0.95 : 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
      _drawTinyLabel(
        canvas,
        Offset(r.left + 8, r.top + (segH - 16) / 2),
        segments[i].$1,
        isActive ? palette.textPrimary : segments[i].$2,
        size: 7.8,
      );
    }

    // Right: Animated my_strlen("ITC\0") pointer walk
    const chars = ['I', 'T', 'C', '4', r'\0'];
    final startX = 14 + segW + 22;
    final availW = size.width - startX - 16;
    final cellW = (availW / chars.length).clamp(24.0, 42.0);
    final cellY = size.height * 0.44;
    final activeIdx = (t * chars.length).floor() % chars.length;

    _drawTinyLabel(
      canvas,
      Offset(startX, cellY - 22),
      'my_strlen(const char *p)  len=$activeIdx',
      palette.textSecondary,
      size: 8.1,
    );

    for (int i = 0; i < chars.length; i++) {
      final rect = Rect.fromLTWH(startX + i * cellW, cellY, cellW - 4, 32);
      final active = i == activeIdx;
      final rr = RRect.fromRectAndRadius(rect, const Radius.circular(5));
      canvas.drawRRect(
        rr,
        Paint()
          ..color = active ? accent.withValues(alpha: 0.28) : palette.surface,
      );
      canvas.drawRRect(
        rr,
        Paint()
          ..color = active ? accent : palette.borderStrong
          ..style = PaintingStyle.stroke
          ..strokeWidth = active ? 1.5 : 1.0,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: chars[i],
          style: AppFonts.monoStyle(
            size: 10,
            weight: FontWeight.w700,
            color: active ? accent : palette.textPrimary,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
        canvas,
        Offset(rect.center.dx - tp.width / 2, rect.center.dy - tp.height / 2),
      );
    }

    // Pointer arrow under active cell
    final ptrX = startX + activeIdx * cellW + (cellW - 4) / 2;
    final ptrPath = Path()
      ..moveTo(ptrX, cellY + 38)
      ..lineTo(ptrX - 5, cellY + 46)
      ..lineTo(ptrX + 5, cellY + 46)
      ..close();
    canvas.drawPath(ptrPath, Paint()..color = accent);

    _drawTinyLabel(
      canvas,
      Offset(startX, size.height - 20),
      'ASan: OK   UBSan: OK',
      palette.accentSecondary,
      size: 7.9,
    );
  }

  @override
  bool shouldRepaint(covariant _SystemsCPainter old) => old.t != t;
}

/// 4. NeuroDAQ / BCI multi-channel EEG streaming + pipeline
class _NeuroDaqPainter extends CustomPainter {
  _NeuroDaqPainter({
    required this.t,
    required this.accent,
    required this.palette,
  });

  final double t;
  final Color accent;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    _drawMiniGrid(canvas, size, palette);
    _drawTinyLabel(
      canvas,
      const Offset(12, 11),
      'ADS1299 + ESP32-S3 // 4-CH EEG CONCEPT',
      accent,
      size: 7.8,
    );

    final labels = ['δ', 'θ', 'α', 'β'];
    final colors = [
      accent,
      palette.accent,
      palette.accentSecondary,
      palette.accentAmber,
    ];
    final phase = t * math.pi * 2;
    final waveRight = size.width * 0.67;

    for (int ch = 0; ch < 4; ch++) {
      final baseY = 44 + ch * ((size.height - 64) / 3.4);
      _drawTinyLabel(
        canvas,
        Offset(12, baseY - 6),
        'CH${ch + 1} ${labels[ch]}',
        colors[ch],
        size: 7.8,
      );
      final path = Path();
      const left = 54.0;
      final width = waveRight - left;
      for (int i = 0; i <= 70; i++) {
        final u = i / 70;
        final x = left + u * width;
        final freq = 4 + ch * 3.2;
        final amp = 7.5 - ch * 0.8;
        final y =
            baseY +
            math.sin(u * math.pi * freq - phase * (1 + ch * 0.35)) * amp +
            math.sin(u * math.pi * (freq * 1.9) + phase) * 2.2;
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = colors[ch]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    }

    // Right pipeline blocks
    final boxX = size.width * 0.72;
    final boxW = size.width * 0.24;
    _drawNodeBox(
      canvas,
      Rect.fromLTWH(boxX, 34, boxW, 42),
      'ESP32-S3',
      'OPTICAL/EEG',
      accent,
      palette,
    );
    _drawNodeBox(
      canvas,
      Rect.fromLTWH(boxX, 94, boxW, 42),
      'BCI PIPE',
      'ARM / IMG',
      palette.accent,
      palette,
    );

    final midX = boxX + boxW / 2;
    canvas.drawLine(
      Offset(midX, 76),
      Offset(midX, 94),
      Paint()
        ..color = accent
        ..strokeWidth = 1.5,
    );
    final dropY = 76 + ((t * 3) % 1.0) * 18;
    canvas.drawCircle(
      Offset(midX, dropY),
      2.6,
      Paint()..color = palette.accentSecondary,
    );

    _drawTinyLabel(
      canvas,
      Offset(12, size.height - 19),
      'HUAWEI ICT COMPETITION INNOVATION TRACK',
      palette.textMuted,
      size: 7.4,
    );
  }

  @override
  bool shouldRepaint(covariant _NeuroDaqPainter old) => old.t != t;
}

/// 5. Modular MATLAB ADC Simulator (analog wave + live discrete quantization)
class _MatlabAdcPainter extends CustomPainter {
  _MatlabAdcPainter({
    required this.t,
    required this.bits,
    required this.accent,
    required this.palette,
  });

  final double t;
  final int bits;
  final Color accent;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    _drawMiniGrid(canvas, size, palette);
    final levels = (1 << bits) - 1;
    final sqnr = 6.02 * bits + 1.76;

    _drawTinyLabel(
      canvas,
      const Offset(12, 10),
      'ADC SIM // SQNR ≈ ${sqnr.toStringAsFixed(1)} dB',
      accent,
      size: 7.8,
    );

    final top = 30.0;
    final bottom = size.height - 46.0;
    final midY = (top + bottom) / 2;
    final amp = (bottom - top) * 0.44;
    final phase = t * math.pi * 2;

    double analogVal(double u) =>
        0.5 +
        0.48 *
            (math.sin(u * math.pi * 2.5 - phase) * 0.8 +
                math.sin(u * math.pi * 5 - phase * 1.4) * 0.2);

    // Subtle quantization level lines
    final lvlPaint = Paint()
      ..color = palette.borderStrong.withValues(alpha: bits <= 4 ? 0.4 : 0.16)
      ..strokeWidth = 0.6;
    final showLines = math.min(levels, 12);
    for (int i = 0; i <= showLines; i++) {
      final y = midY + amp - (i / showLines) * amp * 2;
      canvas.drawLine(Offset(10, y), Offset(size.width - 10, y), lvlPaint);
    }

    // Continuous analog wave
    final analogPath = Path();
    const n = 120;
    for (int i = 0; i <= n; i++) {
      final u = i / n;
      final x = 10 + u * (size.width - 20);
      final y = midY + amp - analogVal(u) * amp * 2;
      if (i == 0) {
        analogPath.moveTo(x, y);
      } else {
        analogPath.lineTo(x, y);
      }
    }
    canvas.drawPath(
      analogPath,
      Paint()
        ..color = palette.textMuted.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Quantized staircase output
    final qPath = Path();
    const steps = 20;
    for (int i = 0; i < steps; i++) {
      final u0 = i / steps;
      final u1 = (i + 1) / steps;
      final x0 = 10 + u0 * (size.width - 20);
      final x1 = 10 + u1 * (size.width - 20);
      final q = (analogVal(u0).clamp(0.0, 1.0) * levels).round() / levels;
      final y = midY + amp - q * amp * 2;
      if (i == 0) {
        qPath.moveTo(x0, y);
      } else {
        qPath.lineTo(x0, y);
      }
      qPath.lineTo(x1, y);
      canvas.drawCircle(
        Offset(x0, y),
        2.4,
        Paint()..color = palette.accentAmber,
      );
    }
    canvas.drawPath(
      qPath,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
  }

  @override
  bool shouldRepaint(covariant _MatlabAdcPainter old) =>
      old.t != t || old.bits != bits;
}

/// 6. Flutter CV Site & "Lost at Sea" 2D/2.5D game concept visual
class _LostAtSeaPainter extends CustomPainter {
  _LostAtSeaPainter({
    required this.t,
    required this.accent,
    required this.palette,
  });

  final double t;
  final Color accent;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final bgGrad = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFF0A101D),
        const Color(0xFF101C2E),
        const Color(0xFF07111A),
      ],
    );
    canvas.drawRect(
      Offset.zero & size,
      Paint()..shader = bgGrad.createShader(Offset.zero & size),
    );

    final horizonY = size.height * 0.56;
    // Sonar sweep rings behind boat
    final radarCenter = Offset(size.width * 0.70, horizonY - 12);
    for (int i = 0; i < 3; i++) {
      final p = (t + i / 3) % 1.0;
      canvas.drawCircle(
        radarCenter,
        12 + p * 74,
        Paint()
          ..color = accent.withValues(alpha: (1 - p) * 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2,
      );
    }

    // Distant moon / fog glow
    canvas.drawCircle(
      Offset(size.width * 0.74, size.height * 0.28),
      18,
      Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.14),
    );
    canvas.drawCircle(
      Offset(size.width * 0.74, size.height * 0.28),
      8,
      Paint()..color = const Color(0xFFFEF3C7).withValues(alpha: 0.72),
    );

    // Layered drifting ocean waves
    for (int layer = 0; layer < 3; layer++) {
      final wavePath = Path()..moveTo(0, size.height);
      final base = horizonY + layer * 18;
      for (double x = 0; x <= size.width; x += 6) {
        final y =
            base +
            math.sin(x * 0.032 + t * math.pi * 2 * (1 + layer * 0.3) + layer) *
                (5 + layer * 1.6);
        wavePath.lineTo(x, y);
      }
      wavePath
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(
        wavePath,
        Paint()
          ..color = Color.lerp(
            const Color(0xFF153147),
            const Color(0xFF061018),
            layer / 2.2,
          )!,
      );
    }

    // Bobbing boat silhouette + warm lantern
    final boatX = size.width * 0.34;
    final boatY = horizonY + 8 + math.sin(t * math.pi * 2) * 4.5;
    final hull = Path()
      ..moveTo(boatX - 24, boatY)
      ..lineTo(boatX + 26, boatY)
      ..lineTo(boatX + 16, boatY + 12)
      ..lineTo(boatX - 16, boatY + 12)
      ..close();
    canvas.drawPath(hull, Paint()..color = const Color(0xFF02060B));
    canvas.drawLine(
      Offset(boatX - 4, boatY),
      Offset(boatX - 4, boatY - 22),
      Paint()
        ..color = const Color(0xFF02060B)
        ..strokeWidth = 2.2,
    );
    // Warm lantern beacon
    final lanternPos = Offset(boatX + 18, boatY - 5);
    canvas.drawCircle(
      lanternPos,
      16,
      Paint()..color = palette.accentAmber.withValues(alpha: 0.25),
    );
    canvas.drawCircle(lanternPos, 3.2, Paint()..color = palette.accentAmber);

    _drawTinyLabel(
      canvas,
      const Offset(12, 11),
      'FLUTTER // CV SITE + "LOST AT SEA" 2.5D',
      accent,
      size: 7.7,
    );
    _drawTinyLabel(
      canvas,
      Offset(12, size.height - 19),
      'CUSTOMPAINTER SCENE // ACTIVE PROTOTYPE',
      palette.textSecondary,
      size: 7.5,
    );
  }

  @override
  bool shouldRepaint(covariant _LostAtSeaPainter old) => old.t != t;
}
