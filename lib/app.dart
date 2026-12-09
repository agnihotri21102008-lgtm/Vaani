import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/glass/app_glass.dart';
import 'core/theme/vaani_tokens.dart';
import 'data/repositories/preferences_repository.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/shell/main_shell.dart';

class VaaniApp extends ConsumerWidget {
  const VaaniApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider);
    final platformBrightness = MediaQuery.platformBrightnessOf(context);
    final effectiveBrightness = switch (prefs.themeMode) {
      ThemeMode.light => Brightness.light,
      ThemeMode.dark => Brightness.dark,
      ThemeMode.system => platformBrightness,
    };

    return MaterialApp(
      title: 'Vaani',
      debugShowCheckedModeBanner: false,
      themeMode: prefs.themeMode,
      theme: buildVaaniMaterialTheme(Brightness.light),
      darkTheme: buildVaaniMaterialTheme(Brightness.dark),
      builder: (context, child) {
        return AppGlass.wrapRoot(
          effectMode: prefs.glassEffectMode,
          brightness: effectiveBrightness,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: prefs.onboardingCompleted
          ? const MainShell()
          : const OnboardingScreen(),
    );
  }
}
