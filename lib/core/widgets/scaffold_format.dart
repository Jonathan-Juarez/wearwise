import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_color.dart';
import '../theme/app_icon.dart';

// Boton circular glass 40x40 para abrir el Drawer en la esquina superior izquierda.
class GlassMenuButton extends StatelessWidget {
  final VoidCallback onPressed;
  const GlassMenuButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: AppColor.glassBlur, sigmaY: AppColor.glassBlur),
          child: Container(
            width: 40, height: 40,
            decoration: AppColor.glassDecoration(context, borderRadius: BorderRadius.circular(999)),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: const Center(child: AppIcon(AppIcon.menu, size: 20)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Fondo global con degradado diagonal sutil y resplandor radial de acento.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final dark = AppColor.isDark(context);
    final glowColor = AppColor.primary(context).withValues(alpha: dark ? 0.08 : 0.04);
    return DecoratedBox(
      decoration: AppColor.backgroundGradient(context),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0.7, -0.95),
                  radius: 1.1,
                  colors: [glowColor, glowColor.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
