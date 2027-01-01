import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/cv_data.dart';
import '../theme/app_theme.dart';

/// Animated miniature visuals for the Independent Work & Labs cards.
class LabMiniVisual extends StatefulWidget {
  const LabMiniVisual({super.key, required this.type, required this.accent});

  final LabVisualType type;
  final Color accent;

  @override
  State<LabMiniVisual> createState() => _LabMiniVisualState();
}

class _LabMiniVisualState extends State<LabMiniVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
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
    return Container(
      width: double.infinity,
      height: 112,
      decoration: BoxDecoration(
        color: context.isDark
            ? const Color(0xFF070C12)
            : const Color(0xFFEEF4F8),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: palette.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: switch (widget.type) {
            LabVisualType.rateCalculator => _SpreadsheetPainter(
              t: _controller.value,
              accent: widget.accent,
              palette: palette,
            ),
            LabVisualType.securityLabs => _NmapScanPainter(
              t: _controller.value,
              accent: widget.accent,
              palette: palette,
            ),
            LabVisualType.automationTooling => _AutomationPainter(
              t: _controller.value,
              accent: widget.accent,
              palette: palette,
            ),
          },
        ),
      ),
    );
  }
}

class _SpreadsheetPainter extends CustomPainter {
  _SpreadsheetPainter({
    required this.t,
    required this.accent,
    required this.palette,
  });

  final double t;
  final Color accent;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final cols = 4;
    final rows = 4;
    final cellW = (size.width - 28) / cols;
    final cellH = (size.height - 34) / rows;
    final activeRow = 1 + ((t * 3).floor() % 3);

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final rect = Rect.fromLTWH(
          14 + c * cellW,
          20 + r * cellH,
          cellW - 3,
          cellH - 3,
        );
        final isHeader = r == 0;
        final isHighlight = r == activeRow && c == 3;
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(3)),
          Paint()
            ..color = isHighlight
                ? accent.withValues(alpha: 0.34)
                : isHeader
                ? accent.withValues(alpha: 0.16)
                : palette.surface,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(3)),
          Paint()
            ..color = isHighlight ? accent : palette.border
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.8,
        );
        // Tiny bar placeholder inside cell
        final barW = rect.width * (isHeader ? 0.6 : (0.35 + (c * 0.15)));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(rect.left + 6, rect.center.dy - 2, barW, 4),
            const Radius.circular(2),
          ),
          Paint()
            ..color = isHeader || isHighlight
                ? accent.withValues(alpha: 0.9)
                : palette.textMuted.withValues(alpha: 0.45),
        );
      }
    }
    final tp = TextPainter(
      text: TextSpan(
        text: 'PAYHIP // \$15 SHEET v1.0',
        style: AppFonts.monoStyle(
          size: 7.8,
          weight: FontWeight.w700,
          color: accent,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, const Offset(14, 5));
  }

  @override
  bool shouldRepaint(covariant _SpreadsheetPainter old) => old.t != t;
}

class _NmapScanPainter extends CustomPainter {
  _NmapScanPainter({
    required this.t,
    required this.accent,
    required this.palette,
  });

  final double t;
  final Color accent;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final lines = [
      r'$ nmap -sV -sC target.htb',
      '22/tcp   open   ssh      OpenSSH',
      '80/tcp   open   http     nginx',
      '443/tcp  open   ssl/http tls1.3',
    ];
    final visible = 1 + ((t * 5).floor() % lines.length);
    for (int i = 0; i < visible; i++) {
      final isCmd = i == 0;
      final tp = TextPainter(
        text: TextSpan(
          text: lines[i],
          style: AppFonts.monoStyle(
            size: 9.0,
            weight: isCmd ? FontWeight.w700 : FontWeight.w500,
            color: isCmd ? accent : palette.accentSecondary,
            letterSpacing: 0.1,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: math.max(0.0, size.width - 28));
      tp.paint(canvas, Offset(14, 18 + i * 21));
    }

    // Scanning radar bar at bottom
    final barY = size.height - 12;
    canvas.drawLine(
      Offset(14, barY),
      Offset(size.width - 14, barY),
      Paint()
        ..color = palette.borderStrong
        ..strokeWidth = 2,
    );
    final scanX = 14 + ((t * 1.4) % 1.0) * (size.width - 56);
    canvas.drawLine(
      Offset(scanX, barY),
      Offset(scanX + 28, barY),
      Paint()
        ..color = accent
        ..strokeWidth = 2.6,
    );
  }

  @override
  bool shouldRepaint(covariant _NmapScanPainter old) => old.t != t;
}

class _AutomationPainter extends CustomPainter {
  _AutomationPainter({
    required this.t,
    required this.accent,
    required this.palette,
  });

  final double t;
  final Color accent;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    // Stylized PDF dark overlay window
    final docRect = Rect.fromLTWH(16, 16, size.width * 0.48, size.height - 32);
    canvas.drawRRect(
      RRect.fromRectAndRadius(docRect, const Radius.circular(6)),
      Paint()..color = palette.surface,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(docRect, const Radius.circular(6)),
      Paint()
        ..color = accent.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke,
    );
    for (int i = 0; i < 4; i++) {
      final w = docRect.width * (i == 3 ? 0.5 : 0.72);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(docRect.left + 10, docRect.top + 14 + i * 15, w, 5),
          const Radius.circular(2.5),
        ),
        Paint()..color = palette.textMuted.withValues(alpha: 0.45),
      );
    }

    // PixelSearch crosshair target on right
    final cx = size.width * 0.79;
    final cy = size.height * 0.50;
    final dx = math.sin(t * math.pi * 2) * 16;
    final dy = math.cos(t * math.pi * 4) * 10;
    final target = Offset(cx + dx, cy + dy);

    canvas.drawCircle(
      target,
      16,
      Paint()
        ..color = accent.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawCircle(target, 3.5, Paint()..color = palette.accentAmber);
    canvas.drawLine(
      Offset(target.dx - 22, target.dy),
      Offset(target.dx + 22, target.dy),
      Paint()
        ..color = accent.withValues(alpha: 0.65)
        ..strokeWidth = 1,
    );
    canvas.drawLine(
      Offset(target.dx, target.dy - 22),
      Offset(target.dx, target.dy + 22),
      Paint()
        ..color = accent.withValues(alpha: 0.65)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _AutomationPainter old) => old.t != t;
}

/// Animated 5-axis Engineering Domain Radar Chart.
class EngineeringRadarChart extends StatelessWidget {
  const EngineeringRadarChart({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, progress, _) {
        return AspectRatio(
          aspectRatio: 1.08,
          child: CustomPaint(
            painter: _RadarPainter(
              metrics: ProfileData.radarMetrics,
              progress: progress,
              palette: palette,
            ),
          ),
        );
      },
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({
    required this.metrics,
    required this.progress,
    required this.palette,
  });

  final List<RadarMetric> metrics;
  final double progress;
  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2 + 4);
    final maxR = math.min(size.width, size.height) * 0.34;
    final count = metrics.length;

    // Concentric pentagon rings
    for (int ring = 1; ring <= 4; ring++) {
      final r = maxR * (ring / 4);
      final path = Path();
      for (int i = 0; i < count; i++) {
        final angle = -math.pi / 2 + (i * math.pi * 2 / count);
        final pt = Offset(
          center.dx + math.cos(angle) * r,
          center.dy + math.sin(angle) * r,
        );
        if (i == 0) {
          path.moveTo(pt.dx, pt.dy);
        } else {
          path.lineTo(pt.dx, pt.dy);
        }
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..color = palette.borderStrong.withValues(
            alpha: ring == 4 ? 0.6 : 0.32,
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0,
      );
    }

    // Spokes + labels
    final dataPath = Path();
    final vertexPoints = <Offset>[];
    for (int i = 0; i < count; i++) {
      final angle = -math.pi / 2 + (i * math.pi * 2 / count);
      final outer = Offset(
        center.dx + math.cos(angle) * maxR,
        center.dy + math.sin(angle) * maxR,
      );
      canvas.drawLine(
        center,
        outer,
        Paint()
          ..color = palette.borderStrong.withValues(alpha: 0.35)
          ..strokeWidth = 1,
      );

      final v = metrics[i].value * progress;
      final pt = Offset(
        center.dx + math.cos(angle) * (maxR * v),
        center.dy + math.sin(angle) * (maxR * v),
      );
      vertexPoints.add(pt);
      if (i == 0) {
        dataPath.moveTo(pt.dx, pt.dy);
      } else {
        dataPath.lineTo(pt.dx, pt.dy);
      }

      // Outer label
      final labelR = maxR + 28;
      final lPos = Offset(
        center.dx + math.cos(angle) * labelR,
        center.dy + math.sin(angle) * labelR,
      );
      final tp = TextPainter(
        text: TextSpan(
          text: metrics[i].shortLabel,
          style: AppFonts.monoStyle(
            size: 9.8,
            weight: FontWeight.w700,
            color: palette.textSecondary,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(lPos.dx - tp.width / 2, lPos.dy - tp.height / 2));
    }
    dataPath.close();

    canvas.drawPath(
      dataPath,
      Paint()..color = palette.accent.withValues(alpha: 0.22),
    );
    canvas.drawPath(
      dataPath,
      Paint()
        ..color = palette.accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    for (final pt in vertexPoints) {
      canvas.drawCircle(pt, 4.2, Paint()..color = palette.accent);
      canvas.drawCircle(pt, 2.0, Paint()..color = palette.surface);
    }
  }

  @override
  bool shouldRepaint(covariant _RadarPainter old) => old.progress != progress;
}

/// Animated semicircular arc gauge for Academic Goal / GPA target.
class GpaArcGauge extends StatelessWidget {
  const GpaArcGauge({super.key, required this.ratio});

  final double ratio;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: ratio),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: 148,
          height: 102,
          child: CustomPaint(
            painter: _ArcGaugePainter(
              value: value,
              trackColor: palette.borderStrong.withValues(alpha: 0.45),
              activeColor: palette.accentSecondary,
            ),
            child: Align(
              alignment: const Alignment(0, 0.48),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '> 3.5',
                    style: AppFonts.displayStyle(
                      size: 24,
                      color: palette.textPrimary,
                    ),
                  ),
                  Text(
                    'GPA TARGET / 4.0',
                    style: AppFonts.monoStyle(
                      size: 8.6,
                      color: palette.accentSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ArcGaugePainter extends CustomPainter {
  _ArcGaugePainter({
    required this.value,
    required this.trackColor,
    required this.activeColor,
  });

  final double value;
  final Color trackColor;
  final Color activeColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(12, 12, size.width - 24, size.width - 24);
    canvas.drawArc(
      rect,
      math.pi,
      math.pi,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      rect,
      math.pi,
      math.pi * value.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ArcGaugePainter old) => old.value != value;
}

/// Circular progress ring for spoken languages.
class LanguageRing extends StatelessWidget {
  const LanguageRing({
    super.key,
    required this.progress,
    required this.color,
    required this.label,
  });

  final double progress;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: progress),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) {
        return SizedBox(
          width: 72,
          height: 72,
          child: CustomPaint(
            painter: _RingPainter(
              value: value,
              trackColor: palette.borderStrong.withValues(alpha: 0.4),
              color: color,
            ),
            child: Center(
              child: Text(
                label,
                style: AppFonts.monoStyle(
                  size: 11.5,
                  weight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.trackColor,
    required this.color,
  });

  final double value;
  final Color trackColor;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final inner = rect.deflate(6);
    canvas.drawArc(
      inner,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5,
    );
    canvas.drawArc(
      inner,
      -math.pi / 2,
      math.pi * 2 * value.clamp(0.0, 1.0),
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) => old.value != value;
}
