import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/app_controller.dart';

class AppBackgroundLayer extends StatefulWidget {
  final AppController controller;
  final Widget child;

  const AppBackgroundLayer({
    super.key,
    required this.controller,
    required this.child,
  });

  static const List<List<Color>> studioGradients = [
    [Color(0xFF0A0C14), Color(0xFF1F1024), Color(0xFF0B0E17)],
    [Color(0xFF050B14), Color(0xFF0E2942), Color(0xFF071321)],
    [Color(0xFF071312), Color(0xFF0D332B), Color(0xFF050D0D)],
    [Color(0xFF140B10), Color(0xFF3A1222), Color(0xFF0D080B)],
    [Color(0xFF12100B), Color(0xFF2D2212), Color(0xFF09090B)],
    [Color(0xFF0E0B1C), Color(0xFF28164D), Color(0xFF0A0812)],
    [Color(0xFF000000), Color(0xFF0A0A0E), Color(0xFF000000)],
    [Color(0xFFF3F5FA), Color(0xFFE3E8F4), Color(0xFFF8FAFC)],
  ];

  @override
  State<AppBackgroundLayer> createState() => _AppBackgroundLayerState();
}

class _AppBackgroundLayerState extends State<AppBackgroundLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.controller.settings;
    final accent = Color(s.accentColorValue);

    Widget bg;
    if (s.amoledBlack && s.darkMode && s.backgroundType == BackgroundType.solidGradient) {
      bg = Container(color: Colors.black);
    } else {
      switch (s.backgroundType) {
        case BackgroundType.proWallpaper:
          final wall = ProWallpaper.all.firstWhere(
            (w) => w.id == s.backgroundWallpaperId,
            orElse: () => ProWallpaper.all.first,
          );
          bg = Image.asset(
            wall.assetPath,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          );
          break;

        case BackgroundType.liveShader:
          bg = AnimatedBuilder(
            animation: _anim,
            builder: (_, _) => CustomPaint(
              painter: _LiveShaderPainter(
                style: s.backgroundShaderId,
                t: _anim.value,
                accent: accent,
                darkMode: s.darkMode,
              ),
              size: Size.infinite,
            ),
          );
          break;

        case BackgroundType.internetUrl:
          if (s.backgroundUrl.trim().isEmpty) {
            bg = _fallbackGradient(s);
          } else {
            bg = Image.network(
              s.backgroundUrl.trim(),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              loadingBuilder: (ctx, child, progress) {
                if (progress == null) return child;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    _fallbackGradient(s),
                    const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ],
                );
              },
              errorBuilder: (_, _, _) => _fallbackGradient(s),
            );
          }
          break;

        case BackgroundType.localGallery:
          if (widget.controller.customBgBytes != null) {
            bg = Image.memory(
              widget.controller.customBgBytes!,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
            );
          } else if (s.backgroundWebDataUrl.isNotEmpty) {
            bg = Image.network(
              s.backgroundWebDataUrl,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, _, _) => _fallbackGradient(s),
            );
          } else {
            bg = _fallbackGradient(s);
          }
          break;

        case BackgroundType.solidGradient:
          bg = _fallbackGradient(s);
          break;
      }
    }

    final scrimColor = s.darkMode
        ? Colors.black.withValues(alpha: s.amoledBlack ? 0.72 : s.backgroundDim)
        : Colors.white.withValues(alpha: (s.backgroundDim * 0.6).clamp(0.1, 0.55));

    return Stack(
      fit: StackFit.expand,
      children: [
        bg,
        if (s.backgroundBlur > 0.4)
          BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: s.backgroundBlur,
              sigmaY: s.backgroundBlur,
            ),
            child: const SizedBox.expand(),
          ),
        Container(color: scrimColor),
        widget.child,
      ],
    );
  }

  Widget _fallbackGradient(AppSettings s) {
    final idx = s.backgroundGradientIndex.clamp(
      0,
      AppBackgroundLayer.studioGradients.length - 1,
    );
    final colors = s.darkMode
        ? AppBackgroundLayer.studioGradients[idx]
        : AppBackgroundLayer.studioGradients.last;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
    );
  }
}

class _LiveShaderPainter extends CustomPainter {
  final LiveShaderStyle style;
  final double t;
  final Color accent;
  final bool darkMode;

  _LiveShaderPainter({
    required this.style,
    required this.t,
    required this.accent,
    required this.darkMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..color = darkMode ? const Color(0xFF070910) : const Color(0xFFF2F5FA);
    canvas.drawRect(Offset.zero & size, basePaint);

    final phase = t * 2 * pi;

    switch (style) {
      case LiveShaderStyle.aurora:
        _paintOrb(
          canvas,
          size,
          Offset(
            size.width * (0.3 + 0.22 * sin(phase)),
            size.height * (0.28 + 0.1 * cos(phase)),
          ),
          size.width * 0.72,
          accent.withValues(alpha: 0.36),
        );
        _paintOrb(
          canvas,
          size,
          Offset(
            size.width * (0.72 + 0.18 * cos(phase * 1.1)),
            size.height * (0.65 + 0.14 * sin(phase * 0.9)),
          ),
          size.width * 0.68,
          const Color(0xFF22D3EE).withValues(alpha: 0.25),
        );
        _paintOrb(
          canvas,
          size,
          Offset(
            size.width * (0.45 + 0.2 * sin(phase + 1.8)),
            size.height * (0.5 + 0.12 * cos(phase + 0.8)),
          ),
          size.width * 0.55,
          const Color(0xFF9333EA).withValues(alpha: 0.22),
        );
        break;

      case LiveShaderStyle.starfield:
        final rng = Random(42);
        for (int i = 0; i < 95; i++) {
          final sx = rng.nextDouble() * size.width;
          final baseY = rng.nextDouble() * size.height;
          final speed = 0.3 + rng.nextDouble() * 0.7;
          final sy = (baseY - t * size.height * speed) % size.height;
          final r = 0.8 + rng.nextDouble() * 1.8;
          final alpha = 0.3 + 0.6 * (0.5 + 0.5 * sin(phase * 2 + i));
          canvas.drawCircle(
            Offset(sx, sy < 0 ? sy + size.height : sy),
            r,
            Paint()..color = Colors.white.withValues(alpha: alpha),
          );
        }
        _paintOrb(
          canvas,
          size,
          Offset(size.width * 0.5, size.height * 0.35),
          size.width * 0.75,
          accent.withValues(alpha: 0.18),
        );
        break;

      case LiveShaderStyle.particles:
        final rng = Random(99);
        for (int i = 0; i < 28; i++) {
          final bx = rng.nextDouble() * size.width;
          final by = rng.nextDouble() * size.height;
          final dx = bx + 28 * sin(phase + i);
          final dy = (by - t * size.height * (0.2 + (i % 4) * 0.1)) % size.height;
          final radius = 8.0 + (i % 6) * 8.0;
          final col = i.isEven ? accent : const Color(0xFF38BDF8);
          canvas.drawCircle(
            Offset(dx, dy < 0 ? dy + size.height : dy),
            radius,
            Paint()
              ..color = col.withValues(alpha: 0.14)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
          );
        }
        break;

      case LiveShaderStyle.waves:
        for (int w = 0; w < 4; w++) {
          final path = Path();
          final baseH = size.height * (0.38 + w * 0.13);
          path.moveTo(0, size.height);
          for (double x = 0; x <= size.width; x += 12) {
            final y = baseH +
                sin((x / size.width) * 2 * pi * (1.2 + w * 0.3) + phase + w) *
                    (24 + w * 6);
            path.lineTo(x, y);
          }
          path.lineTo(size.width, size.height);
          path.close();
          canvas.drawPath(
            path,
            Paint()..color = accent.withValues(alpha: 0.08 + w * 0.04),
          );
        }
        break;

      case LiveShaderStyle.embers:
        _paintOrb(
          canvas,
          size,
          Offset(size.width * 0.5, size.height * 0.95),
          size.width * 0.85,
          const Color(0xFFFB923C).withValues(alpha: 0.25),
        );
        final rng = Random(7);
        for (int i = 0; i < 45; i++) {
          final bx = rng.nextDouble() * size.width;
          final by = rng.nextDouble() * size.height;
          final dy = (by - t * size.height * (0.5 + rng.nextDouble() * 0.5)) % size.height;
          final dx = bx + sin(phase * 2 + i) * 14;
          canvas.drawCircle(
            Offset(dx, dy < 0 ? dy + size.height : dy),
            1.4 + rng.nextDouble() * 2.2,
            Paint()..color = const Color(0xFFFBBF24).withValues(alpha: 0.55),
          );
        }
        break;
    }
  }

  void _paintOrb(Canvas canvas, Size size, Offset center, double radius, Color color) {
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0.0)],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _LiveShaderPainter oldDelegate) =>
      oldDelegate.t != t || oldDelegate.style != style || oldDelegate.accent != accent;
}
