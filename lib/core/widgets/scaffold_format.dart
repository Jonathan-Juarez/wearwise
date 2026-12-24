import 'package:flutter/material.dart';
import '../theme/app_color.dart';
import '../theme/app_icon.dart';
import 'glass_surface.dart';

// Boton circular 40x40 para abrir el Drawer en la esquina superior izquierda.
class GlassMenuButton extends StatelessWidget {
  final VoidCallback onPressed;
  const GlassMenuButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GlassSurface(
        width: 40,
        height: 40,
        borderRadius: BorderRadius.circular(999),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: const Center(child: AppIcon(AppIcon.menu, size: 20)),
          ),
        ),
      ),
    );
  }
}

// Fondo global plano en modo ligero y degradado con resplandor en modo vidrio.
class AppBackground extends StatelessWidget {
  final Widget child;
  const AppBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final glass = GlassScope.isEnabled(context);
    final dark = AppColor.isDark(context);
    final glowColor = AppColor.primary(context).withValues(alpha: dark ? 0.08 : 0.04);
    // Mantener siempre el mismo arbol evita desmontar Scaffold/PageView al alternar vidrio.
    return DecoratedBox(
      decoration: glass
          ? AppColor.backgroundGradient(context)
          : BoxDecoration(color: AppColor.backgroundSolid(context)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          glass
              ? IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.7, -0.95),
                        radius: 1.1,
                        colors: [glowColor, glowColor.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
          child,
        ],
      ),
    );
  }
}
