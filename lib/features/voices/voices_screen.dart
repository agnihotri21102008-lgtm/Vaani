import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/glass/app_glass.dart';
import '../../core/theme/vaani_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../data/repositories/voice_repository.dart';
import '../../services/audio/audio_player_service.dart';
import '../../services/download/voice_download_service.dart';
import '../../services/tts/tts_isolate_service.dart';

class VoicesScreen extends ConsumerStatefulWidget {
  const VoicesScreen({super.key});

  @override
  ConsumerState<VoicesScreen> createState() => _VoicesScreenState();
}

class _VoicesScreenState extends ConsumerState<VoicesScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedFilter = 0; // 0: All, 1: English, 2: Hindi, 3: More
  String? _previewingVoiceId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);
    final accent = VaaniColors.accent(brightness);
    final voicesAsync = ref.watch(voicesStreamProvider);
    final prefs = ref.watch(preferencesProvider);
    final hasClip = ref.watch(audioPlayerProvider.select((s) => s.hasClip));

    final topInset = MediaQuery.paddingOf(context).top + 64;

    return voicesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(VaaniSpacing.pageMargin),
            child: Text(
              'Unable to load voice catalogue: $err',
              style: VaaniTypography.callout(secondary),
            ),
          ),
        ),
        data: (voices) {
          final installedCount = voices
              .where((v) =>
                  v.downloadState == VoiceDownloadStatus.installed.name)
              .length;
          final totalStorageBytes = voices.fold<int>(
            0,
            (sum, v) => sum + v.diskUsageBytes + (v.downloadState == VoiceDownloadStatus.paused.name ? v.downloadedBytes : 0),
          );

          final query = _searchController.text.trim().toLowerCase();
          final filtered = voices.where((v) {
            if (_selectedFilter == 1 && !v.languageCode.startsWith('en')) {
              return false;
            }
            if (_selectedFilter == 2 && !v.languageCode.startsWith('hi')) {
              return false;
            }
            if (_selectedFilter == 3 &&
                (v.languageCode.startsWith('en') ||
                    v.languageCode.startsWith('hi'))) {
              return false;
            }
            if (query.isEmpty) return true;
            return v.name.toLowerCase().contains(query) ||
                v.languageLabel.toLowerCase().contains(query) ||
                v.qualityTier.toLowerCase().contains(query);
          }).toList();

          return CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  VaaniSpacing.pageMargin,
                  topInset,
                  VaaniSpacing.pageMargin,
                  VaaniSpacing.sm,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Storage summary card
                      AppGlass.card(
                        context: context,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                LucideIcons.hardDrive,
                                color: accent,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: VaaniSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '$installedCount voice${installedCount == 1 ? '' : 's'} installed',
                                    style: VaaniTypography.headline(primary),
                                  ),
                                  Text(
                                    '${VaaniFormatters.bytes(totalStorageBytes)} used on device'
                                    '${prefs.wifiOnlyDownloads ? ' · Wi-Fi only' : ''}',
                                    style: VaaniTypography.caption(secondary),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: VaaniSpacing.sm),
                      AppGlass.searchBar(
                        context: context,
                        controller: _searchController,
                        placeholder: 'Search voices or languages',
                        onChanged: (_) => setState(() {}),
                        onClear: () => setState(() {}),
                      ),
                      const SizedBox(height: VaaniSpacing.sm),
                      AppGlass.segmentedControl(
                        context: context,
                        selectedIndex: _selectedFilter,
                        segments: const [
                          AppGlassSegmentItem(label: 'All'),
                          AppGlassSegmentItem(label: 'English'),
                          AppGlassSegmentItem(label: 'Hindi'),
                          AppGlassSegmentItem(label: 'More'),
                        ],
                        onSegmentSelected: (idx) {
                          setState(() => _selectedFilter = idx);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              if (filtered.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Text(
                      'No voices match your filter.',
                      style: VaaniTypography.callout(secondary),
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    VaaniSpacing.pageMargin,
                    VaaniSpacing.xs,
                    VaaniSpacing.pageMargin,
                    hasClip ? 190 : 120,
                  ),
                  sliver: SliverList.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: VaaniSpacing.sm),
                    itemBuilder: (context, index) {
                      final voice = filtered[index];
                      return _VoiceCard(
                        voice: voice,
                        isDefault: voice.id == prefs.defaultVoiceId,
                        isPreviewing: _previewingVoiceId == voice.id,
                        onPreview: () => _handlePreview(voice),
                        onDownloadOrResume: () {
                          VaaniHaptics.light();
                          ref
                              .read(voiceDownloadServiceProvider)
                              .startOrResume(voice.id);
                        },
                        onPause: () {
                          VaaniHaptics.light();
                          ref
                              .read(voiceDownloadServiceProvider)
                              .pause(voice.id);
                        },
                        onSelectDefault: () {
                          VaaniHaptics.light();
                          ref
                              .read(preferencesProvider.notifier)
                              .setDefaultVoiceId(voice.id);
                        },
                        onDelete: () => _confirmDelete(voice),
                        onOpenModelCard: () => _openModelCard(voice),
                      );
                    },
                  ),
                ),
            ],
          );
        },
      );
  }

  Future<void> _handlePreview(VoicesTableData voice) async {
    if (voice.downloadState != VoiceDownloadStatus.installed.name) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Download ${voice.name} first to preview its offline Piper speech.',
            ),
          ),
        );
      }
      return;
    }

    setState(() => _previewingVoiceId = voice.id);
    try {
      final wavPath = await ref
          .read(ttsIsolateServiceProvider)
          .synthesizeVoicePreview(voice);
      if (!mounted || _previewingVoiceId != voice.id) return;
      await ref.read(audioPlayerProvider.notifier).playPreviewFile(wavPath);
    } catch (e) {
      if (mounted && _previewingVoiceId == voice.id) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Preview failed: $e')),
        );
      }
    } finally {
      if (mounted && _previewingVoiceId == voice.id) {
        setState(() => _previewingVoiceId = null);
      }
    }
  }

  Future<void> _confirmDelete(VoicesTableData voice) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${voice.name}?'),
        content: Text(
          'Removes ${VaaniFormatters.bytes(voice.diskUsageBytes > 0 ? voice.diskUsageBytes : voice.downloadedBytes)} from device storage. You can re-download anytime.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Delete',
              style: TextStyle(
                color: VaaniColors.error(Theme.of(ctx).brightness),
              ),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(voiceDownloadServiceProvider).delete(voice.id);
    }
  }

  Future<void> _openModelCard(VoicesTableData voice) async {
    final uri = Uri.tryParse(voice.modelCardUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}

class _VoiceCard extends StatelessWidget {
  const _VoiceCard({
    required this.voice,
    required this.isDefault,
    required this.isPreviewing,
    required this.onPreview,
    required this.onDownloadOrResume,
    required this.onPause,
    required this.onSelectDefault,
    required this.onDelete,
    required this.onOpenModelCard,
  });

  final VoicesTableData voice;
  final bool isDefault;
  final bool isPreviewing;
  final VoidCallback onPreview;
  final VoidCallback onDownloadOrResume;
  final VoidCallback onPause;
  final VoidCallback onSelectDefault;
  final VoidCallback onDelete;
  final VoidCallback onOpenModelCard;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);
    final accent = Color(voice.accentColorHex);
    final status = VoiceDownloadStatus.parse(voice.downloadState);
    final progress = voice.archiveSizeBytes > 0
        ? (voice.downloadedBytes / voice.archiveSizeBytes).clamp(0.0, 1.0)
        : 0.0;

    return AppGlass.card(
      context: context,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(LucideIcons.audioLines, color: accent, size: 22),
              ),
              const SizedBox(width: VaaniSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            voice.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: VaaniTypography.headline(primary),
                          ),
                        ),
                        if (isDefault &&
                            status == VoiceDownloadStatus.installed) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: VaaniColors.success.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Active',
                              style: VaaniTypography.captionMedium(
                                VaaniColors.success,
                              ).copyWith(fontSize: 11),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${voice.languageLabel} · ${voice.qualityTier} · ${VaaniFormatters.bytes(voice.archiveSizeBytes)}'
                      '${voice.numSpeakers > 1 ? ' · ${voice.numSpeakers} speakers' : ''}',
                      style: VaaniTypography.caption(secondary),
                    ),
                  ],
                ),
              ),
              // Licence badge (tappable to view model card)
              Semantics(
                button: true,
                label: 'View model card and ${voice.license} licence',
                child: InkWell(
                  onTap: onOpenModelCard,
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: VaaniColors.background(brightness),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      voice.license,
                      style: VaaniTypography.captionMedium(secondary)
                          .copyWith(fontSize: 11),
                    ),
                  ),
                ),
              ),
            ],
          ),

          if (status == VoiceDownloadStatus.downloading ||
              status == VoiceDownloadStatus.paused ||
              status == VoiceDownloadStatus.extracting) ...[
            const SizedBox(height: VaaniSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: status == VoiceDownloadStatus.extracting
                    ? null
                    : progress,
                minHeight: 5,
                color: accent,
                backgroundColor: VaaniColors.divider(brightness),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              status == VoiceDownloadStatus.extracting
                  ? 'Verifying checksum & extracting model…'
                  : status == VoiceDownloadStatus.paused
                      ? 'Paused · ${VaaniFormatters.bytes(voice.downloadedBytes)} / ${VaaniFormatters.bytes(voice.archiveSizeBytes)}'
                      : 'Downloading · ${(progress * 100).round()}% (${VaaniFormatters.bytes(voice.downloadedBytes)})',
              style: VaaniTypography.caption(secondary),
            ),
          ],

          if (voice.errorMessage != null) ...[
            const SizedBox(height: VaaniSpacing.xs),
            Text(
              voice.errorMessage!,
              style: VaaniTypography.caption(VaaniColors.error(brightness)),
            ),
          ],

          const SizedBox(height: VaaniSpacing.sm),

          Row(
            children: [
              // Preview button (opaque pill inside scrolling list for 60/120fps)
              _CardPillButton(
                onTap: isPreviewing ? null : onPreview,
                backgroundColor: VaaniColors.background(brightness),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (isPreviewing)
                      SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: accent,
                        ),
                      )
                    else
                      Icon(LucideIcons.volume2, size: 16, color: accent),
                    const SizedBox(width: 6),
                    Text(
                      'Preview',
                      style: VaaniTypography.captionMedium(primary),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              _buildDownloadAction(
                context: context,
                status: status,
                progress: progress,
                accent: accent,
                primary: primary,
                brightness: brightness,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadAction({
    required BuildContext context,
    required VoiceDownloadStatus status,
    required double progress,
    required Color accent,
    required Color primary,
    required Brightness brightness,
  }) {
    switch (status) {
      case VoiceDownloadStatus.notDownloaded:
      case VoiceDownloadStatus.error:
        return _CardPillButton(
          width: 132,
          backgroundColor: accent,
          onTap: onDownloadOrResume,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(LucideIcons.download, size: 16, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                status == VoiceDownloadStatus.error ? 'Retry' : 'Download',
                style: VaaniTypography.captionMedium(Colors.white),
              ),
            ],
          ),
        );

      case VoiceDownloadStatus.downloading:
        return _CardPillButton(
          width: 132,
          backgroundColor: VaaniColors.background(brightness),
          onTap: onPause,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 2.5,
                  color: accent,
                ),
              ),
              const SizedBox(width: 8),
              Text('Pause', style: VaaniTypography.captionMedium(primary)),
            ],
          ),
        );

      case VoiceDownloadStatus.paused:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CardIconButton(
              icon: LucideIcons.trash2,
              semanticLabel: 'Cancel download',
              color: VaaniColors.error(brightness),
              backgroundColor: VaaniColors.background(brightness),
              onPressed: onDelete,
            ),
            const SizedBox(width: 6),
            _CardPillButton(
              width: 110,
              backgroundColor: accent,
              onTap: onDownloadOrResume,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(LucideIcons.play, size: 15, color: Colors.white),
                  const SizedBox(width: 6),
                  Text(
                    'Resume',
                    style: VaaniTypography.captionMedium(Colors.white),
                  ),
                ],
              ),
            ),
          ],
        );

      case VoiceDownloadStatus.extracting:
        return SizedBox(
          height: 42,
          width: 132,
          child: Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: accent),
            ),
          ),
        );

      case VoiceDownloadStatus.installed:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isDefault)
              _CardPillButton(
                width: 92,
                backgroundColor: VaaniColors.background(brightness),
                onTap: onSelectDefault,
                child: Text(
                  'Use',
                  style: VaaniTypography.captionMedium(accent),
                ),
              )
            else
              Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: VaaniColors.success.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.check,
                      size: 16,
                      color: VaaniColors.success,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Installed',
                      style: VaaniTypography.captionMedium(VaaniColors.success),
                    ),
                  ],
                ),
              ),
            const SizedBox(width: 6),
            _CardIconButton(
              icon: LucideIcons.trash2,
              semanticLabel: 'Delete ${voice.name}',
              color: VaaniColors.error(brightness),
              backgroundColor: VaaniColors.background(brightness),
              onPressed: onDelete,
            ),
          ],
        );
    }
  }
}

class _CardPillButton extends StatelessWidget {
  const _CardPillButton({
    required this.backgroundColor,
    required this.onTap,
    required this.child,
    this.width = 112,
  });

  final Color backgroundColor;
  final VoidCallback? onTap;
  final Widget child;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      width: width,
      child: Material(
        color: backgroundColor,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(child: child),
        ),
      ),
    );
  }
}

class _CardIconButton extends StatelessWidget {
  const _CardIconButton({
    required this.icon,
    required this.semanticLabel,
    required this.color,
    required this.backgroundColor,
    required this.onPressed,
  });

  final IconData icon;
  final String semanticLabel;
  final Color color;
  final Color backgroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: SizedBox(
        width: 42,
        height: 42,
        child: Material(
          color: backgroundColor,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: Icon(icon, size: 18, color: color),
          ),
        ),
      ),
    );
  }
}
