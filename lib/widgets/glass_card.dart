import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double opacity;
  final Color? borderColor;
  final Color? tintColor;
  final bool isDark;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.borderRadius = 22,
    this.opacity = 0.14,
    this.borderColor,
    this.tintColor,
    this.isDark = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = tintColor ?? (isDark ? Colors.white : Colors.black);
    final effectiveBorder = borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.black.withValues(alpha: 0.08));

    final inner = Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(borderRadius),
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              borderRadius: BorderRadius.circular(borderRadius),
              onTap: onTap,
              child: Padding(padding: padding, child: child),
            ),
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF10131C).withValues(alpha: (0.45 + opacity).clamp(0.35, 0.92))
            : Colors.white.withValues(alpha: (0.72 + opacity * 0.6).clamp(0.7, 0.95)),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: effectiveBorder, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: baseColor.withValues(alpha: isDark ? 0.03 : 0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: inner,
    );
  }
}
