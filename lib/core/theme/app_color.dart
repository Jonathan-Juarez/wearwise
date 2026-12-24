import 'package:flutter/material.dart';

// Tokens de color y glassmorphism unificados para temas claro y oscuro.
class AppColor {
  static const double glassBlur = 14;

  static const Color primaryLight = Color(0xFF1D6FD6);
  static const Color primaryDark = Color(0xFF4B96E8);
  static const Color errorLight = Color(0xFFB42318);
  static const Color errorDark = Color(0xFFF97066);
  static const Color warnLight = Color(0xFF9A4A08);
  static const Color warnDark = Color(0xFFF2B25C);
  static const Color okLight = Color(0xFF157347);
  static const Color okDark = Color(0xFF4ADE80);
  static const Color white = Color(0xFFFFFFFF);

  static bool isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  static Color primary(BuildContext context) => Theme.of(context).colorScheme.primary;
  static Color warn(BuildContext context) => isDark(context) ? warnDark : warnLight;
  static Color ok(BuildContext context) => isDark(context) ? okDark : okLight;
  static Color error(BuildContext context) => Theme.of(context).colorScheme.error;

  static Color glassBg(BuildContext context, {bool glassEnabled = false}) {
    final dark = isDark(context);
    if (!glassEnabled) return dark ? const Color(0xFF0E1A2C) : const Color(0xFFFFFFFF);
    return dark ? const Color(0x85111A27) : const Color(0xCCFFFFFF);
  }

  static Color glassStroke(BuildContext context) =>
      isDark(context) ? const Color(0x24FFFFFF) : const Color(0x38475569);

  static Color glassBarrierColor(BuildContext context) =>
      isDark(context) ? const Color(0x7300060F) : const Color(0x4714202E);

  static Color tonalBg(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06);

  static Color tonalBorder(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.16);

  static Color navActiveBg(BuildContext context) =>
      primary(context).withValues(alpha: isDark(context) ? 0.20 : 0.14);

  static Color navActiveBorder(BuildContext context) =>
      primary(context).withValues(alpha: isDark(context) ? 0.30 : 0.24);

  static Color navActiveFg(BuildContext context) =>
      isDark(context) ? const Color(0xFF7CB7F5) : primaryLight;

  static BoxDecoration glassDecoration(
    BuildContext context, {
    BorderRadius? borderRadius,
    bool glassEnabled = false,
  }) {
    final dark = isDark(context);
    if (!glassEnabled) {
      return BoxDecoration(
        color: glassBg(context),
        borderRadius: borderRadius ?? BorderRadius.circular(24),
        border: Border.all(color: glassStroke(context)),
      );
    }
    return BoxDecoration(
      borderRadius: borderRadius ?? BorderRadius.circular(24),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dark
            ? const [Color(0x94142032), Color(0x780D1522)]
            : const [Color(0xCCFFFFFF), Color(0xA8F4F7FB)],
      ),
      border: Border.all(color: glassStroke(context)),
      boxShadow: [
        BoxShadow(
          color: dark ? const Color(0x61000000) : const Color(0x1F173B67),
          blurRadius: 28,
          offset: const Offset(0, 12),
        ),
      ],
    );
  }

  static Color backgroundSolid(BuildContext context) =>
      isDark(context) ? const Color(0xFF06101F) : const Color(0xFFEEF1F6);

  static BoxDecoration backgroundGradient(BuildContext context) {
    final dark = isDark(context);
    return BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dark
            ? const [Color(0xFF010915), Color(0xFF06182E)]
            : const [Color(0xFFEEF1F6), Color(0xFFE2E8F1)],
      ),
    );
  }

  static Color parseHex(String hex, [Color fallback = const Color(0xFF888888)]) {
    final clean = hex.replaceFirst('#', '');
    if (clean.length != 6) return fallback;
    final val = int.tryParse(clean, radix: 16);
    if (val == null) return fallback;
    return Color(0xFF000000 | val);
  }
}
