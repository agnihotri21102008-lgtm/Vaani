import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

/// Design tokens implementing the Vaani iOS 26 Liquid Glass specification (PRD §4.4).
abstract final class VaaniColors {
  // Light palette
  static const Color lightBackground = Color(0xFFF2F2F7);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightPrimaryText = Color(0xFF111114);
  static const Color lightSecondaryText = Color(0xFF6B6B76);
  static const Color lightAccent = Color(0xFF7B61FF);
  static const Color lightDivider = Color(0x1A111114);

  // Dark palette
  static const Color darkBackground = Color(0xFF0B0B10);
  static const Color darkCard = Color(0xFF1C1C21);
  static const Color darkPrimaryText = Color(0xFFF5F5F7);
  static const Color darkSecondaryText = Color(0xFFA0A0AB);
  static const Color darkAccent = Color(0xFF8F7BFF);
  static const Color darkDivider = Color(0x1FF5F5F7);

  // Semantic colors (shared)
  static const Color success = Color(0xFF2FBF71);
  static const Color lightError = Color(0xFFE5484D);
  static const Color darkError = Color(0xFFFF6369);
  static const Color warning = Color(0xFFF59E0B);

  static Color background(Brightness brightness) =>
      brightness == Brightness.dark ? darkBackground : lightBackground;

  static Color card(Brightness brightness) =>
      brightness == Brightness.dark ? darkCard : lightCard;

  static Color primaryText(Brightness brightness) =>
      brightness == Brightness.dark ? darkPrimaryText : lightPrimaryText;

  static Color secondaryText(Brightness brightness) =>
      brightness == Brightness.dark ? darkSecondaryText : lightSecondaryText;

  static Color accent(Brightness brightness) =>
      brightness == Brightness.dark ? darkAccent : lightAccent;

  static Color error(Brightness brightness) =>
      brightness == Brightness.dark ? darkError : lightError;

  static Color divider(Brightness brightness) =>
      brightness == Brightness.dark ? darkDivider : lightDivider;
}

/// 4-point grid spacing & continuous superellipse corner tokens (PRD §4.4).
abstract final class VaaniSpacing {
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double pageMargin = 20.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  // Minimum accessible touch target (PRD §5)
  static const double minTouchTarget = 48.0;
}

abstract final class VaaniRadii {
  static const double card = 28.0;
  static const double chip = 22.0;
  static const double sheetTop = 32.0;
  static const double capsule = 999.0;

  static ShapeBorder continuousCardShape({BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(card),
        side: side,
      );

  static ShapeBorder continuousChipShape({BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(
        borderRadius: BorderRadius.circular(chip),
        side: side,
      );

  static ShapeBorder continuousSheetShape() => const RoundedSuperellipseBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(sheetTop)),
      );
}

/// Inter typography scale matching SF Pro (PRD §4.4).
abstract final class VaaniTypography {
  static const String fontFamily = 'Inter';

  static TextStyle largeTitle(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        height: 41 / 34,
        letterSpacing: -0.4,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle title(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 28 / 22,
        letterSpacing: -0.2,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle headline(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 22 / 17,
        letterSpacing: -0.1,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle body(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 17,
        fontWeight: FontWeight.w400,
        height: 24 / 17,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle callout(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 20 / 15,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle calloutMedium(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 20 / 15,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle caption(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 18 / 13,
        color: color,
        decoration: TextDecoration.none,
      );

  static TextStyle captionMedium(Color color) => TextStyle(
        fontFamily: fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 18 / 13,
        color: color,
        decoration: TextDecoration.none,
      );
}

/// Centralized haptic feedback helpers (PRD §4.4).
abstract final class VaaniHaptics {
  static Future<void> light() => HapticFeedback.lightImpact();
  static Future<void> medium() => HapticFeedback.mediumImpact();
  static Future<void> selection() => HapticFeedback.selectionClick();
}

/// Material ThemeData builder using Vaani tokens and Inter font.
ThemeData buildVaaniMaterialTheme(Brightness brightness) {
  final bg = VaaniColors.background(brightness);
  final card = VaaniColors.card(brightness);
  final primary = VaaniColors.primaryText(brightness);
  final secondary = VaaniColors.secondaryText(brightness);
  final accent = VaaniColors.accent(brightness);
  final error = VaaniColors.error(brightness);

  final colorScheme = ColorScheme(
    brightness: brightness,
    primary: accent,
    onPrimary: Colors.white,
    secondary: accent,
    onSecondary: Colors.white,
    error: error,
    onError: Colors.white,
    surface: card,
    onSurface: primary,
    surfaceContainerHighest: bg,
    onSurfaceVariant: secondary,
    outline: VaaniColors.divider(brightness),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    fontFamily: VaaniTypography.fontFamily,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: bg,
    cardColor: card,
    dividerColor: VaaniColors.divider(brightness),
    textTheme: TextTheme(
      displaySmall: VaaniTypography.largeTitle(primary),
      titleLarge: VaaniTypography.title(primary),
      titleMedium: VaaniTypography.headline(primary),
      bodyLarge: VaaniTypography.body(primary),
      bodyMedium: VaaniTypography.callout(primary),
      bodySmall: VaaniTypography.caption(secondary),
    ),
    splashFactory: NoSplash.splashFactory,
  );
}
