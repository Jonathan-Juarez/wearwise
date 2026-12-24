import 'package:flutter/material.dart';
import '../theme/app_color.dart';
import '../theme/app_icon.dart';
import '../theme/app_spacing.dart';
import 'glass_surface.dart';

// Panel deslizable glass para formularios, detalles y selectores.
Future<T?> showBottomSheetFormat<T>({
  required BuildContext context,
  required String title,
  required Widget Function(BuildContext context) builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColor.glassBarrierColor(context),
    builder: (ctx) {
      final bottomInset = MediaQuery.viewInsetsOf(ctx).bottom;
      return Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: GlassSurface(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.88),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(ctx).colorScheme.onSurface.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Row(
                  children: [
                    Expanded(child: Text(title, style: Theme.of(ctx).textTheme.titleMedium?.copyWith(fontSize: 18))),
                    IconButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      icon: const AppIcon(AppIcon.close, size: 20),
                      tooltip: 'Cerrar panel',
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: builder(ctx),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
