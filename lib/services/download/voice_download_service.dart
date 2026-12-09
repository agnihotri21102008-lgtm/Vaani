import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../data/db/app_database.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../data/repositories/voice_repository.dart';

class VoiceDownloadService {
  VoiceDownloadService(this._ref, this._repo)
      : _dio = Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(minutes: 10),
            followRedirects: true,
            maxRedirects: 5,
          ),
        );

  final Ref _ref;
  final VoiceRepository _repo;
  final Dio _dio;
  final Map<String, CancelToken> _activeTokens = {};
  final Set<String> _pausedIds = {};

  bool isDownloading(String voiceId) => _activeTokens.containsKey(voiceId);

  /// Starts or resumes downloading [voiceId] from its persisted `.part` file.
  Future<void> startOrResume(String voiceId) async {
    if (_activeTokens.containsKey(voiceId)) return;

    final voice = await _repo.getVoice(voiceId);
    if (voice == null) return;
    if (voice.downloadState == VoiceDownloadStatus.installed.name) return;

    // Enforce Wi-Fi-only preference when enabled (PRD F-03 & F-09).
    final prefs = _ref.read(preferencesProvider);
    if (prefs.wifiOnlyDownloads) {
      try {
        final results = await Connectivity().checkConnectivity();
        final onUnmetered = results.contains(ConnectivityResult.wifi) ||
            results.contains(ConnectivityResult.ethernet);
        if (!onUnmetered) {
          await _repo.updateDownloadProgress(
            voiceId: voiceId,
            status: VoiceDownloadStatus.error,
            downloadedBytes: voice.downloadedBytes,
            errorMessage:
                'Wi-Fi only downloads enabled. Connect to Wi-Fi or change this in Settings.',
          );
          return;
        }
      } catch (_) {
        // Proceed if connectivity plugin is unavailable (e.g. unit tests).
      }
    }

    final supportDir = await getApplicationSupportDirectory();
    final downloadsDir = Directory('${supportDir.path}/voice_downloads');
    await downloadsDir.create(recursive: true);
    final partFile = File('${downloadsDir.path}/$voiceId.tar.bz2.part');

    var existingBytes = 0;
    if (await partFile.exists()) {
      existingBytes = await partFile.length();
      if (existingBytes > voice.archiveSizeBytes) {
        await partFile.delete();
        existingBytes = 0;
      }
    }

    _pausedIds.remove(voiceId);
    final cancelToken = CancelToken();
    _activeTokens[voiceId] = cancelToken;

    await _repo.updateDownloadProgress(
      voiceId: voiceId,
      status: VoiceDownloadStatus.downloading,
      downloadedBytes: existingBytes,
    );

    try {
      // Download unless already completely downloaded and waiting for verify/extract.
      if (existingBytes < voice.archiveSizeBytes) {
        await _downloadRange(
          voice: voice,
          partFile: partFile,
          existingBytes: existingBytes,
          cancelToken: cancelToken,
        );
      }

      if (cancelToken.isCancelled) return;

      // Verify SHA-256 integrity before extracting (PRD F-03 & §5).
      await _repo.updateDownloadProgress(
        voiceId: voiceId,
        status: VoiceDownloadStatus.extracting,
        downloadedBytes: voice.archiveSizeBytes,
      );

      final actualHash = await _computeSha256(partFile.path);
      if (actualHash.toLowerCase() != voice.sha256.toLowerCase()) {
        if (await partFile.exists()) {
          await partFile.delete();
        }
        await _repo.updateDownloadProgress(
          voiceId: voiceId,
          status: VoiceDownloadStatus.error,
          downloadedBytes: 0,
          errorMessage:
              'Checksum verification failed for ${voice.name}. Please retry the download.',
        );
        return;
      }

      // Extract .tar.bz2 archive in a background isolate to keep UI at 60/120 fps.
      final voicesRoot = Directory('${supportDir.path}/voices/$voiceId');
      if (await voicesRoot.exists()) {
        await voicesRoot.delete(recursive: true);
      }
      await voicesRoot.create(recursive: true);

      final extracted = await Isolate.run(
        () => _extractTarBz2(partFile.path, voicesRoot.path),
      );

      // Remove archive after successful extraction.
      if (await partFile.exists()) {
        await partFile.delete();
      }

      if (extracted.modelPath == null || extracted.tokensPath == null) {
        if (await voicesRoot.exists()) {
          await voicesRoot.delete(recursive: true);
        }
        await _repo.updateDownloadProgress(
          voiceId: voiceId,
          status: VoiceDownloadStatus.error,
          downloadedBytes: 0,
          errorMessage:
              'Corrupt voice archive: missing model or tokens file.',
        );
        return;
      }

      await _repo.markInstalled(
        voiceId: voiceId,
        installDir: voicesRoot.path,
        modelPath: extracted.modelPath!,
        tokensPath: extracted.tokensPath!,
        espeakDataPath: extracted.espeakDataPath,
        diskUsageBytes: extracted.totalBytes,
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) {
        final bytes = await partFile.exists() ? await partFile.length() : 0;
        await _repo.updateDownloadProgress(
          voiceId: voiceId,
          status: _pausedIds.contains(voiceId)
              ? VoiceDownloadStatus.paused
              : VoiceDownloadStatus.notDownloaded,
          downloadedBytes: _pausedIds.contains(voiceId) ? bytes : 0,
        );
      } else {
        final bytes = await partFile.exists() ? await partFile.length() : 0;
        final status =
            bytes > 0 ? VoiceDownloadStatus.paused : VoiceDownloadStatus.error;
        await _repo.updateDownloadProgress(
          voiceId: voiceId,
          status: status,
          downloadedBytes: bytes,
          errorMessage: _friendlyDioError(e),
        );
      }
    } on FileSystemException catch (e) {
      final bytes = await partFile.exists() ? await partFile.length() : 0;
      await _repo.updateDownloadProgress(
        voiceId: voiceId,
        status: VoiceDownloadStatus.error,
        downloadedBytes: bytes,
        errorMessage: e.osError?.errorCode == 28
            ? 'Not enough storage space to install this voice.'
            : 'Storage error: ${e.message}',
      );
    } catch (e) {
      final bytes = await partFile.exists() ? await partFile.length() : 0;
      await _repo.updateDownloadProgress(
        voiceId: voiceId,
        status: VoiceDownloadStatus.error,
        downloadedBytes: bytes,
        errorMessage: 'Download interrupted: $e',
      );
    } finally {
      _activeTokens.remove(voiceId);
    }
  }

  Future<void> _downloadRange({
    required VoicesTableData voice,
    required File partFile,
    required int existingBytes,
    required CancelToken cancelToken,
    bool allowRetry416 = true,
  }) async {
    final headers = <String, dynamic>{};
    if (existingBytes > 0) {
      headers['Range'] = 'bytes=$existingBytes-';
    }

    final response = await _dio.get<ResponseBody>(
      voice.archiveUrl,
      options: Options(
        responseType: ResponseType.stream,
        headers: headers.isEmpty ? null : headers,
        validateStatus: (status) =>
            status != null && (status == 200 || status == 206 || status == 416),
      ),
      cancelToken: cancelToken,
    );

    if (response.statusCode == 416) {
      // Already downloaded completely or range past EOF; verify length.
      if (await partFile.exists() &&
          await partFile.length() == voice.archiveSizeBytes) {
        return;
      }
      if (!allowRetry416) {
        throw StateError('Server rejected byte-range download (HTTP 416).');
      }
      if (await partFile.exists()) {
        await partFile.delete();
      }
      return _downloadRange(
        voice: voice,
        partFile: partFile,
        existingBytes: 0,
        cancelToken: cancelToken,
        allowRetry416: false,
      );
    }

    final isResume = response.statusCode == 206 && existingBytes > 0;
    var downloaded = isResume ? existingBytes : 0;
    final raf = await partFile.open(
      mode: isResume ? FileMode.append : FileMode.write,
    );

    var lastReport = DateTime.now();
    try {
      final stream = response.data?.stream;
      if (stream == null) {
        throw DioException(
          requestOptions: response.requestOptions,
          message: 'Empty download stream',
        );
      }

      await for (final chunk in stream) {
        if (cancelToken.isCancelled) break;
        await raf.writeFrom(chunk);
        downloaded += chunk.length;

        final now = DateTime.now();
        if (now.difference(lastReport).inMilliseconds >= 220) {
          lastReport = now;
          await _repo.updateDownloadProgress(
            voiceId: voice.id,
            status: VoiceDownloadStatus.downloading,
            downloadedBytes: downloaded,
          );
        }
      }
      await raf.flush();
    } finally {
      await raf.close();
    }
  }

  /// Pauses an active download, keeping completed bytes in `.part` for resume.
  Future<void> pause(String voiceId) async {
    _pausedIds.add(voiceId);
    final token = _activeTokens[voiceId];
    if (token != null && !token.isCancelled) {
      token.cancel('Paused by user');
    } else {
      final voice = await _repo.getVoice(voiceId);
      if (voice != null) {
        await _repo.updateDownloadProgress(
          voiceId: voiceId,
          status: VoiceDownloadStatus.paused,
          downloadedBytes: voice.downloadedBytes,
        );
      }
    }
  }

  /// Deletes an installed voice or partial download and resets its state.
  Future<void> delete(String voiceId) async {
    _pausedIds.remove(voiceId);
    final token = _activeTokens[voiceId];
    if (token != null && !token.isCancelled) {
      token.cancel('Deleted by user');
    }
    await _repo.deleteVoiceFiles(voiceId);
  }

  static Future<String> _computeSha256(String filePath) async {
    return Isolate.run(() async {
      final digest = await sha256.bind(File(filePath).openRead()).first;
      return digest.toString();
    });
  }

  static ({
    String? modelPath,
    String? tokensPath,
    String? espeakDataPath,
    int totalBytes,
  }) _extractTarBz2(String archivePath, String targetDir) {
    final bz2Stream = InputFileStream(archivePath);
    try {
      final outStream = OutputMemoryStream();
      BZip2Decoder().decodeStream(bz2Stream, outStream);
      final archive = TarDecoder().decodeBytes(outStream.getBytes());

      String? modelPath;
      String? tokensPath;
      String? espeakDataPath;
      var totalBytes = 0;

      for (final file in archive) {
        if (!file.isFile) continue;
        // Strip leading top-level folder inside tar archive if present.
        final parts = p.split(file.name);
        final relativeParts = parts.length > 1 ? parts.sublist(1) : parts;
        final safeRel = p.joinAll(relativeParts);
        if (safeRel.isEmpty || safeRel.contains('..')) continue;

        final outPath = p.join(targetDir, safeRel);
        final outFile = File(outPath);
        outFile.parent.createSync(recursive: true);
        final content = file.content as List<int>;
        outFile.writeAsBytesSync(content);
        totalBytes += content.length;

        final base = p.basename(outPath);
        if (base.endsWith('.onnx') && !base.endsWith('.onnx.json')) {
          modelPath = outPath;
        } else if (base == 'tokens.txt') {
          tokensPath = outPath;
        } else if (espeakDataPath == null &&
            relativeParts.contains('espeak-ng-data')) {
          final idx = relativeParts.indexOf('espeak-ng-data');
          espeakDataPath =
              p.joinAll([targetDir, ...relativeParts.sublist(0, idx + 1)]);
        }
      }

      return (
        modelPath: modelPath,
        tokensPath: tokensPath,
        espeakDataPath: espeakDataPath,
        totalBytes: totalBytes,
      );
    } finally {
      bz2Stream.closeSync();
    }
  }

  static String _friendlyDioError(DioException e) {
    return switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout =>
        'Connection timed out. Tap to resume from where it stopped.',
      DioExceptionType.connectionError =>
        'No internet connection. Tap to resume when back online.',
      _ => 'Download failed (${e.response?.statusCode ?? 'network error'}). Tap to retry.',
    };
  }
}

final voiceDownloadServiceProvider = Provider<VoiceDownloadService>((ref) {
  return VoiceDownloadService(ref, ref.watch(voiceRepositoryProvider));
});
