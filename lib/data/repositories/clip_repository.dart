import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/app_database.dart';
import 'voice_repository.dart';

class ClipRepository {
  ClipRepository(this._db);

  final AppDatabase _db;

  Stream<List<ClipsTableData>> watchClips({String query = ''}) {
    final q = query.trim().toLowerCase();
    final select = _db.select(_db.clipsTable)
      ..orderBy([
        (t) => OrderingTerm(
              expression: t.createdAt,
              mode: OrderingMode.desc,
            ),
      ]);
    return select.watch().map((rows) {
      if (q.isEmpty) return rows;
      return rows
          .where((c) =>
              c.title.toLowerCase().contains(q) ||
              c.textContent.toLowerCase().contains(q) ||
              c.voiceName.toLowerCase().contains(q))
          .toList(growable: false);
    });
  }

  Future<void> insertClip(ClipsTableCompanion clip) async {
    await _db.into(_db.clipsTable).insert(clip);
  }

  Future<void> renameClip(String id, String newTitle) async {
    final trimmed = newTitle.trim();
    if (trimmed.isEmpty) return;
    await (_db.update(_db.clipsTable)..where((t) => t.id.equals(id))).write(
      ClipsTableCompanion(title: Value(trimmed)),
    );
  }

  Future<void> deleteClip(String id) async {
    final clip = await (_db.select(_db.clipsTable)
          ..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (clip != null) {
      final file = File(clip.filePath);
      if (await file.exists()) {
        await file.delete();
      }
      await (_db.delete(_db.clipsTable)..where((t) => t.id.equals(id))).go();
    }
  }

  Future<int> totalClipsDiskBytes() async {
    final rows = await _db.select(_db.clipsTable).get();
    var sum = 0;
    for (final r in rows) {
      sum += r.fileSizeBytes;
    }
    return sum;
  }
}

final clipRepositoryProvider = Provider<ClipRepository>((ref) {
  return ClipRepository(ref.watch(appDatabaseProvider));
});

final clipsStreamProvider =
    StreamProvider.family<List<ClipsTableData>, String>((ref, query) {
  return ref.watch(clipRepositoryProvider).watchClips(query: query);
});
