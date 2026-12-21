import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_color.dart';
import '../theme/app_spacing.dart';
import 'button_format.dart';

// Dialogo modal glass reservado para confirmar acciones.
Future<bool?> showDialogFormat({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool isDanger = false,
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: AppColor.glassBarrierColor(context),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: AppColor.glassBlur, sigmaY: AppColor.glassBlur),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            decoration: AppColor.glassDecoration(ctx),
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontSize: 18)),
                const SizedBox(height: AppSpacing.sm),
                Text(message, style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: Theme.of(ctx).colorScheme.onSurfaceVariant)),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: ButtonFormat(
                        label: cancelLabel,
                        kind: ButtonKind.secondary,
                        expand: true,
                        onPressed: () => Navigator.of(ctx).pop(false),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ButtonFormat(
                        label: confirmLabel,
                        kind: isDanger ? ButtonKind.danger : ButtonKind.primary,
                        expand: true,
                        onPressed: () => Navigator.of(ctx).pop(true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
