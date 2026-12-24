import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'app_color.dart';

class GlobalTheme {
  static ThemeData light({bool glassEnabled = false}) => _build(Brightness.light, glassEnabled: glassEnabled);
  static ThemeData dark({bool glassEnabled = false}) => _build(Brightness.dark, glassEnabled: glassEnabled);

  static ThemeData _build(Brightness brightness, {bool glassEnabled = false}) {
    final isDark = brightness == Brightness.dark;
    final primary = isDark ? AppColor.primaryDark : AppColor.primaryLight;
    final surface = isDark ? const Color(0xFF0A1424) : const Color(0xFFF3F6FA);
    final onSurface = isDark ? const Color(0xFFEEF3F9) : const Color(0xFF14202E);
    final onSurfaceVariant = isDark ? const Color(0xFFA7B8C9) : const Color(0xFF46586B);
    final error = isDark ? AppColor.errorDark : AppColor.errorLight;

    final scheme = ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: AppColor.white,
      secondary: onSurfaceVariant,
      onSecondary: surface,
      error: error,
      onError: AppColor.white,
      surface: surface,
      onSurface: onSurface,
      onSurfaceVariant: onSurfaceVariant,
      outline: isDark ? const Color(0xFF22344A) : const Color(0xFFD3DCE7),
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: onSurface.withValues(alpha: 0.16)),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: Colors.transparent,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: CupertinoPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        },
      ),
      dividerTheme: DividerThemeData(
        color: onSurface.withValues(alpha: 0.12),
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: (!isDark && glassEnabled)
            ? const Color(0x80FFFFFF)
            : onSurface.withValues(alpha: 0.06),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: inputBorder.copyWith(
          borderSide: BorderSide(color: error),
        ),
      ),
      textTheme: TextTheme(
        headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: onSurface, height: 1.25),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: onSurface, height: 1.3),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: onSurface, height: 1.5),
        bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: onSurfaceVariant, height: 1.4),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: onSurface),
      ),
    );
  }
}

class SmoothScrollBehavior extends ScrollBehavior {
  const SmoothScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => const BouncingScrollPhysics();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) => child;
}
