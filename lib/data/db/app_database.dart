import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

/// Persisted voice catalog & download/installation state (PRD F-02, F-03).
class VoicesTable extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get languageCode => text()();
  TextColumn get languageLabel => text()();
  TextColumn get espeakVoice => text()();
  TextColumn get qualityTier => text()();
  TextColumn get archiveUrl => text()();
  IntColumn get archiveSizeBytes => integer()();
  TextColumn get sha256 => text()();
  TextColumn get license => text()();
  TextColumn get modelCardUrl => text()();
  IntColumn get numSpeakers => integer().withDefault(const Constant(1))();
  TextColumn get speakerNamesJson => text().withDefault(const Constant('[]'))();
  IntColumn get accentColorHex => integer()();
  TextColumn get samplePhrase => text()();
  TextColumn get downloadState =>
      text().withDefault(const Constant('notDownloaded'))();
  IntColumn get downloadedBytes => integer().withDefault(const Constant(0))();
  IntColumn get diskUsageBytes => integer().withDefault(const Constant(0))();
  TextColumn get installDir => text().nullable()();
  TextColumn get modelPath => text().nullable()();
  TextColumn get tokensPath => text().nullable()();
  TextColumn get espeakDataPath => text().nullable()();
  TextColumn get errorMessage => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Generated speech clips library persisted across restarts (PRD F-08).
class ClipsTable extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get textContent => text()();
  TextColumn get voiceId => text()();
  TextColumn get voiceName => text()();
  TextColumn get languageLabel => text()();
  IntColumn get speakerId => integer().withDefault(const Constant(0))();
  RealColumn get speed => real().withDefault(const Constant(1.0))();
  IntColumn get durationMs => integer()();
  TextColumn get filePath => text()();
  IntColumn get fileSizeBytes => integer()();
  TextColumn get waveformJson => text().withDefault(const Constant('[]'))();
  IntColumn get accentColorHex => integer()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Key-value app settings persisted in SQLite.
class PreferencesTable extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

@DriftDatabase(tables: [VoicesTable, ClipsTable, PreferencesTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'vaani_db',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }
}
