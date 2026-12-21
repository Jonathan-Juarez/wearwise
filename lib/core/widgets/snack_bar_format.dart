import 'dart:async';
import 'package:flutter/material.dart';
import '../../main.dart';
import '../theme/app_color.dart';
import '../theme/app_icon.dart';
import '../theme/app_spacing.dart';

// Toast superior en Overlay raiz para verse incluso sobre BottomSheetFormat y DialogFormat.
class SnackBarFormat {
  static OverlayEntry? _entry;
  static Timer? _timer;

  void show(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    final overlay = rootNavigatorKey.currentState?.overlay ??
        Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    _timer?.cancel();
    _entry?.remove();

    final bg = isError ? AppColor.error(context) : AppColor.primary(context);
    _entry = OverlayEntry(
      builder: (_) => Positioned(
        top: 10,
        left: 16,
        right: 16,
        child: SafeArea(
          bottom: false,
          child: IgnorePointer(
            child: Material(
              color: Colors.transparent,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppSpacing.borderMedium,
                ),
                child: Row(
                  children: [
                    AppIcon(
                      isError ? AppIcon.warning : AppIcon.check,
                      color: AppColor.white,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        message,
                        style: const TextStyle(color: AppColor.white, fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    overlay.insert(_entry!);
    _timer = Timer(const Duration(milliseconds: 4000), () {
      _entry?.remove();
      _entry = null;
    });
  }
}
