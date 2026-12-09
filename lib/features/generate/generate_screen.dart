import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/glass/app_glass.dart';
import '../../core/theme/vaani_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../data/repositories/voice_repository.dart';
import '../../services/audio/audio_player_service.dart';
import '../../services/export/wav_export_service.dart';
import 'generation_controller.dart';
import 'voice_picker_sheet.dart';

class GenerateScreen extends ConsumerStatefulWidget {
  const GenerateScreen({
    super.key,
    required this.onSwitchToVoicesTab,
    required this.onOpenPlayerSheet,
  });

  final VoidCallback onSwitchToVoicesTab;
  final VoidCallback onOpenPlayerSheet;

  @override
  ConsumerState<GenerateScreen> createState() => _GenerateScreenState();
}

class _GenerateScreenState extends ConsumerState<GenerateScreen> {
  late final TextEditingController _textController;
  double _lastSnappedSpeed = 1.0;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController(
      text: ref.read(generationProvider).text,
    );
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);
    final accent = VaaniColors.accent(brightness);
    final errorColor = VaaniColors.error(brightness);

    final hasClip = ref.watch(audioPlayerProvider.select((s) => s.hasClip));
    final activeClipId =
        ref.watch(audioPlayerProvider.select((s) => s.activeClip?.id));
    final isPlaying = ref.watch(audioPlayerProvider.select((s) => s.isPlaying));
    final isGenerating =
        ref.watch(generationProvider.select((s) => s.isGenerating));
    final genProgress =
        ref.watch(generationProvider.select((s) => s.progress));
    final chunksCompleted =
        ref.watch(generationProvider.select((s) => s.chunksCompleted));
    final totalChunks =
        ref.watch(generationProvider.select((s) => s.totalChunks));
    final errorMessage =
        ref.watch(generationProvider.select((s) => s.errorMessage));
    final lastClip = ref.watch(generationProvider.select((s) => s.lastClip));
    final prefs = ref.watch(preferencesProvider);
    final installedAsync = ref.watch(installedVoicesStreamProvider);

    // Sync controller when Regenerate loads text from Library.
    ref.listen<String>(generationProvider.select((s) => s.text), (prev, next) {
      if (next != _textController.text) {
        _textController.value = TextEditingValue(
          text: next,
          selection: TextSelection.collapsed(offset: next.text.length),
        );
      }
    });

    final installedVoices = installedAsync.value ?? const <VoicesTableData>[];
    VoicesTableData? activeVoice;
    for (final v in installedVoices) {
      if (v.id == prefs.defaultVoiceId) {
        activeVoice = v;
        break;
      }
    }
    activeVoice ??= installedVoices.isNotEmpty ? installedVoices.first : null;

    final hasClipLoaded = lastClip != null && activeClipId == lastClip.id;

    final topInset = MediaQuery.paddingOf(context).top + 64;

    return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          VaaniSpacing.pageMargin,
          topInset,
          VaaniSpacing.pageMargin,
          hasClip ? 190 : 120,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Opaque text card with multiline input, Paste, Clear & 20k limit (F-01)
            AppGlass.card(
              context: context,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _textController,
                    maxLines: 8,
                    minLines: 5,
                    maxLength: 20000,
                    maxLengthEnforcement: MaxLengthEnforcement.enforced,
                    style: VaaniTypography.body(primary),
                    decoration: InputDecoration(
                      hintText:
                          'Type or paste text to speak offline…',
                      hintStyle: VaaniTypography.body(
                        secondary.withValues(alpha: 0.7),
                      ),
                      border: InputBorder.none,
                      counterText: '',
                    ),
                    onChanged: (value) {
                      ref.read(generationProvider.notifier).setText(value);
                    },
                  ),
                  Container(
                    height: 1,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    color: VaaniColors.divider(brightness),
                  ),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _textController,
                    builder: (context, value, _) {
                      final count = value.text.length;
                      final hasText = value.text.trim().isNotEmpty;
                      return Row(
                        children: [
                          Text(
                            '$count / 20,000',
                            style: VaaniTypography.caption(
                              count >= 19500 ? errorColor : secondary,
                            ),
                          ),
                          const Spacer(),
                          _CardTextAction(
                            icon: LucideIcons.clipboardPaste,
                            label: 'Paste',
                            onTap: () async {
                              final data =
                                  await Clipboard.getData(Clipboard.kTextPlain);
                              final pasted = data?.text;
                              if (pasted != null && pasted.isNotEmpty) {
                                unawaited(VaaniHaptics.light());
                                final combined = '${_textController.text}$pasted';
                                ref
                                    .read(generationProvider.notifier)
                                    .setText(combined);
                              }
                            },
                          ),
                          if (hasText) ...[
                            const SizedBox(width: VaaniSpacing.xs),
                            _CardTextAction(
                              icon: LucideIcons.x,
                              label: 'Clear',
                              onTap: () {
                                VaaniHaptics.light();
                                ref.read(generationProvider.notifier).setText('');
                              },
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: VaaniSpacing.md),

            // Glass voice chip + speaker selector (PRD §4.3 & F-04)
            Wrap(
              spacing: VaaniSpacing.xs,
              runSpacing: VaaniSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppGlass.chip(
                  context: context,
                  icon: LucideIcons.audioLines,
                  iconColor: activeVoice != null
                      ? Color(activeVoice.accentColorHex)
                      : accent,
                  label: activeVoice != null
                      ? '${activeVoice.name} · ${activeVoice.languageLabel}'
                      : 'Select a Voice',
                  semanticLabel: 'Change voice',
                  onTap: () {
                    VaaniHaptics.light();
                    unawaited(
                      AppGlass.showSheet<void>(
                        context: context,
                        builder: (_) => VoicePickerSheet(
                          onBrowseVoices: widget.onSwitchToVoicesTab,
                        ),
                      ),
                    );
                  },
                ),
                if (activeVoice != null && activeVoice.numSpeakers > 1)
                  AppGlass.chip(
                    context: context,
                    icon: LucideIcons.users,
                    label: 'Speaker #${prefs.selectedSpeakerId + 1}',
                    semanticLabel: 'Change speaker',
                    onTap: () {
                      VaaniHaptics.light();
                      AppGlass.showSheet<void>(
                        context: context,
                        builder: (_) => VoicePickerSheet(
                          onBrowseVoices: widget.onSwitchToVoicesTab,
                        ),
                      );
                    },
                  ),
              ],
            ),

            const SizedBox(height: VaaniSpacing.md),

            // Speed slider 0.5x – 2.0x inside opaque card (avoids nested glass shader)
            AppGlass.card(
              context: context,
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(LucideIcons.gauge, size: 16, color: secondary),
                      const SizedBox(width: 8),
                      Text('Speed', style: VaaniTypography.calloutMedium(primary)),
                      const Spacer(),
                      GestureDetector(
                        onTap: () {
                          VaaniHaptics.light();
                          ref
                              .read(preferencesProvider.notifier)
                              .setDefaultSpeed(1.0);
                        },
                        child: Text(
                          VaaniFormatters.speedLabel(prefs.defaultSpeed),
                          style: VaaniTypography.calloutMedium(accent),
                        ),
                      ),
                    ],
                  ),
                  AppGlass.slider(
                    context: context,
                    value: prefs.defaultSpeed,
                    min: 0.5,
                    max: 2.0,
                    divisions: 30,
                    label: VaaniFormatters.speedLabel(prefs.defaultSpeed),
                    onChanged: (raw) {
                      // Detent snap around 1.0x
                      final snapped = (raw - 1.0).abs() < 0.06 ? 1.0 : raw;
                      if (snapped == 1.0 && _lastSnappedSpeed != 1.0) {
                        VaaniHaptics.selection();
                      }
                      _lastSnappedSpeed = snapped;
                      ref
                          .read(preferencesProvider.notifier)
                          .setDefaultSpeed(snapped);
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: VaaniSpacing.md),

            // Primary Generate button morphing: Generate -> Progress + Cancel -> Play/Pause
            AnimatedSwitcher(
              duration: AppGlass.of(context).reduceMotion
                  ? const Duration(milliseconds: 140)
                  : const Duration(milliseconds: 280),
              child: _buildPrimaryControl(
                context: context,
                isGenerating: isGenerating,
                genProgress: genProgress,
                chunksCompleted: chunksCompleted,
                totalChunks: totalChunks,
                isPlaying: isPlaying,
                hasClipLoaded: hasClipLoaded,
                accent: accent,
                primary: primary,
                secondary: secondary,
              ),
            ),

            if (errorMessage != null) ...[
              const SizedBox(height: VaaniSpacing.sm),
              AppGlass.card(
                context: context,
                padding: const EdgeInsets.all(12),
                color: errorColor.withValues(alpha: 0.12),
                child: Row(
                  children: [
                    Icon(LucideIcons.circleAlert, color: errorColor, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        errorMessage,
                        style: VaaniTypography.callout(errorColor),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Result row: waveform, duration, and Share button morphing into Save as WAV / Share
            if (lastClip != null) ...[
              const SizedBox(height: VaaniSpacing.md),
              _ResultRow(
                clip: lastClip,
                onOpenPlayer: widget.onOpenPlayerSheet,
              ),
            ],
          ],
        ),
    );
  }

  Widget _buildPrimaryControl({
    required BuildContext context,
    required bool isGenerating,
    required double genProgress,
    required int chunksCompleted,
    required int totalChunks,
    required bool isPlaying,
    required bool hasClipLoaded,
    required Color accent,
    required Color primary,
    required Color secondary,
  }) {
    if (isGenerating) {
      return AppGlass.pill(
        key: const ValueKey('generating'),
        context: context,
        borderRadius: VaaniRadii.card,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 34,
              height: 34,
              child: CircularProgressIndicator(
                value: genProgress > 0 ? genProgress : null,
                strokeWidth: 3.2,
                color: accent,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    totalChunks > 1
                        ? 'Speaking chunk $chunksCompleted of $totalChunks…'
                        : 'Synthesising speech…',
                    style: VaaniTypography.calloutMedium(primary),
                  ),
                  Text(
                    'Playback starts as soon as first sentence is ready',
                    style: VaaniTypography.caption(secondary),
                  ),
                ],
              ),
            ),
            AppGlass.button(
              context: context,
              height: 40,
              width: 92,
              onTap: () {
                VaaniHaptics.light();
                ref.read(generationProvider.notifier).cancel();
              },
              child: Text(
                'Cancel',
                style: VaaniTypography.calloutMedium(
                  VaaniColors.error(Theme.of(context).brightness),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (hasClipLoaded) {
      return Row(
        key: const ValueKey('ready'),
        children: [
          Expanded(
            child: AppGlass.button(
              context: context,
              prominent: true,
              accentColor: accent,
              height: 54,
              onTap: () {
                VaaniHaptics.light();
                ref.read(audioPlayerProvider.notifier).togglePlayPause();
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isPlaying ? LucideIcons.pause : LucideIcons.play,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isPlaying ? 'Pause' : 'Play Clip',
                    style: VaaniTypography.headline(Colors.white),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: VaaniSpacing.xs),
          AppGlass.button(
            context: context,
            height: 54,
            width: 124,
            onTap: () {
              VaaniHaptics.light();
              ref.read(generationProvider.notifier).generate();
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(LucideIcons.sparkles, size: 18, color: accent),
                const SizedBox(width: 6),
                Text('Regen', style: VaaniTypography.calloutMedium(primary)),
              ],
            ),
          ),
        ],
      );
    }

    return AppGlass.button(
      key: const ValueKey('idle'),
      context: context,
      prominent: true,
      accentColor: accent,
      height: 56,
      semanticLabel: 'Generate speech',
      onTap: () {
        FocusScope.of(context).unfocus();
        VaaniHaptics.light();
        ref.read(generationProvider.notifier).generate();
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.sparkles, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text('Generate', style: VaaniTypography.headline(Colors.white)),
        ],
      ),
    );
  }
}

class _CardTextAction extends StatelessWidget {
  const _CardTextAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final secondary = VaaniColors.secondaryText(brightness);
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 16, color: secondary),
                const SizedBox(width: 4),
                Text(label, style: VaaniTypography.captionMedium(secondary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultRow extends ConsumerWidget {
  const _ResultRow({
    required this.clip,
    required this.onOpenPlayer,
  });

  final ClipsTableData clip;
  final VoidCallback onOpenPlayer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(audioPlayerProvider);
    final brightness = Theme.of(context).brightness;
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);
    final accent = Color(clip.accentColorHex);
    final isActive = playerState.activeClip?.id == clip.id;
    final totalMs = isActive && playerState.duration.inMilliseconds > 0
        ? playerState.duration.inMilliseconds
        : clip.durationMs;
    final progress = isActive && totalMs > 0
        ? (playerState.position.inMilliseconds / totalMs).clamp(0.0, 1.0)
        : 0.0;
    final bars = isActive && playerState.waveform.isNotEmpty
        ? playerState.waveform
        : AudioPlayerController.parseWaveform(clip.waveformJson);

    return AppGlass.card(
      context: context,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: onOpenPlayer,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 32,
                    child: CustomPaint(
                      size: const Size(double.infinity, 32),
                      painter: _WaveformPainter(
                        bars: bars.isNotEmpty
                            ? bars
                            : List.filled(36, 0.35),
                        progress: progress,
                        activeColor: accent,
                        inactiveColor: secondary.withValues(alpha: 0.25),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        VaaniFormatters.durationMs(clip.durationMs),
                        style: VaaniTypography.captionMedium(primary),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '· ${VaaniFormatters.bytes(clip.fileSizeBytes)} WAV',
                        style: VaaniTypography.caption(secondary),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: VaaniSpacing.sm),
          AppGlass.menu(
            context: context,
            semanticLabel: 'Export options',
            trigger: IgnorePointer(
              child: AppGlass.iconButton(
                context: context,
                icon: LucideIcons.share,
                semanticLabel: 'Share or save WAV',
                onPressed: () {},
                iconColor: accent,
              ),
            ),
            items: [
              AppGlassMenuItem(
                title: 'Save as WAV',
                icon: LucideIcons.download,
                onTap: () async {
                  try {
                    final saved = await ref
                        .read(wavExportServiceProvider)
                        .saveWavClip(clip);
                    if (saved != null && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Saved WAV to $saved')),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Save failed: $e')),
                      );
                    }
                  }
                },
              ),
              AppGlassMenuItem(
                title: 'Share',
                icon: LucideIcons.share2,
                onTap: () async {
                  try {
                    await ref.read(wavExportServiceProvider).shareClip(clip);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Share failed: $e')),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter({
    required this.bars,
    required this.progress,
    required this.activeColor,
    required this.inactiveColor,
  });

  final List<double> bars;
  final double progress;
  final Color activeColor;
  final Color inactiveColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    final count = bars.length;
    final slotW = size.width / count;
    final barW = (slotW * 0.58).clamp(2.0, 5.0);
    final activePaint = Paint()..color = activeColor;
    final inactivePaint = Paint()..color = inactiveColor;

    for (var i = 0; i < count; i++) {
      final norm = bars[i].clamp(0.12, 1.0);
      final barH = size.height * norm;
      final left = i * slotW + (slotW - barW) / 2;
      final top = (size.height - barH) / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, barW, barH),
        const Radius.circular(99),
      );
      final ratio = i / count;
      canvas.drawRRect(rect, ratio <= progress ? activePaint : inactivePaint);
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.bars != bars ||
      oldDelegate.activeColor != activeColor;
}
