import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/glass/app_glass.dart';
import '../../core/theme/vaani_tokens.dart';
import '../../core/utils/formatters.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/clip_repository.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../data/repositories/voice_repository.dart';
import '../../services/download/voice_download_service.dart';
import 'licences_screen.dart';

/// Inset-grouped opaque Settings screen (PRD F-09 & §4.3 Settings).
/// Glass is used only on the top app bar.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  String _version = '1.0.0';
  int _clipsDiskBytes = 0;

  @override
  void initState() {
    super.initState();
    _loadMeta();
  }

  Future<void> _loadMeta() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final clipsBytes =
          await ref.read(clipRepositoryProvider).totalClipsDiskBytes();
      if (mounted) {
        setState(() {
          _version = '${info.version} (${info.buildNumber})';
          _clipsDiskBytes = clipsBytes;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);
    final accent = VaaniColors.accent(brightness);
    final prefs = ref.watch(preferencesProvider);
    final glassScope = AppGlass.of(context);
    final voices = ref.watch(voicesStreamProvider).value ?? const <VoicesTableData>[];

    final installedVoices = voices
        .where((v) => v.downloadState == VoiceDownloadStatus.installed.name)
        .toList();
    final voicesBytes =
        voices.fold<int>(0, (sum, v) => sum + v.diskUsageBytes);

    VoicesTableData? currentDefault;
    for (final v in installedVoices) {
      if (v.id == prefs.defaultVoiceId) {
        currentDefault = v;
        break;
      }
    }
    currentDefault ??= installedVoices.isNotEmpty ? installedVoices.first : null;

    return AppGlass.scaffold(
      context: context,
      appBar: AppGlass.appBar(
        context: context,
        title: Text('Settings', style: VaaniTypography.headline(primary)),
        leading: AppGlass.iconButton(
          context: context,
          icon: LucideIcons.chevronLeft,
          semanticLabel: 'Back',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            VaaniSpacing.pageMargin,
            76,
            VaaniSpacing.pageMargin,
            VaaniSpacing.xl,
          ),
          children: [
            // Appearance
            AppGlass.groupedSection(
              context: context,
              header: Text(
                'APPEARANCE',
                style: VaaniTypography.captionMedium(secondary),
              ),
              footer: glassScope.reduceTransparency
                  ? Text(
                      'OS Reduce Transparency / High Contrast is active, forcing Solid surfaces.',
                      style: VaaniTypography.caption(secondary),
                    )
                  : null,
              children: [
                AppGlass.listTile(
                  context: context,
                  leading: Icon(LucideIcons.sunMoon, color: accent, size: 20),
                  title: Text('Theme', style: VaaniTypography.calloutMedium(primary)),
                  trailing: Text(
                    _themeLabel(prefs.themeMode),
                    style: VaaniTypography.callout(secondary),
                  ),
                  onTap: () => _pickTheme(context, prefs.themeMode),
                ),
                AppGlass.listTile(
                  context: context,
                  leading: Icon(LucideIcons.sparkles, color: accent, size: 20),
                  title: Text(
                    'Glass effects',
                    style: VaaniTypography.calloutMedium(primary),
                  ),
                  subtitle: Text(
                    'Active tier: ${glassScope.tier.name.toUpperCase()}',
                    style: VaaniTypography.caption(secondary),
                  ),
                  trailing: Text(
                    _glassLabel(prefs.glassEffectMode),
                    style: VaaniTypography.callout(secondary),
                  ),
                  onTap: () => _pickGlassMode(context, prefs.glassEffectMode),
                ),
              ],
            ),

            const SizedBox(height: VaaniSpacing.lg),

            // Voices and Storage
            AppGlass.groupedSection(
              context: context,
              header: Text(
                'VOICES AND STORAGE',
                style: VaaniTypography.captionMedium(secondary),
              ),
              children: [
                AppGlass.listTile(
                  context: context,
                  leading: Icon(LucideIcons.audioLines, color: accent, size: 20),
                  title: Text(
                    'Default voice',
                    style: VaaniTypography.calloutMedium(primary),
                  ),
                  trailing: Text(
                    currentDefault?.name ?? 'None installed',
                    style: VaaniTypography.callout(secondary),
                  ),
                  onTap: installedVoices.isEmpty
                      ? null
                      : () => _pickDefaultVoice(context, installedVoices, prefs.defaultVoiceId),
                ),
                AppGlass.listTile(
                  context: context,
                  leading: Icon(LucideIcons.hardDrive, color: accent, size: 20),
                  title: Text(
                    'Storage manager',
                    style: VaaniTypography.calloutMedium(primary),
                  ),
                  subtitle: Text(
                    'Voices ${VaaniFormatters.bytes(voicesBytes)} · Clips ${VaaniFormatters.bytes(_clipsDiskBytes)}',
                    style: VaaniTypography.caption(secondary),
                  ),
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: secondary,
                  ),
                  onTap: () => _openStorageManager(context, voices),
                ),
              ],
            ),

            const SizedBox(height: VaaniSpacing.lg),

            // Downloads
            AppGlass.groupedSection(
              context: context,
              header: Text(
                'DOWNLOADS',
                style: VaaniTypography.captionMedium(secondary),
              ),
              children: [
                AppGlass.listTile(
                  context: context,
                  leading: Icon(LucideIcons.wifi, color: accent, size: 20),
                  title: Text(
                    'Wi-Fi only downloads',
                    style: VaaniTypography.calloutMedium(primary),
                  ),
                  subtitle: Text(
                    'Prevent downloading voice models over cellular data',
                    style: VaaniTypography.caption(secondary),
                  ),
                  trailing: AppGlass.toggleSwitch(
                    context: context,
                    value: prefs.wifiOnlyDownloads,
                    semanticLabel: 'Wi-Fi only downloads',
                    onChanged: (v) {
                      ref
                          .read(preferencesProvider.notifier)
                          .setWifiOnlyDownloads(v);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: VaaniSpacing.lg),

            // About and Licences
            AppGlass.groupedSection(
              context: context,
              header: Text(
                'ABOUT AND LICENCES',
                style: VaaniTypography.captionMedium(secondary),
              ),
              children: [
                AppGlass.listTile(
                  context: context,
                  leading: Icon(LucideIcons.info, color: accent, size: 20),
                  title: Text('Vaani', style: VaaniTypography.calloutMedium(primary)),
                  subtitle: Text(
                    'Offline voice generator · v$_version',
                    style: VaaniTypography.caption(secondary),
                  ),
                ),
                AppGlass.listTile(
                  context: context,
                  leading: Icon(LucideIcons.fileText, color: accent, size: 20),
                  title: Text(
                    'Licences & voice credits',
                    style: VaaniTypography.calloutMedium(primary),
                  ),
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: secondary,
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const LicencesScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _themeLabel(ThemeMode mode) => switch (mode) {
        ThemeMode.system => 'System',
        ThemeMode.light => 'Light',
        ThemeMode.dark => 'Dark',
      };

  String _glassLabel(AppGlassEffectMode mode) => switch (mode) {
        AppGlassEffectMode.auto => 'Auto',
        AppGlassEffectMode.reduced => 'Reduced',
        AppGlassEffectMode.off => 'Off',
      };

  Future<void> _pickTheme(BuildContext context, ThemeMode current) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: VaaniColors.card(Theme.of(context).brightness),
      shape: VaaniRadii.continuousSheetShape(),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final mode in ThemeMode.values)
              ListTile(
                title: Text(_themeLabel(mode)),
                trailing: mode == current ? const Icon(LucideIcons.check) : null,
                onTap: () {
                  VaaniHaptics.light();
                  ref.read(preferencesProvider.notifier).setThemeMode(mode);
                  Navigator.of(ctx).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickGlassMode(
    BuildContext context,
    AppGlassEffectMode current,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: VaaniColors.card(Theme.of(context).brightness),
      shape: VaaniRadii.continuousSheetShape(),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final mode in AppGlassEffectMode.values)
              ListTile(
                title: Text(_glassLabel(mode)),
                subtitle: Text(
                  switch (mode) {
                    AppGlassEffectMode.auto =>
                      'Full shader refraction with automatic frame-rate fallback',
                    AppGlassEffectMode.reduced =>
                      'Lightweight shader for lower GPU load',
                    AppGlassEffectMode.off =>
                      'Opaque solid surfaces with zero glass rendering',
                  },
                ),
                trailing: mode == current ? const Icon(LucideIcons.check) : null,
                onTap: () {
                  VaaniHaptics.light();
                  ref
                      .read(preferencesProvider.notifier)
                      .setGlassEffectMode(mode);
                  Navigator.of(ctx).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDefaultVoice(
    BuildContext context,
    List<VoicesTableData> installed,
    String currentId,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: VaaniColors.card(Theme.of(context).brightness),
      shape: VaaniRadii.continuousSheetShape(),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final v in installed)
              ListTile(
                title: Text('${v.name} (${v.languageLabel})'),
                trailing:
                    v.id == currentId ? const Icon(LucideIcons.check) : null,
                onTap: () {
                  VaaniHaptics.light();
                  ref
                      .read(preferencesProvider.notifier)
                      .setDefaultVoiceId(v.id);
                  Navigator.of(ctx).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openStorageManager(
    BuildContext context,
    List<VoicesTableData> voices,
  ) async {
    final storedVoices = voices
        .where((v) => v.diskUsageBytes > 0 || v.downloadedBytes > 0)
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: VaaniColors.card(Theme.of(context).brightness),
      shape: VaaniRadii.continuousSheetShape(),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(VaaniSpacing.pageMargin),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Storage Manager',
                style: VaaniTypography.title(
                  VaaniColors.primaryText(Theme.of(ctx).brightness),
                ),
              ),
              const SizedBox(height: VaaniSpacing.sm),
              if (storedVoices.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Text('No voice models stored on disk.'),
                )
              else
                for (final v in storedVoices)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${v.name} (${v.languageLabel})'),
                    subtitle: Text(
                      VaaniFormatters.bytes(
                        v.diskUsageBytes > 0
                            ? v.diskUsageBytes
                            : v.downloadedBytes,
                      ),
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        LucideIcons.trash2,
                        color: VaaniColors.error(Theme.of(ctx).brightness),
                      ),
                      onPressed: () async {
                        await ref
                            .read(voiceDownloadServiceProvider)
                            .delete(v.id);
                        if (ctx.mounted) Navigator.of(ctx).pop();
                      },
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
