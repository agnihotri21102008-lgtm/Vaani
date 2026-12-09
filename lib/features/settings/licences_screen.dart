import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/glass/app_glass.dart';
import '../../core/theme/vaani_tokens.dart';
import '../../data/catalog/voice_catalog.dart';

/// Displays GPL-3.0-or-later compliance, core open-source dependencies,
/// and per-voice Piper model cards & licences (PRD §6 & F-09).
class LicencesScreen extends StatelessWidget {
  const LicencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final primary = VaaniColors.primaryText(brightness);
    final secondary = VaaniColors.secondaryText(brightness);
    final accent = VaaniColors.accent(brightness);

    return AppGlass.scaffold(
      context: context,
      appBar: AppGlass.appBar(
        context: context,
        title: Text(
          'Licences & Voice Credits',
          style: VaaniTypography.headline(primary),
        ),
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
            AppGlass.groupedSection(
              context: context,
              header: Text(
                'APPLICATION LICENCE',
                style: VaaniTypography.captionMedium(secondary),
              ),
              children: [
                AppGlass.listTile(
                  context: context,
                  title: Text(
                    'Vaani — GNU GPL v3.0 or later',
                    style: VaaniTypography.headline(primary),
                  ),
                  subtitle: Text(
                    'Includes espeak-ng / piper-phonemize (GPL-3.0). Source code is publicly available under GPL-3.0-or-later.',
                    style: VaaniTypography.caption(secondary),
                  ),
                ),
                AppGlass.listTile(
                  context: context,
                  title: Text(
                    'View Flutter Package Licences',
                    style: VaaniTypography.calloutMedium(accent),
                  ),
                  trailing: Icon(
                    LucideIcons.chevronRight,
                    size: 18,
                    color: secondary,
                  ),
                  onTap: () {
                    showLicensePage(
                      context: context,
                      applicationName: 'Vaani',
                      applicationVersion: '1.0.0',
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: VaaniSpacing.lg),
            AppGlass.groupedSection(
              context: context,
              header: Text(
                'CORE RUNTIME & DESIGN',
                style: VaaniTypography.captionMedium(secondary),
              ),
              children: [
                _creditTile(
                  context,
                  'sherpa-onnx',
                  'Apache-2.0 · On-device ONNX inference runtime',
                  primary,
                  secondary,
                ),
                _creditTile(
                  context,
                  'piper-phonemize & espeak-ng',
                  'MIT / GPL-3.0 · Phoneme conversion',
                  primary,
                  secondary,
                ),
                _creditTile(
                  context,
                  'liquid_glass_widgets',
                  'MIT · Shader-based Liquid Glass UI components',
                  primary,
                  secondary,
                ),
                _creditTile(
                  context,
                  'Inter Typeface & Lucide Icons',
                  'SIL OFL 1.1 / ISC · Open typography and iconography',
                  primary,
                  secondary,
                ),
              ],
            ),
            const SizedBox(height: VaaniSpacing.lg),
            AppGlass.groupedSection(
              context: context,
              header: Text(
                'PIPER VOICE MODEL CARDS',
                style: VaaniTypography.captionMedium(secondary),
              ),
              children: [
                for (final v in VoiceCatalog.entries)
                  AppGlass.listTile(
                    context: context,
                    title: Text(
                      '${v.name} (${v.languageLabel})',
                      style: VaaniTypography.calloutMedium(primary),
                    ),
                    subtitle: Text(
                      'Licence: ${v.license} · ${v.qualityTier}',
                      style: VaaniTypography.caption(secondary),
                    ),
                    trailing: Icon(
                      LucideIcons.externalLink,
                      size: 16,
                      color: secondary,
                    ),
                    onTap: () async {
                      final uri = Uri.tryParse(v.modelCardUrl);
                      if (uri != null) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _creditTile(
    BuildContext context,
    String title,
    String subtitle,
    Color primary,
    Color secondary,
  ) {
    return AppGlass.listTile(
      context: context,
      title: Text(title, style: VaaniTypography.calloutMedium(primary)),
      subtitle: Text(subtitle, style: VaaniTypography.caption(secondary)),
    );
  }
}
