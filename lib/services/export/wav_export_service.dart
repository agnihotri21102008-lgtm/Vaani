import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/db/app_database.dart';

/// Handles exporting canonical 16-bit PCM WAV clips via OS Share Sheet or
/// saving directly to device Downloads / SAF (PRD F-06 & Acceptance Criterion #4).
class WavExportService {
  static const MethodChannel _channel = MethodChannel('com.vaani.app/export');

  Future<void> shareClip(ClipsTableData clip) async {
    final file = File(clip.filePath);
    if (!await file.exists()) {
      throw StateError('Audio file not found on disk.');
    }
    final safeName = _sanitizeFileName(clip.title);
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            clip.filePath,
            mimeType: 'audio/wav',
            name: '$safeName.wav',
          ),
        ],
        subject: clip.title,
      ),
    );
  }

  /// Saves [clip] as a `.wav` file to `Downloads/Vaani/` on Android (MediaStore)
  /// or via the system Save File dialog on desktop/iOS. Returns the saved path
  /// or `null` if cancelled by the user.
  Future<String?> saveWavClip(ClipsTableData clip) async {
    final file = File(clip.filePath);
    if (!await file.exists()) {
      throw StateError('Audio file not found on disk.');
    }

    final fileName = '${_sanitizeFileName(clip.title)}.wav';

    if (Platform.isAndroid) {
      final savedPath = await _channel.invokeMethod<String>(
        'saveWavToDownloads',
        <String, dynamic>{
          'sourcePath': clip.filePath,
          'fileName': fileName,
        },
      );
      return savedPath;
    }

    final saveLoc = await getSaveLocation(
      suggestedName: fileName,
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'WAV Audio',
          extensions: ['wav'],
          mimeTypes: ['audio/wav'],
        ),
      ],
    );
    if (saveLoc == null) return null;

    final bytes = await file.readAsBytes();
    final xFile = XFile.fromData(
      bytes,
      mimeType: 'audio/wav',
      name: fileName,
    );
    await xFile.saveTo(saveLoc.path);
    return saveLoc.path;
  }

  static String _sanitizeFileName(String raw) {
    final cleaned = raw
        .trim()
        .replaceAll(RegExp(r'[^\w\s-]+'), '')
        .replaceAll(RegExp(r'\s+'), '_');
    if (cleaned.isEmpty) return 'vaani_clip';
    return cleaned.length > 48 ? cleaned.substring(0, 48) : cleaned;
  }
}

final wavExportServiceProvider = Provider<WavExportService>((ref) {
  return WavExportService();
});
