import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_models.dart';

class TimerFaceDisplay extends StatefulWidget {
  final TimerFaceStyle style;
  final double progress;
  final String formattedTime;
  final String phaseLabel;
  final String finishTimeLabel;
  final Color accentColor;
  final bool isRunning;
  final bool isBreak;
  final bool isDark;
  final bool isAr;
  final bool breathingGuideEnabled;

  const TimerFaceDisplay({
    super.key,
    required this.style,
    required this.progress,
    required this.formattedTime,
    required this.phaseLabel,
    required this.finishTimeLabel,
    required this.accentColor,
    required this.isRunning,
    required this.isBreak,
    required this.isDark,
    required this.isAr,
    this.breathingGuideEnabled = true,
  });

  @override
  State<TimerFaceDisplay> createState() => _TimerFaceDisplayState();
}

class _TimerFaceDisplayState extends State<TimerFaceDisplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = widget.isDark ? Colors.white : const Color(0xFF0F172A);
    switch (widget.style) {
      case TimerFaceStyle.neonRing:
        return SizedBox(
          width: 252,
          height: 252,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(252, 252),
                painter: _NeonRingPainter(
                  progress: widget.progress,
                  accent: widget.accentColor,
                  isDark: widget.isDark,
                  isRunning: widget.isRunning,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: widget.accentColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: widget.accentColor.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      widget.phaseLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: widget.accentColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      widget.formattedTime,
                      style: TextStyle(
                        fontFamily: 'IBMPlexMono',
                        fontSize: 54,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                        letterSpacing: 1.5,
                        height: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 14,
                        color: textColor.withValues(alpha: 0.55),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        widget.finishTimeLabel,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: textColor.withValues(alpha: 0.68),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        );

      case TimerFaceStyle.flipClock:
        final parts = widget.formattedTime.split(':');
        final left = parts.isNotEmpty ? parts[0] : '25';
        final right = parts.length > 1 ? parts[1] : '00';
        return SizedBox(
          width: 310,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.phaseLabel,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: widget.accentColor,
                ),
              ),
              const SizedBox(height: 16),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _FlipCardDigit(
                      value: left,
                      accent: widget.accentColor,
                      isDark: widget.isDark,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Column(
                        children: [
                          _dot(widget.accentColor),
                          const SizedBox(height: 14),
                          _dot(widget.accentColor),
                        ],
                      ),
                    ),
                    _FlipCardDigit(
                      value: right,
                      accent: widget.accentColor,
                      isDark: widget.isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: widget.progress,
                  minHeight: 7,
                  backgroundColor: textColor.withValues(alpha: 0.12),
                  valueColor: AlwaysStoppedAnimation(widget.accentColor),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.finishTimeLabel,
                style: TextStyle(
                  fontSize: 12.5,
                  color: textColor.withValues(alpha: 0.68),
                ),
              ),
            ],
          ),
        );

      case TimerFaceStyle.ultraMinimal:
        return SizedBox(
          height: 250,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.phaseLabel,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: widget.accentColor,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Text(
                  widget.formattedTime,
                  style: TextStyle(
                    fontFamily: 'IBMPlexMono',
                    fontSize: 78,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                    height: 1.0,
                    shadows: [
                      Shadow(
                        color: widget.accentColor.withValues(alpha: 0.3),
                        blurRadius: 28,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: 190,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: widget.progress,
                    minHeight: 4,
                    backgroundColor: textColor.withValues(alpha: 0.12),
                    valueColor: AlwaysStoppedAnimation(widget.accentColor),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                widget.finishTimeLabel,
                style: TextStyle(
                  fontSize: 13,
                  color: textColor.withValues(alpha: 0.68),
                ),
              ),
            ],
          ),
        );

      case TimerFaceStyle.breathingOrb:
        return AnimatedBuilder(
          animation: _pulse,
          builder: (_, _) {
            final cycle = _pulse.value; // 0..1 over 8s
            final breathScale = 0.88 + 0.14 * (0.5 - 0.5 * cos(cycle * 2 * pi));
            String breathCue = '';
            if (widget.isBreak && widget.breathingGuideEnabled) {
              if (cycle < 0.45) {
                breathCue = widget.isAr ? 'شهيق عميق...' : 'Inhale slowly...';
              } else if (cycle < 0.6) {
                breathCue = widget.isAr ? 'احتفظ بالنفس...' : 'Hold...';
              } else {
                breathCue = widget.isAr ? 'زفير مريح...' : 'Exhale gently...';
              }
            }
            return SizedBox(
              width: 280,
              height: 280,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Transform.scale(
                    scale: widget.isRunning || widget.isBreak ? breathScale : 0.94,
                    child: Container(
                      width: 230,
                      height: 230,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            widget.accentColor.withValues(alpha: 0.38),
                            widget.accentColor.withValues(alpha: 0.10),
                            Colors.transparent,
                          ],
                        ),
                        border: Border.all(
                          color: widget.accentColor.withValues(alpha: 0.55),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        breathCue.isNotEmpty ? breathCue : widget.phaseLabel,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: widget.accentColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          widget.formattedTime,
                          style: TextStyle(
                            fontFamily: 'IBMPlexMono',
                            fontSize: 52,
                            fontWeight: FontWeight.w700,
                            color: textColor,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.finishTimeLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: textColor.withValues(alpha: 0.65),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
    }
  }

  Widget _dot(Color c) => Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(color: c, shape: BoxShape.circle),
      );
}

class _FlipCardDigit extends StatelessWidget {
  final String value;
  final Color accent;
  final bool isDark;

  const _FlipCardDigit({
    required this.value,
    required this.accent,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF151926) : Colors.white;
    final fg = isDark ? Colors.white : const Color(0xFF0F172A);
    return Container(
      width: 118,
      height: 126,
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.32), width: 1.3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: 'IBMPlexMono',
              fontSize: 60,
              fontWeight: FontWeight.w700,
              color: fg,
              height: 1.0,
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            child: Container(
              height: 1.6,
              color: isDark
                  ? Colors.black.withValues(alpha: 0.55)
                  : Colors.black.withValues(alpha: 0.12),
            ),
          ),
        ],
      ),
    );
  }
}

class _NeonRingPainter extends CustomPainter {
  final double progress;
  final Color accent;
  final bool isDark;
  final bool isRunning;

  _NeonRingPainter({
    required this.progress,
    required this.accent,
    required this.isDark,
    required this.isRunning,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.43;

    // 60 precision tick marks
    for (int i = 0; i < 60; i++) {
      final ang = (i / 60) * 2 * pi - pi / 2;
      final isMajor = i % 5 == 0;
      final rIn = radius - (isMajor ? 18 : 13);
      final rOut = radius - 9;
      final p1 = Offset(center.dx + cos(ang) * rIn, center.dy + sin(ang) * rIn);
      final p2 = Offset(center.dx + cos(ang) * rOut, center.dy + sin(ang) * rOut);
      final alpha = (i / 60 <= progress)
          ? (isMajor ? 0.85 : 0.45)
          : (isDark ? 0.15 : 0.12);
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = (i / 60 <= progress ? accent : (isDark ? Colors.white : Colors.black))
              .withValues(alpha: alpha)
          ..strokeWidth = isMajor ? 2.0 : 1.1
          ..strokeCap = StrokeCap.round,
      );
    }

    // Track ring
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = (isDark ? Colors.white : Colors.black).withValues(alpha: 0.10)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 10,
    );

    if (progress > 0.002) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final sweep = 2 * pi * progress.clamp(0.0, 1.0);

      // Glow layer
      canvas.drawArc(
        rect,
        -pi / 2,
        sweep,
        false,
        Paint()
          ..color = accent.withValues(alpha: isRunning ? 0.42 : 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 16
          ..strokeCap = StrokeCap.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );

      // Main crisp arc
      canvas.drawArc(
        rect,
        -pi / 2,
        sweep,
        false,
        Paint()
          ..shader = SweepGradient(
            startAngle: -pi / 2,
            endAngle: 1.5 * pi,
            colors: [
              accent,
              Color.lerp(accent, Colors.white, 0.28)!,
              accent,
            ],
          ).createShader(rect)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 10
          ..strokeCap = StrokeCap.round,
      );

      // Leading beacon dot
      final tipAng = -pi / 2 + sweep;
      final tip = Offset(center.dx + cos(tipAng) * radius, center.dy + sin(tipAng) * radius);
      canvas.drawCircle(tip, 6.5, Paint()..color = Colors.white);
      canvas.drawCircle(tip, 4, Paint()..color = accent);
    }
  }

  @override
  bool shouldRepaint(covariant _NeonRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accent != accent ||
      oldDelegate.isRunning != isRunning ||
      oldDelegate.isDark != isDark;
}
