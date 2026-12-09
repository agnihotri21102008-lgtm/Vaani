import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/glass/app_glass.dart';
import '../../core/theme/vaani_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../services/audio/audio_player_service.dart';
import '../../services/export/wav_export_service.dart';

/// Full-screen-detent player sheet with voice accent gradient, glass scrubber,
/// transport controls (-10s, Play/Pause, +10s), speed slider, and share/save
/// actions (PRD §4.3 Player sheet).
class PlayerSheet extends ConsumerWidget {
  const PlayerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(audioPlayerProvider);
    final clip = playerState.activeClip;
    if (clip == null) {
      return const SizedBox.shrink();
    }

    final brightness = Theme.of(context).brightness;
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);
    final voiceAccent = Color(clip.accentColorHex);
    final bg = VaaniColors.background(brightness);

    final totalMs = playerState.duration.inMilliseconds > 0
        ? playerState.duration.inMilliseconds
        : clip.durationMs;
    final posMs =
        playerState.position.inMilliseconds.clamp(0, totalMs > 0 ? totalMs : 1);

    final gradientTop = Color.lerp(
      bg,
      voiceAccent,
      brightness == Brightness.dark ? 0.28 : 0.16,
    )!;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            gradientTop,
            bg,
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            VaaniSpacing.pageMargin,
            VaaniSpacing.sm,
            VaaniSpacing.pageMargin,
            VaaniSpacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          clip.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: VaaniTypography.title(primary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${clip.voiceName} · ${clip.languageLabel}',
                          style: VaaniTypography.callout(secondary),
                        ),
                      ],
                    ),
                  ),
                  AppGlass.menu(
                    context: context,
                    semanticLabel: 'Clip export options',
                    trigger: IgnorePointer(
                      child: AppGlass.iconButton(
                        context: context,
                        icon: LucideIcons.share,
                        semanticLabel: 'Export WAV',
                        onPressed: () {},
                        iconColor: voiceAccent,
                      ),
                    ),
                    items: [
                      AppGlassMenuItem(
                        title: 'Save as WAV',
                        icon: LucideIcons.download,
                        onTap: () async {
                          final saved = await ref
                              .read(wavExportServiceProvider)
                              .saveWavClip(clip);
                          if (saved != null && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Saved WAV to $saved')),
                            );
                          }
                        },
                      ),
                      AppGlassMenuItem(
                        title: 'Share',
                        icon: LucideIcons.share2,
                        onTap: () async {
                          await ref
                              .read(wavExportServiceProvider)
                              .shareClip(clip);
                        },
                      ),
                    ],
                  ),
                ],
              ),

              const Spacer(),

              // Waveform artwork panel
              AppGlass.card(
                context: context,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 28,
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 76,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          for (var i = 0;
                              i <
                                  (playerState.waveform.isNotEmpty
                                      ? playerState.waveform.length
                                      : 36);
                              i++)
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 1.5),
                                child: FractionallySizedBox(
                                  heightFactor: playerState.waveform.isNotEmpty
                                      ? playerState.waveform[i].clamp(0.14, 1.0)
                                      : 0.3,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: (totalMs > 0 &&
                                              (i /
                                                      (playerState.waveform
                                                              .isNotEmpty
                                                          ? playerState
                                                              .waveform.length
                                                          : 36)) <=
                                                  (posMs / totalMs))
                                          ? voiceAccent
                                          : secondary.withValues(alpha: 0.25),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: VaaniSpacing.lg),

              // Glass scrubber
              AppGlass.slider(
                context: context,
                value: posMs.toDouble(),
                min: 0,
                max: (totalMs > 0 ? totalMs : 1).toDouble(),
                activeColor: voiceAccent,
                onChanged: (v) {
                  ref
                      .read(audioPlayerProvider.notifier)
                      .seek(Duration(milliseconds: v.round()));
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      VaaniFormatters.durationMs(posMs),
                      style: VaaniTypography.caption(secondary),
                    ),
                    Text(
                      VaaniFormatters.durationMs(totalMs),
                      style: VaaniTypography.caption(secondary),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: VaaniSpacing.md),

              // Transport controls: Replay, Back 10s, Play/Pause, Forward 10s
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  AppGlass.iconButton(
                    context: context,
                    icon: LucideIcons.skipBack,
                    semanticLabel: 'Replay from start',
                    size: 48,
                    iconSize: 20,
                    onPressed: () {
                      VaaniHaptics.light();
                      ref.read(audioPlayerProvider.notifier).replay();
                    },
                  ),
                  AppGlass.iconButton(
                    context: context,
                    icon: LucideIcons.rotateCcw,
                    semanticLabel: 'Back 10 seconds',
                    size: 54,
                    iconSize: 22,
                    onPressed: () {
                      VaaniHaptics.light();
                      ref
                          .read(audioPlayerProvider.notifier)
                          .seekRelative(const Duration(seconds: -10));
                    },
                  ),
                  AppGlass.button(
                    context: context,
                    prominent: true,
                    accentColor: voiceAccent,
                    width: 84,
                    height: 64,
                    semanticLabel:
                        playerState.isPlaying ? 'Pause' : 'Play',
                    onTap: () {
                      VaaniHaptics.light();
                      ref.read(audioPlayerProvider.notifier).togglePlayPause();
                    },
                    child: Icon(
                      playerState.isPlaying
                          ? LucideIcons.pause
                          : LucideIcons.play,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  AppGlass.iconButton(
                    context: context,
                    icon: LucideIcons.rotateCw,
                    semanticLabel: 'Forward 10 seconds',
                    size: 54,
                    iconSize: 22,
                    onPressed: () {
                      VaaniHaptics.light();
                      ref
                          .read(audioPlayerProvider.notifier)
                          .seekRelative(const Duration(seconds: 10));
                    },
                  ),
                ],
              ),

              const SizedBox(height: VaaniSpacing.lg),

              // Playback speed control
              AppGlass.pill(
                context: context,
                borderRadius: VaaniRadii.card,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Text('Speed', style: VaaniTypography.calloutMedium(primary)),
                    Expanded(
                      child: AppGlass.slider(
                        context: context,
                        value: playerState.playbackSpeed,
                        min: 0.5,
                        max: 2.0,
                        divisions: 15,
                        activeColor: voiceAccent,
                        onChanged: (v) {
                          ref.read(audioPlayerProvider.notifier).setSpeed(v);
                        },
                      ),
                    ),
                    Text(
                      VaaniFormatters.speedLabel(playerState.playbackSpeed),
                      style: VaaniTypography.calloutMedium(voiceAccent),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
