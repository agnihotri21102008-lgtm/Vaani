import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/glass/app_glass.dart';
import '../../core/theme/vaani_tokens.dart';
import '../../services/audio/audio_player_service.dart';
import '../generate/generate_screen.dart';
import '../library/library_screen.dart';
import '../player/player_sheet.dart';
import '../settings/settings_screen.dart';
import '../voices/voices_screen.dart';

/// Root navigation shell: `GlassScaffold` + floating `GlassTabBar`
/// (Generate, Voices, Library) + Settings button + floating glass mini-player
/// pill that morphs into the full PlayerSheet (PRD §4.2).
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _tabIndex = 0;

  static const _titles = ['Vaani', 'Voices', 'Library'];

  void _openPlayerSheet() {
    VaaniHaptics.light();
    AppGlass.showSheet<void>(
      context: context,
      halfSize: 0.88,
      fullSize: 0.94,
      startFull: true,
      builder: (_) => const PlayerSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);
    final accent = VaaniColors.accent(brightness);
    final bg = VaaniColors.background(brightness);
    final playerState = ref.watch(audioPlayerProvider);
    final reduceMotion = AppGlass.of(context).reduceMotion;

    final tabs = [
      GenerateScreen(
        onSwitchToVoicesTab: () => setState(() => _tabIndex = 1),
        onOpenPlayerSheet: _openPlayerSheet,
      ),
      const VoicesScreen(),
      LibraryScreen(
        onRegenerateNavigate: () => setState(() => _tabIndex = 0),
      ),
    ];

    return AppGlass.scaffold(
      context: context,
      background: _GradientField(
        accent: _tabIndex == 0
            ? accent
            : (_tabIndex == 1 ? const Color(0xFF0EA5E9) : const Color(0xFF2FBF71)),
        baseColor: bg,
        isDark: brightness == Brightness.dark,
      ),
      appBar: AppGlass.appBar(
        context: context,
        centerTitle: false,
        title: Text(
          _titles[_tabIndex],
          style: VaaniTypography.title(primary),
        ),
        actions: [
          AppGlass.iconButton(
            context: context,
            icon: LucideIcons.settings,
            semanticLabel: 'Settings',
            onPressed: () {
              VaaniHaptics.light();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: reduceMotion
            ? const Duration(milliseconds: 120)
            : const Duration(milliseconds: 220),
        child: KeyedSubtree(
          key: ValueKey(_tabIndex),
          child: tabs[_tabIndex],
        ),
      ),
      bottomBar: AppGlass.tabBar(
        context: context,
        selectedIndex: _tabIndex,
        onTabSelected: (index) => setState(() => _tabIndex = index),
        bottomAccessoryHeight: playerState.hasClip ? 58 : null,
        bottomAccessory: playerState.hasClip
            ? _MiniPlayerPill(
                playerState: playerState,
                primary: primary,
                secondary: secondary,
                onExpand: _openPlayerSheet,
                onTogglePlay: () {
                  VaaniHaptics.light();
                  ref.read(audioPlayerProvider.notifier).togglePlayPause();
                },
              )
            : null,
        tabs: const [
          AppGlassTabItem(
            icon: LucideIcons.sparkles,
            activeIcon: LucideIcons.sparkles,
            label: 'Generate',
          ),
          AppGlassTabItem(
            icon: LucideIcons.audioLines,
            activeIcon: LucideIcons.audioLines,
            label: 'Voices',
          ),
          AppGlassTabItem(
            icon: LucideIcons.library,
            activeIcon: LucideIcons.library,
            label: 'Library',
          ),
        ],
      ),
    );
  }
}

/// Soft low-contrast opaque gradient field behind Generate & active views so
/// Liquid Glass chrome has subtle colour to refract with high text legibility
/// in both Light and Dark mode (PRD §4.1 Principle 2).
class _GradientField extends StatelessWidget {
  const _GradientField({
    required this.accent,
    required this.baseColor,
    required this.isDark,
  });

  final Color accent;
  final Color baseColor;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final topTint = Color.lerp(
      baseColor,
      accent,
      isDark ? 0.22 : 0.14,
    )!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: baseColor,
        gradient: RadialGradient(
          center: const Alignment(-0.35, -0.75),
          radius: 1.25,
          colors: [topTint, baseColor],
        ),
      ),
    );
  }
}

class _MiniPlayerPill extends StatelessWidget {
  const _MiniPlayerPill({
    required this.playerState,
    required this.primary,
    required this.secondary,
    required this.onExpand,
    required this.onTogglePlay,
  });

  final VaaniPlayerState playerState;
  final Color primary;
  final Color secondary;
  final VoidCallback onExpand;
  final VoidCallback onTogglePlay;

  @override
  Widget build(BuildContext context) {
    final clip = playerState.activeClip!;
    final clipAccent = Color(clip.accentColorHex);

    return AppGlass.pill(
      context: context,
      onTap: onExpand,
      semanticLabel: 'Mini player: ${clip.title}. Tap to expand player.',
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: clipAccent.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(LucideIcons.audioLines, color: clipAccent, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  clip.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VaaniTypography.calloutMedium(primary),
                ),
                Text(
                  clip.voiceName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: VaaniTypography.caption(secondary).copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
          Semantics(
            button: true,
            label: playerState.isPlaying ? 'Pause' : 'Play',
            child: IconButton(
              onPressed: onTogglePlay,
              icon: Icon(
                playerState.isPlaying ? LucideIcons.pause : LucideIcons.play,
                color: primary,
                size: 20,
              ),
              visualDensity: VisualDensity.compact,
            ),
          ),
        ],
      ),
    );
  }
}
