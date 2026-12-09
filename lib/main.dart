import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/glass/app_glass.dart';
import 'data/db/app_database.dart';
import 'data/repositories/preferences_repository.dart';
import 'data/repositories/voice_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Enable edge-to-edge chrome on Android & iOS.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  // Pre-warm Liquid Glass shaders before first frame.
  await AppGlass.initialize();

  // Initialize local preferences & SQLite voice catalog / download recovery.
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase();
  final voiceRepo = VoiceRepository(db);
  await voiceRepo.syncCatalogAndRecoverDownloads();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        appDatabaseProvider.overrideWithValue(db),
      ],
      child: const VaaniApp(),
    ),
  );
}
