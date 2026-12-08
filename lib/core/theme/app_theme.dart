import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app_colors.dart';

class NookTheme {
  const NookTheme._();

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: NookColors.navy,
      onPrimary: NookColors.cream,
      primaryContainer: NookColors.lime,
      onPrimaryContainer: NookColors.ink,
      secondary: NookColors.periwinkle,
      onSecondary: NookColors.ink,
      secondaryContainer: NookColors.mist,
      onSecondaryContainer: NookColors.navy,
      tertiary: NookColors.terracotta,
      onTertiary: NookColors.cream,
      surface: NookColors.cream,
      onSurface: NookColors.ink,
      surfaceContainerHighest: NookColors.paper,
      outline: NookColors.line,
      outlineVariant: NookColors.line,
      error: NookColors.terracotta,
    );
    return _build(scheme, Brightness.light);
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: NookColors.periwinkle,
      onPrimary: NookColors.nightBg,
      primaryContainer: NookColors.navy,
      onPrimaryContainer: NookColors.nightInk,
      secondary: NookColors.lime,
      onSecondary: NookColors.nightBg,
      secondaryContainer: NookColors.nightSurface,
      onSecondaryContainer: NookColors.nightInk,
      tertiary: NookColors.terracotta,
      onTertiary: NookColors.nightBg,
      surface: NookColors.nightBg,
      onSurface: NookColors.nightInk,
      surfaceContainerHighest: NookColors.nightSurface,
      outline: NookColors.nightLine,
      outlineVariant: NookColors.nightLine,
      error: NookColors.terracotta,
    );
    return _build(scheme, Brightness.dark);
  }

  static ThemeData _build(ColorScheme scheme, Brightness brightness) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      brightness: brightness,
      fontFamily: 'Kanit',
      splashFactory: InkSparkle.splashFactory,
    );

    final text = TextTheme(
      displayLarge: const TextStyle(
        fontSize: 46,
        height: 1.02,
        fontWeight: FontWeight.w600,
        letterSpacing: -1.2,
      ),
      displayMedium: const TextStyle(
        fontSize: 34,
        height: 1.08,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.8,
      ),
      headlineMedium: const TextStyle(
        fontSize: 25,
        height: 1.15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
      ),
      titleLarge: const TextStyle(
        fontSize: 19,
        height: 1.2,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      titleMedium: const TextStyle(
        fontSize: 15.5,
        height: 1.25,
        fontWeight: FontWeight.w500,
      ),
      bodyLarge: const TextStyle(
        fontSize: 15.5,
        height: 1.5,
        fontWeight: FontWeight.w300,
      ),
      bodyMedium: const TextStyle(
        fontSize: 14,
        height: 1.45,
        fontWeight: FontWeight.w300,
      ),
      labelLarge: const TextStyle(
        fontSize: 13.5,
        height: 1.2,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
      ),
      labelSmall: const TextStyle(
        fontSize: 11,
        height: 1.2,
        fontWeight: FontWeight.w500,
        letterSpacing: 1.4,
      ),
    );

    return base.copyWith(
      textTheme: text.apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        systemOverlayStyle: brightness == Brightness.light
            ? SystemUiOverlayStyle.dark
            : SystemUiOverlayStyle.light,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outline,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        hintStyle: text.bodyMedium?.copyWith(color: scheme.onSurface.withValues(alpha: 0.4)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.onSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.surface),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _NookPageTransitions(),
          TargetPlatform.linux: _NookPageTransitions(),
        },
      ),
    );
  }
}

class _NookPageTransitions extends PageTransitionsBuilder {
  const _NookPageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: const Interval(0, 0.7, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(begin: const Offset(0, 0.035), end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
}
