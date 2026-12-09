import 'package:material_ui/material_ui.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import '../theme/vaani_tokens.dart';

/// User-facing Glass effects preference (PRD F-09 & §4.6).
enum AppGlassEffectMode {
  auto,
  reduced,
  off,
}

/// Active rendering tier resolved from capability, frame budget, user
/// preference, and OS accessibility flags (PRD §4.6).
enum AppGlassTier {
  premium,
  standard,
  solid,
}

/// Tab item descriptor for [AppGlass.tabBar].
class AppGlassTabItem {
  const AppGlassTabItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.semanticLabel,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String? semanticLabel;
}

/// Segment descriptor for [AppGlass.segmentedControl].
class AppGlassSegmentItem {
  const AppGlassSegmentItem({
    required this.label,
    this.semanticLabel,
  });

  final String label;
  final String? semanticLabel;
}

/// Action descriptor for [AppGlass.menu] and [AppGlass.listTile] context menus.
class AppGlassMenuItem {
  const AppGlassMenuItem({
    required this.title,
    required this.onTap,
    this.icon,
    this.subtitle,
    this.isDestructive = false,
    this.isSelected = false,
  });

  final String title;
  final VoidCallback onTap;
  final IconData? icon;
  final String? subtitle;
  final bool isDestructive;
  final bool isSelected;
}

/// Swipe action descriptor for [AppGlass.listTile].
class AppGlassSwipeAction {
  const AppGlassSwipeAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.backgroundColor,
    this.isDestructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final bool isDestructive;
}

/// Inherited resolved glass state so every widget adapts uniformly.
class AppGlassScopeData {
  const AppGlassScopeData({
    required this.tier,
    required this.effectMode,
    required this.reduceMotion,
    required this.reduceTransparency,
  });

  final AppGlassTier tier;
  final AppGlassEffectMode effectMode;
  final bool reduceMotion;
  final bool reduceTransparency;

  bool get isSolid => tier == AppGlassTier.solid || reduceTransparency;

  GlassQuality get quality => switch (tier) {
        AppGlassTier.premium => GlassQuality.standard,
        AppGlassTier.standard => GlassQuality.standard,
        AppGlassTier.solid => GlassQuality.minimal,
      };
}

class _AppGlassScope extends InheritedWidget {
  const _AppGlassScope({
    required this.data,
    required super.child,
  });

  final AppGlassScopeData data;

  @override
  bool updateShouldNotify(_AppGlassScope oldWidget) =>
      data.tier != oldWidget.data.tier ||
      data.effectMode != oldWidget.data.effectMode ||
      data.reduceMotion != oldWidget.data.reduceMotion ||
      data.reduceTransparency != oldWidget.data.reduceTransparency;
}

/// Single thin wrapper over `liquid_glass_widgets` (PRD §2).
///
/// Swapping the underlying glass package only requires editing this file.
abstract final class AppGlass {
  /// Initializes fragment shaders once at startup before `runApp`.
  static Future<void> initialize() async {
    await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false);
  }

  /// Reads the resolved [AppGlassScopeData] from the widget tree.
  static AppGlassScopeData of(BuildContext context) {
    final inherited =
        context.dependOnInheritedWidgetOfExactType<_AppGlassScope>();
    if (inherited != null) return inherited.data;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final reduceTransparency = MediaQuery.maybeHighContrastOf(context) ?? false;
    return AppGlassScopeData(
      tier: reduceTransparency ? AppGlassTier.solid : AppGlassTier.standard,
      effectMode: AppGlassEffectMode.auto,
      reduceMotion: reduceMotion,
      reduceTransparency: reduceTransparency,
    );
  }

  /// Wraps the root application with theme, adaptive tiering, and OS
  /// accessibility listeners.
  static Widget wrapRoot({
    required Widget child,
    required AppGlassEffectMode effectMode,
    required Brightness brightness,
  }) {
    return Builder(
      builder: (context) {
        final features =
            View.of(context).platformDispatcher.accessibilityFeatures;
        final reduceMotion =
            MediaQuery.disableAnimationsOf(context) || features.reduceMotion;
        final reduceTransparency = MediaQuery.highContrastOf(context);

        final AppGlassTier resolvedTier;
        if (reduceTransparency || effectMode == AppGlassEffectMode.off) {
          resolvedTier = AppGlassTier.solid;
        } else if (effectMode == AppGlassEffectMode.reduced) {
          resolvedTier = AppGlassTier.standard;
        } else {
          resolvedTier = AppGlassTier.premium;
        }

        final scopeData = AppGlassScopeData(
          tier: resolvedTier,
          effectMode: effectMode,
          reduceMotion: reduceMotion,
          reduceTransparency: reduceTransparency,
        );

        final wrapped = LiquidGlassWidgets.wrap(
          respectSystemAccessibility: true,
          adaptiveQuality: !scopeData.isSolid,
          adaptiveConfig: const GlassAdaptiveScopeConfig(
            minQuality: GlassQuality.minimal,
            maxQuality: GlassQuality.standard,
            initialQuality: GlassQuality.standard,
            allowStepUp: false,
          ),
          brightnessResolver: Theme.maybeBrightnessOf,
          theme: GlassThemeData.ios27(
            brightness: brightness,
          ),
          child: GlassAccessibilityScope(
            reduceMotion: reduceMotion,
            reduceTransparency: scopeData.isSolid,
            child: _AppGlassScope(
              data: scopeData,
              child: Material(
                type: MaterialType.transparency,
                child: DefaultTextStyle(
                  style: VaaniTypography.body(
                    VaaniColors.primaryText(brightness),
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        );

        return wrapped;
      },
    );
  }

  /// Root screen scaffold with floating glass chrome and background field.
  static Widget scaffold({
    required BuildContext context,
    required Widget body,
    Widget? appBar,
    Widget? bottomBar,
    Widget? background,
    Color? backgroundColor,
    bool extendBody = true,
    double appBarHeight = 52.0,
    double? bottomBarHeight,
    bool? resizeToAvoidBottomInset,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;
    final bg = backgroundColor ?? VaaniColors.background(brightness);

    final primaryText = VaaniColors.primaryText(brightness);
    final wrappedBody = Material(
      type: MaterialType.transparency,
      child: DefaultTextStyle(
        style: VaaniTypography.body(primaryText),
        child: body,
      ),
    );

    final wrappedAppBar = appBar == null
        ? null
        : Material(
            type: MaterialType.transparency,
            child: DefaultTextStyle(
              style: VaaniTypography.body(primaryText),
              child: appBar,
            ),
          );

    final wrappedBottomBar = bottomBar == null
        ? null
        : Material(
            type: MaterialType.transparency,
            child: DefaultTextStyle(
              style: VaaniTypography.body(primaryText),
              child: bottomBar,
            ),
          );

    if (scope.isSolid) {
      return Scaffold(
        backgroundColor: bg,
        resizeToAvoidBottomInset: resizeToAvoidBottomInset,
        extendBody: extendBody,
        extendBodyBehindAppBar: true,
        appBar: appBar != null
            ? PreferredSize(
                preferredSize: Size.fromHeight(appBarHeight),
                child: appBar,
              )
            : null,
        body: Stack(
          fit: StackFit.expand,
          children: [
            ?background,
            wrappedBody,
          ],
        ),
        bottomNavigationBar: wrappedBottomBar,
      );
    }

    return GlassScaffold(
      body: wrappedBody,
      appBar: wrappedAppBar,
      bottomBar: wrappedBottomBar,
      background: background,
      backgroundColor: bg,
      extendBody: extendBody,
      appBarHeight: appBarHeight,
      bottomBarHeight: bottomBarHeight,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      edgeFade: false,
      contentAwareBrightness: false,
    );
  }

  /// Top navigation bar (glass over content, solid when Glass is Off).
  static Widget appBar({
    Key? key,
    required BuildContext context,
    Widget? title,
    Widget? leading,
    List<Widget>? actions,
    bool centerTitle = false,
    double toolbarHeight = 52.0,
    PreferredSizeWidget? bottom,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;
    final primaryText = VaaniColors.primaryText(brightness);
    final styledTitle = title == null
        ? null
        : DefaultTextStyle(
            style: VaaniTypography.title(primaryText),
            child: title,
          );

    if (scope.isSolid) {
      return AppBar(
        key: key,
        title: styledTitle,
        leading: leading,
        actions: actions,
        centerTitle: centerTitle,
        toolbarHeight: toolbarHeight,
        backgroundColor: VaaniColors.card(brightness),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        bottom: bottom,
      );
    }

    return GlassAppBar(
      key: key,
      title: styledTitle,
      leading: leading,
      actions: actions,
      centerTitle: centerTitle,
      toolbarHeight: toolbarHeight,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      surfaceStyle: GlassAppBarSurfaceStyle.fullBlur,
      automaticSurfaceVisibility: true,
      surfaceAppearanceExtent: 8.0,
      backdropBlurSigma: 14.0,
      backdropTint: VaaniColors.background(brightness).withValues(
        alpha: brightness == Brightness.dark ? 0.34 : 0.45,
      ),
      bottom: bottom,
    );
  }

  /// Floating bottom tab bar with optional mini-player accessory pill above it.
  static Widget tabBar({
    required BuildContext context,
    required List<AppGlassTabItem> tabs,
    required int selectedIndex,
    required ValueChanged<int> onTabSelected,
    Widget? bottomAccessory,
    double? bottomAccessoryHeight,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;
    final accent = VaaniColors.accent(brightness);
    final primaryText = VaaniColors.primaryText(brightness);
    final secondaryText = VaaniColors.secondaryText(brightness);

    if (scope.isSolid) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            VaaniSpacing.pageMargin,
            0,
            VaaniSpacing.pageMargin,
            VaaniSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (bottomAccessory != null) ...[
                bottomAccessory,
                const SizedBox(height: VaaniSpacing.xs),
              ],
              Material(
                color: VaaniColors.card(brightness),
                shape: const StadiumBorder(),
                elevation: 2,
                shadowColor: Colors.black26,
                child: Container(
                  height: 62,
                  decoration: ShapeDecoration(
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: VaaniColors.divider(brightness),
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      for (var i = 0; i < tabs.length; i++)
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: i == selectedIndex,
                            label: tabs[i].semanticLabel ?? tabs[i].label,
                            child: InkWell(
                              customBorder: const StadiumBorder(),
                              onTap: () {
                                VaaniHaptics.light();
                                onTabSelected(i);
                              },
                              child: SizedBox(
                                height: 54,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      i == selectedIndex
                                          ? tabs[i].activeIcon
                                          : tabs[i].icon,
                                      size: 22,
                                      color: i == selectedIndex
                                          ? accent
                                          : secondaryText,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      tabs[i].label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: VaaniTypography.captionMedium(
                                        i == selectedIndex
                                            ? accent
                                            : secondaryText,
                                      ).copyWith(fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return GlassTabBar.bottom(
      tabs: [
        for (final t in tabs)
          GlassTab(
            icon: Icon(t.icon, size: 22),
            activeIcon: Icon(t.activeIcon, size: 22),
            label: t.label,
            semanticLabel: t.semanticLabel,
          ),
      ],
      selectedIndex: selectedIndex,
      onTabSelected: (index) {
        VaaniHaptics.light();
        onTabSelected(index);
      },
      selectedIconColor: accent,
      unselectedIconColor: secondaryText,
      selectedLabelColor: accent,
      unselectedLabelColor: primaryText.withValues(alpha: 0.72),
      quality: scope.quality,
      maskingQuality: MaskingQuality.high,
      bottomAccessory: bottomAccessory == null
          ? null
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: bottomAccessory,
            ),
      bottomAccessoryHeight: bottomAccessoryHeight,
      bottomAccessorySpacing: 8.0,
    );
  }

  /// Floating glass capsule or superellipse pill (e.g. mini-player, voice chip).
  static Widget pill({
    Key? key,
    required BuildContext context,
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.symmetric(
      horizontal: 16,
      vertical: 10,
    ),
    double borderRadius = VaaniRadii.capsule,
    Color? tintColor,
    VoidCallback? onTap,
    String? semanticLabel,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;

    Widget content = Padding(padding: padding, child: child);
    if (onTap != null) {
      content = InkWell(
        onTap: onTap,
        customBorder: borderRadius >= VaaniRadii.capsule
            ? const StadiumBorder()
            : RoundedSuperellipseBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
        child: content,
      );
    }

    Widget widget;
    if (scope.isSolid) {
      final shape = borderRadius >= VaaniRadii.capsule
          ? StadiumBorder(
              side: BorderSide(color: VaaniColors.divider(brightness)),
            )
          : RoundedSuperellipseBorder(
              borderRadius: BorderRadius.circular(borderRadius),
              side: BorderSide(color: VaaniColors.divider(brightness)),
            );
      widget = Material(
        color: tintColor ?? VaaniColors.card(brightness),
        shape: shape,
        elevation: 2,
        shadowColor: Colors.black26,
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    } else {
      final LiquidShape shape =
          LiquidRoundedSuperellipse(borderRadius: borderRadius);
      widget = GlassContainer(
        shape: shape,
        quality: scope.quality,
        color: tintColor,
        clipBehavior: Clip.antiAlias,
        child: content,
      );
    }

    if (semanticLabel != null) {
      widget = Semantics(
        button: onTap != null,
        label: semanticLabel,
        child: widget,
      );
    }
    return key != null ? KeyedSubtree(key: key, child: widget) : widget;
  }

  /// Capsule action button; accent-tinted when [prominent] is true.
  static Widget button({
    Key? key,
    required BuildContext context,
    required VoidCallback? onTap,
    required Widget child,
    bool prominent = false,
    Color? accentColor,
    double height = 52.0,
    double? width,
    String? semanticLabel,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;
    final accent = accentColor ?? VaaniColors.accent(brightness);
    final enabled = onTap != null;

    Widget inner;
    if (scope.isSolid) {
      final bg = prominent
          ? (enabled ? accent : accent.withValues(alpha: 0.4))
          : VaaniColors.card(brightness);
      final fg = prominent ? Colors.white : VaaniColors.primaryText(brightness);
      inner = SizedBox(
        height: height,
        width: width,
        child: Material(
          color: bg,
          shape: prominent
              ? const StadiumBorder()
              : StadiumBorder(
                  side: BorderSide(color: VaaniColors.divider(brightness)),
                ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: DefaultTextStyle.merge(
              style: VaaniTypography.headline(fg),
              child: IconTheme.merge(
                data: IconThemeData(color: fg, size: 20),
                child: Center(child: child),
              ),
            ),
          ),
        ),
      );
    } else {
      inner = SizedBox(
        height: height,
        width: width,
        child: GlassButton.custom(
          onTap: onTap ?? () {},
          enabled: enabled,
          height: height,
          width: width ?? double.infinity,
          shape: const LiquidRoundedSuperellipse(borderRadius: 999),
          style: prominent ? GlassButtonStyle.prominent : GlassButtonStyle.filled,
          quality: scope.quality,
          tintColor: prominent ? accent.withValues(alpha: 0.85) : null,
          color: prominent ? accent.withValues(alpha: 0.85) : null,
          interactionScale: scope.reduceMotion ? 1.0 : 0.97,
          stretch: scope.reduceMotion ? 0.0 : 0.35,
          child: child,
        ),
      );
    }

    if (semanticLabel != null) {
      inner = Semantics(
        button: true,
        enabled: enabled,
        label: semanticLabel,
        child: inner,
      );
    }
    return key != null ? KeyedSubtree(key: key, child: inner) : inner;
  }

  /// Circular 48dp glass icon button for top bars & compact controls.
  static Widget iconButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback? onPressed,
    required String semanticLabel,
    double size = 44.0,
    double iconSize = 20.0,
    Color? iconColor,
    Color? tintColor,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;
    final fg = iconColor ?? VaaniColors.primaryText(brightness);

    if (scope.isSolid) {
      return Semantics(
        button: true,
        label: semanticLabel,
        child: SizedBox(
          width: VaaniSpacing.minTouchTarget,
          height: VaaniSpacing.minTouchTarget,
          child: IconButton(
            onPressed: onPressed,
            icon: Icon(icon, size: iconSize, color: fg),
            tooltip: semanticLabel,
            style: IconButton.styleFrom(
              backgroundColor: tintColor ?? VaaniColors.card(brightness),
              shape: CircleBorder(
                side: BorderSide(color: VaaniColors.divider(brightness)),
              ),
            ),
          ),
        ),
      );
    }

    final boxSize =
        size < VaaniSpacing.minTouchTarget ? VaaniSpacing.minTouchTarget : size;
    return SizedBox(
      width: boxSize,
      height: boxSize,
      child: Center(
        child: GlassIconButton(
          icon: Icon(icon, size: iconSize),
          iconSize: iconSize,
          iconColor: fg,
          tintColor: tintColor,
          size: size,
          quality: scope.quality,
          semanticLabel: semanticLabel,
          interactionScale: scope.reduceMotion ? 1.0 : 0.94,
          onPressed: onPressed,
        ),
      ),
    );
  }

  /// Glass chip (used for the active voice selector chip on Generate).
  static Widget chip({
    required BuildContext context,
    required String label,
    IconData? icon,
    Color? iconColor,
    VoidCallback? onTap,
    String? semanticLabel,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;
    final fg = VaaniColors.primaryText(brightness);

    if (scope.isSolid) {
      return Semantics(
        button: onTap != null,
        label: semanticLabel ?? label,
        child: InkWell(
          onTap: onTap,
          customBorder: RoundedSuperellipseBorder(
            borderRadius: BorderRadius.circular(VaaniRadii.chip),
          ),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: VaaniSpacing.minTouchTarget,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: ShapeDecoration(
              color: VaaniColors.card(brightness),
              shape: VaaniRadii.continuousChipShape(
                side: BorderSide(color: VaaniColors.divider(brightness)),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: iconColor ?? fg),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: VaaniTypography.calloutMedium(fg),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return GlassButton.custom(
      onTap: onTap ?? () {},
      enabled: onTap != null,
      height: 44,
      shape: const LiquidRoundedSuperellipse(borderRadius: VaaniRadii.chip),
      style: GlassButtonStyle.filled,
      quality: scope.quality,
      stretch: scope.reduceMotion ? 0.0 : 0.3,
      interactionScale: scope.reduceMotion ? 1.0 : 0.97,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 18,
                color: iconColor ?? VaaniColors.accent(brightness),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: VaaniTypography.calloutMedium(fg),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Glass slider (speed control & player scrubber).
  static Widget slider({
    required BuildContext context,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double>? onChanged,
    ValueChanged<double>? onChangeEnd,
    int? divisions,
    String? label,
    Color? activeColor,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;
    final accent = activeColor ?? VaaniColors.accent(brightness);

    if (scope.isSolid) {
      return Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        label: label,
        activeColor: accent,
        onChanged: onChanged,
        onChangeEnd: onChangeEnd,
      );
    }

    return GlassSlider(
      value: value.clamp(min, max),
      min: min,
      max: max,
      divisions: divisions,
      label: label,
      activeColor: accent,
      quality: scope.quality,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    );
  }

  /// Glass segmented control (Voices language filter).
  static Widget segmentedControl({
    required BuildContext context,
    required List<AppGlassSegmentItem> segments,
    required int selectedIndex,
    required ValueChanged<int> onSegmentSelected,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;
    final accent = VaaniColors.accent(brightness);
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);

    if (scope.isSolid) {
      return Container(
        height: 44,
        padding: const EdgeInsets.all(3),
        decoration: ShapeDecoration(
          color: VaaniColors.card(brightness),
          shape: StadiumBorder(
            side: BorderSide(color: VaaniColors.divider(brightness)),
          ),
        ),
        child: Row(
          children: [
            for (var i = 0; i < segments.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == selectedIndex,
                  label: segments[i].semanticLabel ?? segments[i].label,
                  child: GestureDetector(
                    onTap: () {
                      VaaniHaptics.light();
                      onSegmentSelected(i);
                    },
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: i == selectedIndex
                            ? accent.withValues(alpha: 0.14)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        segments[i].label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VaaniTypography.captionMedium(
                          i == selectedIndex ? accent : secondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return GlassSegmentedControl(
      segments: [
        for (final s in segments)
          GlassSegment(
            label: s.label,
            semanticLabel: s.semanticLabel,
          ),
      ],
      selectedIndex: selectedIndex,
      onSegmentSelected: (idx) {
        VaaniHaptics.light();
        onSegmentSelected(idx);
      },
      height: 42,
      quality: GlassQuality.standard,
      backgroundColor: primary.withValues(alpha: 0.08),
      indicatorColor: brightness == Brightness.dark
          ? Colors.white.withValues(alpha: 0.16)
          : Colors.white.withValues(alpha: 0.92),
      activeSelectedColor: accent,
      selectedTextStyle: VaaniTypography.captionMedium(primary),
      unselectedTextStyle: VaaniTypography.captionMedium(
        primary.withValues(alpha: 0.78),
      ),
    );
  }

  /// Glass toggle switch (Settings toggles).
  static Widget toggleSwitch({
    required BuildContext context,
    required bool value,
    required ValueChanged<bool> onChanged,
    required String semanticLabel,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;
    final accent = VaaniColors.accent(brightness);

    if (scope.isSolid) {
      return Semantics(
        toggled: value,
        label: semanticLabel,
        child: Switch.adaptive(
          value: value,
          activeTrackColor: accent,
          onChanged: (v) {
            VaaniHaptics.light();
            onChanged(v);
          },
        ),
      );
    }

    return GlassSwitch(
      value: value,
      activeColor: accent,
      quality: scope.quality,
      semanticLabel: semanticLabel,
      onChanged: (v) {
        VaaniHaptics.light();
        onChanged(v);
      },
    );
  }

  /// Morphing glass menu anchored to [trigger].
  static Widget menu({
    required BuildContext context,
    required Widget trigger,
    required List<AppGlassMenuItem> items,
    String? semanticLabel,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;

    if (scope.isSolid) {
      return PopupMenuButton<int>(
        tooltip: semanticLabel ?? 'More actions',
        color: VaaniColors.card(brightness),
        shape: VaaniRadii.continuousChipShape(
          side: BorderSide(color: VaaniColors.divider(brightness)),
        ),
        onSelected: (index) => items[index].onTap(),
        itemBuilder: (ctx) => [
          for (var i = 0; i < items.length; i++)
            PopupMenuItem<int>(
              value: i,
              child: Row(
                children: [
                  if (items[i].icon != null) ...[
                    Icon(
                      items[i].icon,
                      size: 18,
                      color: items[i].isDestructive
                          ? VaaniColors.error(brightness)
                          : VaaniColors.primaryText(brightness),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      items[i].title,
                      style: VaaniTypography.callout(
                        items[i].isDestructive
                            ? VaaniColors.error(brightness)
                            : VaaniColors.primaryText(brightness),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
        child: trigger,
      );
    }

    return GlassMenu(
      trigger: trigger,
      semanticLabel: semanticLabel,
      quality: scope.quality,
      morphSpeed:
          scope.reduceMotion ? MorphSpeed.instant : MorphSpeed.fast,
      stretch: scope.reduceMotion ? 0.0 : 0.35,
      items: [
        for (final item in items)
          GlassMenuItem(
            title: item.title,
            subtitle: item.subtitle,
            icon: item.icon != null ? Icon(item.icon, size: 18) : null,
            isDestructive: item.isDestructive,
            isSelected: item.isSelected,
            onTap: item.onTap,
          ),
      ],
    );
  }

  /// Search bar (glass on Voices/Library, solid when Glass is Off).
  static Widget searchBar({
    required BuildContext context,
    required TextEditingController controller,
    required String placeholder,
    ValueChanged<String>? onChanged,
    VoidCallback? onClear,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);

    if (scope.isSolid) {
      return TextField(
        controller: controller,
        onChanged: onChanged,
        style: VaaniTypography.callout(primary),
        decoration: InputDecoration(
          hintText: placeholder,
          hintStyle: VaaniTypography.callout(secondary),
          prefixIcon: Icon(Icons.search_rounded, color: secondary, size: 20),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close_rounded, color: secondary, size: 18),
                  onPressed: () {
                    controller.clear();
                    onChanged?.call('');
                    onClear?.call();
                  },
                )
              : null,
          filled: true,
          fillColor: VaaniColors.card(brightness),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(VaaniRadii.chip),
            borderSide: BorderSide(color: VaaniColors.divider(brightness)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(VaaniRadii.chip),
            borderSide: BorderSide(color: VaaniColors.divider(brightness)),
          ),
        ),
      );
    }

    return GlassSearchBar(
      controller: controller,
      placeholder: placeholder,
      onChanged: onChanged,
      onCancel: onClear,
      quality: scope.quality,
      textStyle: VaaniTypography.callout(primary),
      placeholderStyle: VaaniTypography.callout(secondary),
    );
  }

  /// Opaque content card (PRD §4.1 Principle 1 & §4.4 28px continuous corners).
  static Widget card({
    required BuildContext context,
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
    EdgeInsetsGeometry? margin,
    Color? color,
  }) {
    final brightness = Theme.of(context).brightness;
    return Container(
      margin: margin,
      decoration: ShapeDecoration(
        color: color ?? VaaniColors.card(brightness),
        shape: VaaniRadii.continuousCardShape(
          side: BorderSide(color: VaaniColors.divider(brightness)),
        ),
      ),
      padding: padding,
      child: child,
    );
  }

  /// Inset-grouped opaque list section (PRD §4.3 Settings).
  static Widget groupedSection({
    required BuildContext context,
    required List<Widget> children,
    Widget? header,
    Widget? footer,
  }) {
    final brightness = Theme.of(context).brightness;
    return GlassGroupedSection(
      header: header,
      footer: footer,
      surfaceStyle: GlassSurfaceStyle.solid,
      color: VaaniColors.card(brightness),
      shape: const LiquidRoundedSuperellipse(borderRadius: VaaniRadii.card),
      children: children,
    );
  }

  /// Opaque list row with optional swipe actions & long-press glass context menu.
  static Widget listTile({
    required BuildContext context,
    required Widget title,
    Widget? leading,
    Widget? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    List<AppGlassSwipeAction> trailingSwipeActions = const [],
    List<AppGlassMenuItem> contextMenuActions = const [],
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;

    if (scope.isSolid) {
      return InkWell(
        onTap: onTap,
        onLongPress: contextMenuActions.isEmpty
            ? null
            : () => _showFallbackContextActions(context, contextMenuActions),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              if (leading != null) ...[
                leading,
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    title,
                    if (subtitle != null) ...[
                      const SizedBox(height: 3),
                      subtitle,
                    ],
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing,
              ],
            ],
          ),
        ),
      );
    }

    return GlassContainer.card(
      surfaceStyle: GlassSurfaceStyle.solid,
      padding: EdgeInsets.zero,
      color: VaaniColors.card(brightness),
      shape: const LiquidRoundedSuperellipse(borderRadius: VaaniRadii.card),
      child: GlassListTile(
        leading: leading,
        title: title,
        subtitle: subtitle,
        trailing: trailing,
        onTap: onTap,
        trailingSwipeActions: [
          for (final a in trailingSwipeActions)
            GlassSwipeAction(
              icon: Icon(a.icon, color: Colors.white),
              label: Text(a.label),
              backgroundColor: a.backgroundColor,
              isDestructive: a.isDestructive,
              onTap: a.onTap,
            ),
        ],
        contextMenuActions: [
          for (final m in contextMenuActions)
            GlassMenuItem(
              title: m.title,
              subtitle: m.subtitle,
              icon: m.icon != null ? Icon(m.icon, size: 18) : null,
              isDestructive: m.isDestructive,
              isSelected: m.isSelected,
              onTap: m.onTap,
            ),
        ],
        contextMenuQuality: scope.quality,
      ),
    );
  }

  /// Presents a sheet using liquid morphing (or simple fade under Reduce Motion / Solid).
  static Future<T?> showSheet<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    double halfSize = 0.65,
    double fullSize = 0.94,
    bool startFull = false,
  }) {
    final scope = of(context);
    final brightness = Theme.of(context).brightness;

    if (scope.isSolid || scope.reduceMotion) {
      return showGeneralDialog<T>(
        context: context,
        barrierDismissible: true,
        barrierLabel: 'Dismiss',
        barrierColor: Colors.black54,
        transitionDuration: const Duration(milliseconds: 180),
        pageBuilder: (ctx, _, _) => Align(
          alignment: Alignment.bottomCenter,
          child: Material(
            color: VaaniColors.card(brightness),
            shape: VaaniRadii.continuousSheetShape(),
            clipBehavior: Clip.antiAlias,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(ctx).height *
                    (startFull ? fullSize : halfSize),
              ),
              child: SafeArea(
                top: false,
                child: builder(ctx),
              ),
            ),
          ),
        ),
        transitionBuilder: (ctx, anim, _, child) => FadeTransition(
          opacity: anim,
          child: child,
        ),
      );
    }

    return GlassModalSheet.show<T>(
      context: context,
      builder: (ctx) => Material(
        type: MaterialType.transparency,
        child: DefaultTextStyle(
          style: VaaniTypography.body(VaaniColors.primaryText(brightness)),
          child: builder(ctx),
        ),
      ),
      halfSize: halfSize,
      fullSize: fullSize,
      initialState: startFull ? GlassSheetState.full : GlassSheetState.half,
      detents: {GlassSheetDetent.medium, GlassSheetDetent.large},
      topBorderRadius: VaaniRadii.sheetTop,
      fullTopBorderRadius: VaaniRadii.sheetTop,
      quality: scope.quality,
      surfaceStyle: GlassSurfaceStyle.solid,
      expandedColor: VaaniColors.lightBackground,
      expandedDarkColor: VaaniColors.darkBackground,
    );
  }

  static Future<void> _showFallbackContextActions(
    BuildContext context,
    List<AppGlassMenuItem> actions,
  ) async {
    final brightness = Theme.of(context).brightness;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: VaaniColors.card(brightness),
      shape: VaaniRadii.continuousSheetShape(),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final action in actions)
              ListTile(
                leading: action.icon != null
                    ? Icon(
                        action.icon,
                        color: action.isDestructive
                            ? VaaniColors.error(brightness)
                            : VaaniColors.primaryText(brightness),
                      )
                    : null,
                title: Text(
                  action.title,
                  style: VaaniTypography.body(
                    action.isDestructive
                        ? VaaniColors.error(brightness)
                        : VaaniColors.primaryText(brightness),
                  ),
                ),
                onTap: () {
                  Navigator.of(ctx).pop();
                  action.onTap();
                },
              ),
          ],
        ),
      ),
    );
  }
}
