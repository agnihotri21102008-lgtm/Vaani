import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../catalog/voice_catalog.dart';
import '../db/app_database.dart';

enum VoiceDownloadStatus {
  notDownloaded,
  downloading,
  paused,
  extracting,
  installed,
  error;

  static VoiceDownloadStatus parse(String raw) {
    return VoiceDownloadStatus.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => VoiceDownloadStatus.notDownloaded,
    );
  }
}

class VoiceRepository {
  VoiceRepository(this._db);

  final AppDatabase _db;

  /// Populates or refreshes the voice catalog in SQLite and recovers any
  /// interrupted downloads (marking active `downloading` rows from a killed
  /// session as `paused` with their preserved `.part` byte count on disk).
  Future<void> syncCatalogAndRecoverDownloads() async {
    final supportDir = await getApplicationSupportDirectory();
    final downloadsDir = Directory('${supportDir.path}/voice_downloads');

    await _db.transaction(() async {
      // Remove legacy -fp16 catalog rows (broken tensor(float16) ONNX cast).
      final allExisting = await _db.select(_db.voicesTable).get();
      final validIds = VoiceCatalog.entries.map((e) => e.id).toSet();
      for (final old in allExisting) {
        if (!validIds.contains(old.id)) {
          if (old.installDir != null) {
            final d = Directory(old.installDir!);
            if (await d.exists()) {
              await d.delete(recursive: true);
            }
          }
          final oldPart = File('${downloadsDir.path}/${old.id}.tar.bz2.part');
          if (await oldPart.exists()) {
            await oldPart.delete();
          }
          await (_db.delete(_db.voicesTable)..where((t) => t.id.equals(old.id)))
              .go();
        }
      }

      for (final entry in VoiceCatalog.entries) {
        final existing = await (_db.select(_db.voicesTable)
              ..where((t) => t.id.equals(entry.id)))
            .getSingleOrNull();

        if (existing == null) {
          await _db.into(_db.voicesTable).insert(
                VoicesTableCompanion.insert(
                  id: entry.id,
                  name: entry.name,
                  languageCode: entry.languageCode,
                  languageLabel: entry.languageLabel,
                  espeakVoice: entry.espeakVoice,
                  qualityTier: entry.qualityTier,
                  archiveUrl: entry.archiveUrl,
                  archiveSizeBytes: entry.archiveSizeBytes,
                  sha256: entry.sha256,
                  license: entry.license,
                  modelCardUrl: entry.modelCardUrl,
                  numSpeakers: Value(entry.numSpeakers),
                  accentColorHex: entry.accentColorHex,
                  samplePhrase: entry.samplePhrase,
                ),
              );
        } else {
          var nextState = existing.downloadState;
          var nextBytes = existing.downloadedBytes;

          // Recover mid-download kills cleanly so the user can resume without
          // re-downloading completed bytes (Acceptance Criterion #5).
          if (nextState == VoiceDownloadStatus.downloading.name ||
              nextState == VoiceDownloadStatus.extracting.name) {
            final partFile = File('${downloadsDir.path}/${entry.id}.tar.bz2.part');
            if (await partFile.exists()) {
              nextBytes = await partFile.length();
              nextState = VoiceDownloadStatus.paused.name;
            } else {
              nextBytes = 0;
              nextState = VoiceDownloadStatus.notDownloaded.name;
            }
          }

          // Verify installed files still exist on disk.
          if (nextState == VoiceDownloadStatus.installed.name) {
            final modelExists = existing.modelPath != null &&
                await File(existing.modelPath!).exists();
            final tokensExists = existing.tokensPath != null &&
                await File(existing.tokensPath!).exists();
            if (!modelExists || !tokensExists) {
              nextState = VoiceDownloadStatus.notDownloaded.name;
              nextBytes = 0;
            }
          }

          await (_db.update(_db.voicesTable)
                ..where((t) => t.id.equals(entry.id)))
              .write(
            VoicesTableCompanion(
              name: Value(entry.name),
              languageCode: Value(entry.languageCode),
              languageLabel: Value(entry.languageLabel),
              espeakVoice: Value(entry.espeakVoice),
              qualityTier: Value(entry.qualityTier),
              archiveUrl: Value(entry.archiveUrl),
              archiveSizeBytes: Value(entry.archiveSizeBytes),
              sha256: Value(entry.sha256),
              license: Value(entry.license),
              modelCardUrl: Value(entry.modelCardUrl),
              numSpeakers: Value(entry.numSpeakers),
              accentColorHex: Value(entry.accentColorHex),
              samplePhrase: Value(entry.samplePhrase),
              downloadState: Value(nextState),
              downloadedBytes: Value(nextBytes),
              updatedAt: Value(DateTime.now()),
            ),
          );
        }
      }
    });
  }

  Stream<List<VoicesTableData>> watchAllVoices() {
    return (_db.select(_db.voicesTable)
          ..orderBy([
            (t) => OrderingTerm(expression: t.languageCode),
            (t) => OrderingTerm(expression: t.name),
          ]))
        .watch();
  }

  Stream<List<VoicesTableData>> watchInstalledVoices() {
    return (_db.select(_db.voicesTable)
          ..where(
              (t) => t.downloadState.equals(VoiceDownloadStatus.installed.name))
          ..orderBy([(t) => OrderingTerm(expression: t.name)]))
        .watch();
  }

  Future<VoicesTableData?> getVoice(String id) {
    return (_db.select(_db.voicesTable)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<void> updateDownloadProgress({
    required String voiceId,
    required VoiceDownloadStatus status,
    required int downloadedBytes,
    String? errorMessage,
  }) async {
    await (_db.update(_db.voicesTable)..where((t) => t.id.equals(voiceId)))
        .write(
      VoicesTableCompanion(
        downloadState: Value(status.name),
        downloadedBytes: Value(downloadedBytes),
        errorMessage: Value(errorMessage),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> markInstalled({
    required String voiceId,
    required String installDir,
    required String modelPath,
    required String tokensPath,
    required String? espeakDataPath,
    required int diskUsageBytes,
  }) async {
    await (_db.update(_db.voicesTable)..where((t) => t.id.equals(voiceId)))
        .write(
      VoicesTableCompanion(
        downloadState: Value(VoiceDownloadStatus.installed.name),
        downloadedBytes: Value(diskUsageBytes),
        diskUsageBytes: Value(diskUsageBytes),
        installDir: Value(installDir),
        modelPath: Value(modelPath),
        tokensPath: Value(tokensPath),
        espeakDataPath: Value(espeakDataPath),
        errorMessage: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<void> deleteVoiceFiles(String voiceId) async {
    final voice = await getVoice(voiceId);
    if (voice == null) return;

    if (voice.installDir != null) {
      final dir = Directory(voice.installDir!);
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    }

    final supportDir = await getApplicationSupportDirectory();
    final partFile =
        File('${supportDir.path}/voice_downloads/$voiceId.tar.bz2.part');
    if (await partFile.exists()) {
      await partFile.delete();
    }

    await (_db.update(_db.voicesTable)..where((t) => t.id.equals(voiceId)))
        .write(
      VoicesTableCompanion(
        downloadState: Value(VoiceDownloadStatus.notDownloaded.name),
        downloadedBytes: const Value(0),
        diskUsageBytes: const Value(0),
        installDir: const Value(null),
        modelPath: const Value(null),
        tokensPath: const Value(null),
        espeakDataPath: const Value(null),
        errorMessage: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }
}

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final voiceRepositoryProvider = Provider<VoiceRepository>((ref) {
  return VoiceRepository(ref.watch(appDatabaseProvider));
});

final voicesStreamProvider = StreamProvider<List<VoicesTableData>>((ref) {
  return ref.watch(voiceRepositoryProvider).watchAllVoices();
});

final installedVoicesStreamProvider =
    StreamProvider<List<VoicesTableData>>((ref) {
  return ref.watch(voiceRepositoryProvider).watchInstalledVoices();
});
