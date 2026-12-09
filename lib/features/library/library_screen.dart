import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../core/glass/app_glass.dart';
import '../../core/theme/vaani_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/clip_repository.dart';
import '../../services/audio/audio_player_service.dart';
import '../../services/export/wav_export_service.dart';
import '../generate/generation_controller.dart';

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({
    super.key,
    required this.onRegenerateNavigate,
  });

  final VoidCallback onRegenerateNavigate;

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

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
    final errorColor = VaaniColors.error(brightness);

    final clipsAsync = ref.watch(clipsStreamProvider(_query));
    final hasClip = ref.watch(audioPlayerProvider.select((s) => s.hasClip));
    final activeClipId =
        ref.watch(audioPlayerProvider.select((s) => s.activeClip?.id));
    final isPlaying = ref.watch(audioPlayerProvider.select((s) => s.isPlaying));

    final topInset = MediaQuery.paddingOf(context).top + 64;

    return Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              VaaniSpacing.pageMargin,
              topInset,
              VaaniSpacing.pageMargin,
              VaaniSpacing.sm,
            ),
            child: AppGlass.searchBar(
              context: context,
              controller: _searchController,
              placeholder: 'Search clips, voices, or text',
              onChanged: (v) => setState(() => _query = v),
              onClear: () => setState(() => _query = ''),
            ),
          ),
          Expanded(
            child: clipsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Text(
                  'Failed to load library: $err',
                  style: VaaniTypography.callout(secondary),
                ),
              ),
              data: (clips) {
                if (clips.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(VaaniSpacing.lg),
                      child: AppGlass.card(
                        context: context,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              LucideIcons.library,
                              size: 38,
                              color: accent,
                            ),
                            const SizedBox(height: VaaniSpacing.sm),
                            Text(
                              _query.isEmpty
                                  ? 'No saved clips yet'
                                  : 'No matching clips',
                              style: VaaniTypography.headline(primary),
                            ),
                            const SizedBox(height: VaaniSpacing.xs),
                            Text(
                              _query.isEmpty
                                  ? 'Generated speech clips appear here automatically and stay saved offline.'
                                  : 'Try a different keyword or clear the search bar.',
                              textAlign: TextAlign.center,
                              style: VaaniTypography.callout(secondary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.fromLTRB(
                    VaaniSpacing.pageMargin,
                    VaaniSpacing.xs,
                    VaaniSpacing.pageMargin,
                    hasClip ? 190 : 120,
                  ),
                  itemCount: clips.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: VaaniSpacing.xs),
                  itemBuilder: (context, index) {
                    final clip = clips[index];
                    final isCurrent = activeClipId == clip.id;
                    final clipAccent = Color(clip.accentColorHex);

                    return AppGlass.listTile(
                      context: context,
                      onTap: () {
                        VaaniHaptics.light();
                        ref
                            .read(audioPlayerProvider.notifier)
                            .loadAndPlayClip(clip);
                      },
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: clipAccent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          isCurrent && isPlaying
                              ? LucideIcons.volume2
                              : LucideIcons.play,
                          color: clipAccent,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        clip.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VaaniTypography.headline(
                          isCurrent ? clipAccent : primary,
                        ),
                      ),
                      subtitle: Text(
                        '${clip.voiceName} · ${VaaniFormatters.durationMs(clip.durationMs)} · ${VaaniFormatters.relativeDate(clip.createdAt)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: VaaniTypography.caption(secondary),
                      ),
                      trailing: Text(
                        VaaniFormatters.bytes(clip.fileSizeBytes),
                        style: VaaniTypography.caption(secondary),
                      ),
                      trailingSwipeActions: [
                        AppGlassSwipeAction(
                          icon: LucideIcons.share2,
                          label: 'Share',
                          backgroundColor: accent,
                          onTap: () => _shareClip(clip),
                        ),
                        AppGlassSwipeAction(
                          icon: LucideIcons.trash2,
                          label: 'Delete',
                          backgroundColor: errorColor,
                          isDestructive: true,
                          onTap: () => _deleteClip(clip),
                        ),
                      ],
                      contextMenuActions: [
                        AppGlassMenuItem(
                          title: 'Play',
                          icon: LucideIcons.play,
                          onTap: () {
                            ref
                                .read(audioPlayerProvider.notifier)
                                .loadAndPlayClip(clip);
                          },
                        ),
                        AppGlassMenuItem(
                          title: 'Rename',
                          icon: LucideIcons.pencil,
                          onTap: () => _renameClip(clip),
                        ),
                        AppGlassMenuItem(
                          title: 'Regenerate',
                          icon: LucideIcons.sparkles,
                          onTap: () {
                            ref
                                .read(generationProvider.notifier)
                                .loadForRegenerate(clip);
                            widget.onRegenerateNavigate();
                          },
                        ),
                        AppGlassMenuItem(
                          title: 'Save as WAV',
                          icon: LucideIcons.download,
                          onTap: () => _saveWavClip(clip),
                        ),
                        AppGlassMenuItem(
                          title: 'Share',
                          icon: LucideIcons.share2,
                          onTap: () => _shareClip(clip),
                        ),
                        AppGlassMenuItem(
                          title: 'Delete',
                          icon: LucideIcons.trash2,
                          isDestructive: true,
                          onTap: () => _deleteClip(clip),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
    );
  }

  Future<void> _renameClip(ClipsTableData clip) async {
    final controller = TextEditingController(text: clip.title);
    final updated = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rename Clip'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Clip title'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    Future<void>.delayed(
      const Duration(milliseconds: 350),
      controller.dispose,
    );
    if (updated != null && updated.trim().isNotEmpty) {
      await ref.read(clipRepositoryProvider).renameClip(clip.id, updated);
    }
  }

  Future<void> _deleteClip(ClipsTableData clip) async {
    if (ref.read(audioPlayerProvider).activeClip?.id == clip.id) {
      await ref.read(audioPlayerProvider.notifier).stopAndClear();
    }
    await ref.read(clipRepositoryProvider).deleteClip(clip.id);
  }

  Future<void> _shareClip(ClipsTableData clip) async {
    try {
      await ref.read(wavExportServiceProvider).shareClip(clip);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Share failed: $e')),
        );
      }
    }
  }

  Future<void> _saveWavClip(ClipsTableData clip) async {
    try {
      final path = await ref.read(wavExportServiceProvider).saveWavClip(clip);
      if (path != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saved WAV to $path')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Save failed: $e')),
        );
      }
    }
  }
}
