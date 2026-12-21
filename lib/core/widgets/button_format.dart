import 'package:flutter/material.dart';
import '../theme/app_color.dart';

enum ButtonKind { primary, secondary, text, danger }

// Boton unificado con jerarquia adaptativa claro/oscuro.
class ButtonFormat extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final ButtonKind kind;
  final Widget? icon;
  final bool loading;
  final bool expand;

  const ButtonFormat({
    super.key, required this.label, this.onPressed,
    this.kind = ButtonKind.primary, this.icon, this.loading = false, this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disabled = onPressed == null || loading;
    final bg = switch (kind) {
      ButtonKind.primary => scheme.onSurface,
      ButtonKind.danger => scheme.error,
      ButtonKind.secondary => AppColor.tonalBg(context),
      ButtonKind.text => Colors.transparent,
    };
    final fg = switch (kind) {
      ButtonKind.primary => scheme.surface,
      ButtonKind.danger => AppColor.white,
      ButtonKind.secondary => scheme.onSurface,
      ButtonKind.text => scheme.onSurface,
    };
    final border = kind == ButtonKind.secondary ? BorderSide(color: AppColor.tonalBorder(context)) : BorderSide.none;

    final child = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading) ...[
          SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: fg)),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          IconTheme(data: IconThemeData(color: fg, size: 18), child: icon!),
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: fg, fontWeight: FontWeight.w600, fontSize: 14))),
      ],
    );

    final button = Material(
      color: disabled ? bg.withValues(alpha: kind == ButtonKind.text ? 0 : 0.45) : bg,
      shape: StadiumBorder(side: border),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: disabled ? null : onPressed,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: child,
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
