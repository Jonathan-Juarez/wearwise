import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_color.dart';

// Propaga el estado del efecto vidrio sin acoplar cada widget al provider.
class GlassScope extends InheritedWidget {
  final bool enabled;
  const GlassScope({super.key, required this.enabled, required super.child});

  static bool isEnabled(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GlassScope>()?.enabled ?? false;

  @override
  bool updateShouldNotify(covariant GlassScope oldWidget) => enabled != oldWidget.enabled;
}

// Superficie flotante unificada: opaca en modo ligero, vidrio real al activar.
class GlassSurface extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? padding;
  final BoxConstraints? constraints;
  final double? width;
  final double? height;

  const GlassSurface({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.padding,
    this.constraints,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final glass = GlassScope.isEnabled(context);
    final inner = Container(
      width: width,
      height: height,
      constraints: constraints,
      padding: padding,
      decoration: AppColor.glassDecoration(context, borderRadius: borderRadius, glassEnabled: glass),
      child: child,
    );
    // Mantener el mismo arbol con capa blur opcional evita perder estado del hijo al alternar vidrio.
    return ClipRRect(
      borderRadius: borderRadius,
      child: Stack(
        children: [
          glass
              ? Positioned.fill(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: AppColor.glassBlur, sigmaY: AppColor.glassBlur),
                    child: const ColoredBox(color: Colors.transparent),
                  ),
                )
              : const SizedBox.shrink(),
          inner,
        ],
      ),
    );
  }
}
