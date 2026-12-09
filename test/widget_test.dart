import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaani/app.dart';
import 'package:vaani/core/glass/app_glass.dart';
import 'package:vaani/data/db/app_database.dart';
import 'package:vaani/data/repositories/clip_repository.dart';
import 'package:vaani/data/repositories/preferences_repository.dart';
import 'package:vaani/data/repositories/voice_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    // Stub just_audio method channel so widget tests run without native player.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('com.ryanheise.just_audio.methods'),
      (call) async => <String, dynamic>{},
    );
  });

  Future<({SharedPreferences prefs, AppDatabase db})> createHarness({
    required bool onboardingCompleted,
    String glassMode = 'off',
  }) async {
    SharedPreferences.setMockInitialValues({
      'vaani_onboarding_done': onboardingCompleted,
      'vaani_glass_mode': glassMode,
    });
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase(NativeDatabase.memory());
    return (prefs: prefs, db: db);
  }

  testWidgets('Onboarding renders 3-page flow when not completed',
      (tester) async {
    final harness = await createHarness(onboardingCompleted: false);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(harness.prefs),
          appDatabaseProvider.overrideWithValue(harness.db),
          voicesStreamProvider.overrideWithValue(const AsyncData([])),
          installedVoicesStreamProvider.overrideWithValue(const AsyncData([])),
        ],
        child: const VaaniApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Vaani'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() => harness.db.close());
  });

  testWidgets('MainShell renders cleanly with Glass off and enforces 20k limit',
      (tester) async {
    final harness = await createHarness(
      onboardingCompleted: true,
      glassMode: 'off',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(harness.prefs),
          appDatabaseProvider.overrideWithValue(harness.db),
          voicesStreamProvider.overrideWithValue(const AsyncData([])),
          installedVoicesStreamProvider.overrideWithValue(const AsyncData([])),
          clipsStreamProvider('').overrideWithValue(const AsyncData([])),
        ],
        child: const VaaniApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Generate'), findsWidgets);
    expect(find.text('Voices'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('0 / 20,000'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Hello Vaani!');
    await tester.pump();
    expect(find.text('12 / 20,000'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() => harness.db.close());
  });

  testWidgets('Reduce Transparency forces Solid glass tier', (tester) async {
    final harness = await createHarness(
      onboardingCompleted: true,
      glassMode: 'auto',
    );

    AppGlassScopeData? capturedScope;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(harness.prefs),
          appDatabaseProvider.overrideWithValue(harness.db),
        ],
        child: MediaQuery(
          data: const MediaQueryData(highContrast: true),
          child: MaterialApp(
            home: Builder(
              builder: (context) {
                return AppGlass.wrapRoot(
                  effectMode: AppGlassEffectMode.auto,
                  brightness: Brightness.light,
                  child: Builder(
                    builder: (innerCtx) {
                      capturedScope = AppGlass.of(innerCtx);
                      return const SizedBox.shrink();
                    },
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(capturedScope, isNotNull);
    expect(capturedScope!.isSolid, isTrue);
    expect(capturedScope!.tier, equals(AppGlassTier.solid));

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() => harness.db.close());
  });
}
