import 'package:flutter/material.dart';
import '../models/app_models.dart';
import '../state/app_controller.dart';

class BrandIconWidget extends StatelessWidget {
  final AppController controller;
  final double size;
  final String? overrideShape;
  final bool showGlow;

  const BrandIconWidget({
    super.key,
    required this.controller,
    this.size = 44,
    this.overrideShape,
    this.showGlow = true,
  });

  @override
  Widget build(BuildContext context) {
    final s = controller.settings;
    final shape = overrideShape ?? s.customIconShape;
    final variant = AppIconVariant.all.firstWhere(
      (v) => v.id == s.selectedIconId,
      orElse: () => AppIconVariant.all.first,
    );

    final BorderRadius radius = shape == 'circle'
        ? BorderRadius.circular(size)
        : shape == 'square'
            ? BorderRadius.circular(size * 0.08)
            : BorderRadius.circular(size * 0.24);

    Widget content;
    if (controller.customIconBytes != null) {
      content = Image.memory(
        controller.customIconBytes!,
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    } else if (s.customIconWebDataUrl.isNotEmpty) {
      content = Image.network(
        s.customIconWebDataUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Image.asset(
          variant.assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    } else if (s.customIconUrl.trim().isNotEmpty) {
      content = Image.network(
        s.customIconUrl.trim(),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Image.asset(
          variant.assetPath,
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      );
    } else {
      content = Image.asset(
        variant.assetPath,
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: showGlow
            ? [
                BoxShadow(
                  color: Color(s.accentColorValue).withValues(alpha: 0.35),
                  blurRadius: size * 0.35,
                  offset: const Offset(0, 4),
                ),
              ]
            : null,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: content,
      ),
    );
  }
}
