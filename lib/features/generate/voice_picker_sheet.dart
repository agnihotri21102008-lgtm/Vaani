import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/glass/app_glass.dart';
import '../../core/theme/vaani_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../data/repositories/voice_repository.dart';

/// Morphing sheet for switching between installed voices and multi-speaker IDs.
class VoicePickerSheet extends ConsumerWidget {
  const VoicePickerSheet({
    super.key,
    required this.onBrowseVoices,
  });

  final VoidCallback onBrowseVoices;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final brightness = Theme.of(context).brightness;
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);
    final accent = VaaniColors.accent(brightness);
    final prefs = ref.watch(preferencesProvider);
    final voicesAsync = ref.watch(voicesStreamProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        VaaniSpacing.pageMargin,
        VaaniSpacing.sm,
        VaaniSpacing.pageMargin,
        VaaniSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Choose Voice',
                  style: VaaniTypography.title(primary),
                ),
              ),
              AppGlass.button(
                context: context,
                height: 38,
                width: 112,
                onTap: () {
                  Navigator.of(context).pop();
                  onBrowseVoices();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'All Voices',
                    style: VaaniTypography.captionMedium(accent),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: VaaniSpacing.md),
          Expanded(
            child: voicesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text(
                  'Failed to load voices: $err',
                  style: VaaniTypography.callout(secondary),
                ),
              ),
              data: (voices) {
                final installed = voices
                    .where((v) =>
                        v.downloadState == VoiceDownloadStatus.installed.name)
                    .toList();

                if (installed.isEmpty) {
                  return Center(
                    child: AppGlass.card(
                      context: context,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(LucideIcons.audioLines, size: 36, color: accent),
                          const SizedBox(height: VaaniSpacing.sm),
                          Text(
                            'No voices installed yet',
                            style: VaaniTypography.headline(primary),
                          ),
                          const SizedBox(height: VaaniSpacing.xs),
                          Text(
                            'Download a voice from the Voices tab to generate offline speech.',
                            textAlign: TextAlign.center,
                            style: VaaniTypography.callout(secondary),
                          ),
                          const SizedBox(height: VaaniSpacing.md),
                          AppGlass.button(
                            context: context,
                            prominent: true,
                            onTap: () {
                              Navigator.of(context).pop();
                              onBrowseVoices();
                            },
                            child: Text(
                              'Browse Voices',
                              style: VaaniTypography.headline(Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                VoicesTableData? selectedVoice;
                for (final v in installed) {
                  if (v.id == prefs.defaultVoiceId) {
                    selectedVoice = v;
                    break;
                  }
                }
                selectedVoice ??= installed.first;

                return ListView(
                  children: [
                    for (final voice in installed) ...[
                      _VoiceOptionCard(
                        voice: voice,
                        isSelected: voice.id == selectedVoice.id,
                        onTap: () {
                          VaaniHaptics.light();
                          ref
                              .read(preferencesProvider.notifier)
                              .setDefaultVoiceId(voice.id);
                          if (voice.numSpeakers <= 1) {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                      const SizedBox(height: VaaniSpacing.sm),
                    ],
                    if (selectedVoice.numSpeakers > 1) ...[
                      const SizedBox(height: VaaniSpacing.xs),
                      Text(
                        'Speaker (${selectedVoice.numSpeakers} available)',
                        style: VaaniTypography.headline(primary),
                      ),
                      const SizedBox(height: VaaniSpacing.xs),
                      AppGlass.card(
                        context: context,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Speaker #${prefs.selectedSpeakerId + 1}',
                                  style: VaaniTypography.calloutMedium(primary),
                                ),
                                Text(
                                  'ID ${prefs.selectedSpeakerId}',
                                  style: VaaniTypography.caption(secondary),
                                ),
                              ],
                            ),
                            const SizedBox(height: VaaniSpacing.xs),
                            AppGlass.slider(
                              context: context,
                              value: prefs.selectedSpeakerId
                                  .clamp(0, selectedVoice.numSpeakers - 1)
                                  .toDouble(),
                              min: 0,
                              max: (selectedVoice.numSpeakers - 1).toDouble(),
                              divisions: selectedVoice.numSpeakers - 1,
                              onChanged: (v) {
                                ref
                                    .read(preferencesProvider.notifier)
                                    .setSelectedSpeakerId(v.round());
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _VoiceOptionCard extends StatelessWidget {
  const _VoiceOptionCard({
    required this.voice,
    required this.isSelected,
    required this.onTap,
  });

  final VoicesTableData voice;
  final bool isSelected;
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
        onTap: onTap,
        borderRadius: BorderRadius.circular(VaaniRadii.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(LucideIcons.audioLines, color: accent, size: 20),
              ),
              const SizedBox(width: VaaniSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(voice.name, style: VaaniTypography.headline(primary)),
                    const SizedBox(height: 2),
                    Text(
                      '${voice.languageLabel} · ${voice.qualityTier}'
                      '${voice.numSpeakers > 1 ? ' · ${voice.numSpeakers} speakers' : ''}'
                      ' · ${VaaniFormatters.bytes(voice.diskUsageBytes)}',
                      style: VaaniTypography.caption(secondary),
                    ),
                  ],
                ),
              ),
              if (isSelected)
                Icon(LucideIcons.check, color: accent, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
