import 'package:flutter/material.dart';
import '../theme/app_color.dart';
import '../theme/app_spacing.dart';
import 'glass_surface.dart';

// Contenedor glass reutilizable sin BackdropFilter para fluidez en listas.
class ContainerFormat extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  const ContainerFormat({
    super.key, required this.child, this.padding, this.borderRadius, this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? AppSpacing.borderMedium;
    final glass = GlassScope.isEnabled(context);
    final inner = Padding(padding: padding ?? const EdgeInsets.all(AppSpacing.md), child: child);
    return Container(
      decoration: AppColor.glassDecoration(context, borderRadius: radius, glassEnabled: glass),
      clipBehavior: Clip.antiAlias,
      child: Material(
        type: MaterialType.transparency,
        child: onTap == null ? inner : InkWell(onTap: onTap, borderRadius: radius, child: inner),
      ),
    );
  }
}
