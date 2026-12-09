import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/glass/app_glass.dart';
import '../../core/theme/vaani_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../data/catalog/voice_catalog.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../data/repositories/voice_repository.dart';
import '../../services/download/voice_download_service.dart';

/// Three-page Liquid Glass onboarding (PRD F-10 & §4.3 Onboarding).
///
/// 1. What Vaani does (works fully offline).
/// 2. Pick and download a default voice (~34 MB Lessac / Amy / Rohan).
/// 3. Ready.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;
  String _selectedVoiceId = VoiceCatalog.defaultVoiceId;

  static const _starterIds = [
    'en_US-lessac-medium-int8',
    'en_US-amy-medium-int8',
    'hi_IN-rohan-medium-int8',
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);
    final accent = VaaniColors.accent(brightness);
    final bg = VaaniColors.background(brightness);

    final voices =
        ref.watch(voicesStreamProvider).value ?? const <VoicesTableData>[];
    final starters =
        voices.where((v) => _starterIds.contains(v.id)).toList();

    VoicesTableData? selectedVoice;
    for (final v in starters) {
      if (v.id == _selectedVoiceId) {
        selectedVoice = v;
        break;
      }
    }
    selectedVoice ??= starters.isNotEmpty ? starters.first : null;

    final status = selectedVoice != null
        ? VoiceDownloadStatus.parse(selectedVoice.downloadState)
        : VoiceDownloadStatus.notDownloaded;

    return AppGlass.scaffold(
      context: context,
      background: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0.0, -0.4),
            radius: 1.15,
            colors: [
              accent.withValues(
                alpha: brightness == Brightness.dark ? 0.24 : 0.16,
              ),
              bg,
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(VaaniSpacing.pageMargin),
          child: Column(
            children: [
              const SizedBox(height: VaaniSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < 3; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _pageIndex ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _pageIndex
                            ? accent
                            : secondary.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                ],
              ),
              Expanded(
                child: PageView(
                  controller: _pageController,
                  physics: const NeverScrollableScrollPhysics(),
                  onPageChanged: (i) => setState(() => _pageIndex = i),
                  children: [
                    _buildPageOne(context, primary, secondary, accent),
                    _buildPageTwo(
                      context,
                      primary,
                      secondary,
                      accent,
                      starters,
                      selectedVoice,
                      status,
                    ),
                    _buildPageThree(
                      context,
                      primary,
                      secondary,
                      accent,
                      selectedVoice,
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

  Widget _buildPageOne(
    BuildContext context,
    Color primary,
    Color secondary,
    Color accent,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(),
        AppGlass.pill(
          context: context,
          borderRadius: VaaniRadii.card,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Icon(LucideIcons.audioLines, size: 34, color: accent),
              ),
              const SizedBox(height: VaaniSpacing.lg),
              Text(
                'Vaani',
                style: VaaniTypography.largeTitle(primary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: VaaniSpacing.sm),
              Text(
                'Free, natural speech generated completely on your device. No accounts, no limits, and zero internet required after downloading a voice.',
                style: VaaniTypography.body(secondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const Spacer(),
        AppGlass.button(
          context: context,
          prominent: true,
          accentColor: accent,
          onTap: () {
            VaaniHaptics.light();
            _pageController.animateToPage(
              1,
              duration: AppGlass.of(context).reduceMotion
                  ? const Duration(milliseconds: 120)
                  : const Duration(milliseconds: 340),
              curve: Curves.easeOutCubic,
            );
          },
          child: Text(
            'Continue',
            style: VaaniTypography.headline(Colors.white),
          ),
        ),
        const SizedBox(height: VaaniSpacing.md),
      ],
    );
  }

  Widget _buildPageTwo(
    BuildContext context,
    Color primary,
    Color secondary,
    Color accent,
    List<VoicesTableData> starters,
    VoicesTableData? selectedVoice,
    VoiceDownloadStatus status,
  ) {
    final progress = (selectedVoice != null &&
            selectedVoice.archiveSizeBytes > 0)
        ? (selectedVoice.downloadedBytes / selectedVoice.archiveSizeBytes)
            .clamp(0.0, 1.0)
        : 0.0;

    return Column(
      children: [
        const Spacer(),
        AppGlass.pill(
          context: context,
          borderRadius: VaaniRadii.card,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Pick your first voice',
                style: VaaniTypography.title(primary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: VaaniSpacing.xs),
              Text(
                'Choose a starter voice (~35 MB) to download once for offline use.',
                style: VaaniTypography.callout(secondary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: VaaniSpacing.md),
              for (final voice in starters) ...[
                _StarterVoiceRow(
                  voice: voice,
                  selected: voice.id == _selectedVoiceId,
                  enabled: status != VoiceDownloadStatus.downloading &&
                      status != VoiceDownloadStatus.extracting,
                  onTap: () {
                    VaaniHaptics.light();
                    setState(() => _selectedVoiceId = voice.id);
                    ref
                        .read(preferencesProvider.notifier)
                        .setDefaultVoiceId(voice.id);
                  },
                ),
                const SizedBox(height: VaaniSpacing.xs),
              ],
              if (status == VoiceDownloadStatus.downloading ||
                  status == VoiceDownloadStatus.extracting ||
                  status == VoiceDownloadStatus.paused) ...[
                const SizedBox(height: VaaniSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: status == VoiceDownloadStatus.extracting
                        ? null
                        : progress,
                    minHeight: 6,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  status == VoiceDownloadStatus.extracting
                      ? 'Verifying checksum & unpacking voice…'
                      : status == VoiceDownloadStatus.paused
                          ? 'Paused (${VaaniFormatters.bytes(selectedVoice?.downloadedBytes ?? 0)})'
                          : 'Downloading ${(progress * 100).round()}%…',
                  textAlign: TextAlign.center,
                  style: VaaniTypography.caption(secondary),
                ),
              ],
              if (selectedVoice?.errorMessage != null) ...[
                const SizedBox(height: VaaniSpacing.xs),
                Text(
                  selectedVoice!.errorMessage!,
                  textAlign: TextAlign.center,
                  style: VaaniTypography.caption(
                    VaaniColors.error(Theme.of(context).brightness),
                  ),
                ),
              ],
            ],
          ),
        ),
        const Spacer(),
        if (status == VoiceDownloadStatus.installed)
          AppGlass.button(
            context: context,
            prominent: true,
            accentColor: VaaniColors.success,
            onTap: () {
              VaaniHaptics.medium();
              _pageController.animateToPage(
                2,
                duration: AppGlass.of(context).reduceMotion
                    ? const Duration(milliseconds: 120)
                    : const Duration(milliseconds: 340),
                curve: Curves.easeOutCubic,
              );
            },
            child: Text(
              'Voice Installed — Next',
              style: VaaniTypography.headline(Colors.white),
            ),
          )
        else if (status == VoiceDownloadStatus.downloading)
          AppGlass.button(
            context: context,
            onTap: () {
              if (selectedVoice != null) {
                ref.read(voiceDownloadServiceProvider).pause(selectedVoice.id);
              }
            },
            child: Text(
              'Pause Download',
              style: VaaniTypography.headline(primary),
            ),
          )
        else
          AppGlass.button(
            context: context,
            prominent: true,
            accentColor: accent,
            onTap: selectedVoice == null
                ? null
                : () async {
                    unawaited(VaaniHaptics.light());
                    await ref
                        .read(preferencesProvider.notifier)
                        .setDefaultVoiceId(selectedVoice.id);
                    await ref
                        .read(voiceDownloadServiceProvider)
                        .startOrResume(selectedVoice.id);
                    if (!mounted) return;
                    final updated = await ref
                        .read(voiceRepositoryProvider)
                        .getVoice(selectedVoice.id);
                    if (updated?.downloadState ==
                            VoiceDownloadStatus.installed.name &&
                        mounted) {
                      unawaited(
                        _pageController.animateToPage(
                          2,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                        ),
                      );
                    }
                  },
            child: Text(
              status == VoiceDownloadStatus.paused
                  ? 'Resume Download'
                  : 'Download & Continue',
              style: VaaniTypography.headline(Colors.white),
            ),
          ),
        const SizedBox(height: VaaniSpacing.xs),
        TextButton(
          onPressed: () {
            ref.read(preferencesProvider.notifier).setOnboardingCompleted(true);
          },
          child: Text(
            'Skip for now',
            style: VaaniTypography.callout(secondary),
          ),
        ),
      ],
    );
  }

  Widget _buildPageThree(
    BuildContext context,
    Color primary,
    Color secondary,
    Color accent,
    VoicesTableData? voice,
  ) {
    return Column(
      children: [
        const Spacer(),
        AppGlass.pill(
          context: context,
          borderRadius: VaaniRadii.card,
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: VaaniColors.success.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: const Icon(
                  LucideIcons.check,
                  size: 34,
                  color: VaaniColors.success,
                ),
              ),
              const SizedBox(height: VaaniSpacing.lg),
              Text(
                'You’re ready',
                style: VaaniTypography.largeTitle(primary),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: VaaniSpacing.sm),
              Text(
                voice != null
                    ? '${voice.name} (${voice.languageLabel}) is installed and ready offline. Type anything to generate natural speech.'
                    : 'Vaani is ready. Visit the Voices tab anytime to add offline voices.',
                style: VaaniTypography.body(secondary),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const Spacer(),
        AppGlass.button(
          context: context,
          prominent: true,
          accentColor: accent,
          onTap: () {
            VaaniHaptics.medium();
            ref.read(preferencesProvider.notifier).setOnboardingCompleted(true);
          },
          child: Text(
            'Start Generating',
            style: VaaniTypography.headline(Colors.white),
          ),
        ),
        const SizedBox(height: VaaniSpacing.md),
      ],
    );
  }
}

class _StarterVoiceRow extends StatelessWidget {
  const _StarterVoiceRow({
    required this.voice,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final VoicesTableData voice;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);
    final accent = Color(voice.accentColorHex);

    return AppGlass.card(
      context: context,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(VaaniRadii.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              Icon(
                selected ? LucideIcons.circleCheck : LucideIcons.circle,
                color: selected ? accent : secondary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(voice.name, style: VaaniTypography.headline(primary)),
                    Text(
                      '${voice.languageLabel} · ${VaaniFormatters.bytes(voice.archiveSizeBytes)}',
                      style: VaaniTypography.caption(secondary),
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
