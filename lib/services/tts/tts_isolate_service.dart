import 'dart:async';
import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:piper_phonemize/piper_phonemize.dart' as piper;
import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa_onnx;

import '../../core/utils/sentence_chunker.dart';
import '../../core/utils/wav_codec.dart';
import '../../data/db/app_database.dart';

/// Events emitted by the background TTS worker isolate during synthesis.
sealed class TtsEvent {
  const TtsEvent(this.requestId);
  final String requestId;
}

class TtsStarted extends TtsEvent {
  const TtsStarted(super.requestId, this.totalChunks);
  final int totalChunks;
}

class TtsChunkReady extends TtsEvent {
  const TtsChunkReady(
    super.requestId, {
    required this.chunkIndex,
    required this.totalChunks,
    required this.chunkFilePath,
    required this.durationMs,
  });

  final int chunkIndex;
  final int totalChunks;
  final String chunkFilePath;
  final int durationMs;
}

class TtsCompleted extends TtsEvent {
  const TtsCompleted(
    super.requestId, {
    required this.finalWavPath,
    required this.durationMs,
    required this.fileSizeBytes,
    required this.waveform,
  });

  final String finalWavPath;
  final int durationMs;
  final int fileSizeBytes;
  final List<double> waveform;
}

class TtsCancelled extends TtsEvent {
  const TtsCancelled(super.requestId);
}

class TtsFailed extends TtsEvent {
  const TtsFailed(super.requestId, this.message);
  final String message;
}

class _WorkerStartArgs {
  const _WorkerStartArgs(this.replyPort);
  final SendPort replyPort;
}

class _SynthesisRequest {
  const _SynthesisRequest({
    required this.requestId,
    required this.voiceId,
    required this.modelPath,
    required this.tokensPath,
    required this.espeakDataPath,
    required this.espeakVoice,
    required this.text,
    required this.speakerId,
    required this.speed,
    required this.workDir,
    required this.finalWavPath,
    required this.cancelFlagAddress,
    required this.isPreview,
  });

  final String requestId;
  final String voiceId;
  final String modelPath;
  final String tokensPath;
  final String espeakDataPath;
  final String espeakVoice;
  final String text;
  final int speakerId;
  final double speed;
  final String workDir;
  final String finalWavPath;
  final int cancelFlagAddress;
  final bool isPreview;
}

class _DisposeModelCommand {
  const _DisposeModelCommand();
}

/// Persistent background Isolate wrapper around `sherpa_onnx` + `piper_phonemize`
/// (PRD F-04 & F-05). Keeps the UI thread completely free and supports instant
/// cancellation + native memory release.
class TtsIsolateService {
  Isolate? _isolate;
  SendPort? _workerPort;
  ReceivePort? _receivePort;
  Completer<void>? _spawnCompleter;
  String? _sharedEspeakPath;

  final Map<String, StreamController<TtsEvent>> _activeStreams = {};
  final Map<String, Pointer<Int32>> _cancelFlags = {};

  Future<void> _ensureWorker() async {
    if (_workerPort != null) return;
    if (_spawnCompleter != null) return _spawnCompleter!.future;

    _spawnCompleter = Completer<void>();
    final port = ReceivePort();
    _receivePort = port;

    final readyCompleter = Completer<SendPort>();
    port.listen((message) {
      if (message is SendPort) {
        if (!readyCompleter.isCompleted) readyCompleter.complete(message);
        return;
      }
      if (message is TtsEvent) {
        final ctrl = _activeStreams[message.requestId];
        if (ctrl != null && !ctrl.isClosed) {
          ctrl.add(message);
          if (message is TtsCompleted ||
              message is TtsCancelled ||
              message is TtsFailed) {
            ctrl.close();
            _activeStreams.remove(message.requestId);
            final flag = _cancelFlags.remove(message.requestId);
            if (flag != null) calloc.free(flag);
          }
        }
      }
    });

    try {
      _isolate = await Isolate.spawn(
        _workerEntryPoint,
        _WorkerStartArgs(port.sendPort),
        debugName: 'VaaniTtsWorker',
      );
      _workerPort = await readyCompleter.future;
      _spawnCompleter!.complete();
    } catch (e, st) {
      port.close();
      _receivePort = null;
      _workerPort = null;
      _isolate?.kill(priority: Isolate.immediate);
      _isolate = null;
      if (!(_spawnCompleter?.isCompleted ?? true)) {
        _spawnCompleter!.completeError(e, st);
      }
      _spawnCompleter = null;
      rethrow;
    }
  }

  /// Ensures shared `espeak-ng-data` is extracted if a voice archive didn't
  /// bundle its own directory.
  Future<String> _resolveEspeakDataDir(VoicesTableData voice) async {
    if (voice.espeakDataPath != null &&
        await Directory(voice.espeakDataPath!).exists()) {
      return voice.espeakDataPath!;
    }
    _sharedEspeakPath ??= await piper.extractEspeakNgData();
    return _sharedEspeakPath!;
  }

  /// Synthesizes [text] with [voice] in the background isolate, streaming chunk
  /// events as each sentence completes.
  Stream<TtsEvent> synthesize({
    required String requestId,
    required VoicesTableData voice,
    required String text,
    required int speakerId,
    required double speed,
  }) {
    final controller = StreamController<TtsEvent>();
    _activeStreams[requestId] = controller;

    final cancelPtr = calloc<Int32>()..value = 0;
    _cancelFlags[requestId] = cancelPtr;

    () async {
      try {
        if (voice.modelPath == null || voice.tokensPath == null) {
          throw StateError('Voice ${voice.name} is not installed on disk.');
        }

        await _ensureWorker();
        final espeakDir = await _resolveEspeakDataDir(voice);
        final supportDir = await getApplicationSupportDirectory();
        final clipsDir = Directory('${supportDir.path}/clips');
        final workDir = Directory('${supportDir.path}/tmp_synth/$requestId');
        await clipsDir.create(recursive: true);
        await workDir.create(recursive: true);

        final finalWavPath = '${clipsDir.path}/$requestId.wav';
        _workerPort!.send(
          _SynthesisRequest(
            requestId: requestId,
            voiceId: voice.id,
            modelPath: voice.modelPath!,
            tokensPath: voice.tokensPath!,
            espeakDataPath: espeakDir,
            espeakVoice: voice.espeakVoice,
            text: text,
            speakerId: speakerId,
            speed: speed,
            workDir: workDir.path,
            finalWavPath: finalWavPath,
            cancelFlagAddress: cancelPtr.address,
            isPreview: false,
          ),
        );
      } catch (e) {
        if (!controller.isClosed) {
          controller.add(TtsFailed(requestId, e.toString()));
          await controller.close();
        }
        _activeStreams.remove(requestId);
        final ptr = _cancelFlags.remove(requestId);
        if (ptr != null) calloc.free(ptr);
      }
    }();

    return controller.stream;
  }

  /// Generates (or returns cached) offline preview WAV for an installed voice.
  Future<String> synthesizeVoicePreview(VoicesTableData voice) async {
    final tempDir = await getTemporaryDirectory();
    final previewPath = '${tempDir.path}/preview_${voice.id}.wav';
    final previewFile = File(previewPath);
    if (await previewFile.exists() && await previewFile.length() > 44) {
      return previewPath;
    }

    if (voice.modelPath == null || voice.tokensPath == null) {
      throw StateError('Install ${voice.name} first to preview offline.');
    }

    final requestId = 'preview_${voice.id}_${DateTime.now().millisecondsSinceEpoch}';
    final completer = Completer<String>();
    final ctrl = StreamController<TtsEvent>();
    _activeStreams[requestId] = ctrl;
    final cancelPtr = calloc<Int32>()..value = 0;
    _cancelFlags[requestId] = cancelPtr;

    ctrl.stream.listen((event) {
      if (event is TtsCompleted && !completer.isCompleted) {
        completer.complete(event.finalWavPath);
      } else if (event is TtsFailed && !completer.isCompleted) {
        completer.completeError(StateError(event.message));
      } else if (event is TtsCancelled && !completer.isCompleted) {
        completer.completeError(StateError('Preview cancelled'));
      }
    });

    try {
      await _ensureWorker();
      final espeakDir = await _resolveEspeakDataDir(voice);
      final workDir = Directory('${tempDir.path}/tmp_preview/$requestId');
      await workDir.create(recursive: true);

      _workerPort!.send(
        _SynthesisRequest(
          requestId: requestId,
          voiceId: voice.id,
          modelPath: voice.modelPath!,
          tokensPath: voice.tokensPath!,
          espeakDataPath: espeakDir,
          espeakVoice: voice.espeakVoice,
          text: voice.samplePhrase,
          speakerId: 0,
          speed: 1.0,
          workDir: workDir.path,
          finalWavPath: previewPath,
          cancelFlagAddress: cancelPtr.address,
          isPreview: true,
        ),
      );
    } catch (e, st) {
      _activeStreams.remove(requestId);
      final ptr = _cancelFlags.remove(requestId);
      if (ptr != null) calloc.free(ptr);
      if (!ctrl.isClosed) {
        await ctrl.close();
      }
      if (!completer.isCompleted) {
        completer.completeError(e, st);
      }
    }

    return completer.future;
  }

  /// Immediately stops active synthesis and releases native ONNX resources
  /// (PRD Acceptance Criterion #3).
  void cancelSynthesis(String requestId) {
    final ptr = _cancelFlags[requestId];
    if (ptr != null) {
      ptr.value = 1;
    }
    _workerPort?.send(const _DisposeModelCommand());
  }

  void dispose() {
    for (final ptr in _cancelFlags.values) {
      ptr.value = 1;
    }
    _workerPort?.send(const _DisposeModelCommand());
    _isolate?.kill(priority: Isolate.immediate);
    _receivePort?.close();
    for (final ptr in _cancelFlags.values) {
      calloc.free(ptr);
    }
    _cancelFlags.clear();
    _activeStreams.clear();
  }

  // ---------------------------------------------------------------------------
  // Worker Isolate Entrypoint
  // ---------------------------------------------------------------------------

  static void _workerEntryPoint(_WorkerStartArgs args) {
    sherpa_onnx.initBindings();
    piper.initBindings();

    final commandPort = ReceivePort();
    args.replyPort.send(commandPort.sendPort);

    sherpa_onnx.OfflineTts? cachedTts;
    String? cachedVoiceId;
    String? cachedEspeakDir;

    void freeModel() {
      if (cachedTts != null) {
        cachedTts!.free();
        cachedTts = null;
        cachedVoiceId = null;
      }
    }

    Future<void> handleMessage(dynamic message) async {
      if (message is _DisposeModelCommand) {
        freeModel();
        return;
      }
      if (message is! _SynthesisRequest) return;

      final cancelPtr = Pointer<Int32>.fromAddress(message.cancelFlagAddress);

      try {
        if (cancelPtr.value == 1) {
          freeModel();
          args.replyPort.send(TtsCancelled(message.requestId));
          return;
        }

        if (cachedEspeakDir != message.espeakDataPath) {
          final initRc =
              piper.PiperPhonemize.initialize(message.espeakDataPath);
          if (initRc < 0) {
            throw StateError(
                'Failed to initialize espeak-ng-data at ${message.espeakDataPath}');
          }
          cachedEspeakDir = message.espeakDataPath;
        }

        if (cachedTts == null || cachedVoiceId != message.voiceId) {
          freeModel();
          final vitsConfig = sherpa_onnx.OfflineTtsVitsModelConfig(
            model: message.modelPath,
            tokens: message.tokensPath,
          );
          final modelConfig = sherpa_onnx.OfflineTtsModelConfig(
            vits: vitsConfig,
            numThreads: 2,
            debug: false,
          );
          final ttsConfig = sherpa_onnx.OfflineTtsConfig(
            model: modelConfig,
            maxNumSentences: 1,
          );
          cachedTts = sherpa_onnx.OfflineTts(ttsConfig);
          cachedVoiceId = message.voiceId;
        }

        final tts = cachedTts!;
        final chunks = SentenceChunker.chunk(message.text);
        if (chunks.isEmpty) {
          throw StateError('Please enter some text to generate speech.');
        }

        args.replyPort.send(TtsStarted(message.requestId, chunks.length));

        final chunkFiles = <String>[];
        for (var i = 0; i < chunks.length; i++) {
          if (cancelPtr.value == 1) {
            freeModel();
            await _cleanupDir(message.workDir);
            args.replyPort.send(TtsCancelled(message.requestId));
            return;
          }

          final codepoints = piper.PiperPhonemize.phonemize(
            chunks[i],
            voice: message.espeakVoice,
          ).where((s) => s.isNotEmpty).toList();

          if (codepoints.isEmpty) continue;

          final safeSid = tts.numSpeakers > 0
              ? message.speakerId.clamp(0, tts.numSpeakers - 1)
              : 0;

          final genConfig = sherpa_onnx.OfflineTtsGenerationConfig(
            sid: safeSid,
            speed: message.speed,
            silenceScale: 0.2,
            phonemeCodepoints: codepoints,
          );

          final audio = tts.generateWithConfig(
            text: '',
            config: genConfig,
            onProgress: (Float32List _, double _) {
              return cancelPtr.value == 1 ? 0 : 1;
            },
          );

          if (cancelPtr.value == 1) {
            freeModel();
            await _cleanupDir(message.workDir);
            args.replyPort.send(TtsCancelled(message.requestId));
            return;
          }

          if (audio.samples.isEmpty || audio.sampleRate <= 0) {
            continue;
          }

          final chunkPath = '${message.workDir}/chunk_$i.wav';
          await WavCodec.writeWavFile(
            path: chunkPath,
            samples: audio.samples,
            sampleRate: audio.sampleRate,
          );
          chunkFiles.add(chunkPath);

          final chunkDurationMs =
              ((audio.samples.length * 1000) / audio.sampleRate).round();

          args.replyPort.send(
            TtsChunkReady(
              message.requestId,
              chunkIndex: i,
              totalChunks: chunks.length,
              chunkFilePath: chunkPath,
              durationMs: chunkDurationMs,
            ),
          );
        }

        if (chunkFiles.isEmpty) {
          throw StateError(
              'No audio could be generated for the given text and voice.');
        }

        final merged = await WavCodec.mergeChunkWavFiles(
          chunkPaths: chunkFiles,
          outputPath: message.finalWavPath,
        );
        if (message.isPreview) {
          await _cleanupDir(message.workDir);
        }

        final fileSize = await File(message.finalWavPath).length();
        args.replyPort.send(
          TtsCompleted(
            message.requestId,
            finalWavPath: message.finalWavPath,
            durationMs: merged.durationMs,
            fileSizeBytes: fileSize,
            waveform: merged.waveform,
          ),
        );
      } catch (e) {
        freeModel();
        await _cleanupDir(message.workDir);
        args.replyPort.send(TtsFailed(message.requestId, e.toString()));
      }
    }

    var queue = Future<void>.value();
    commandPort.listen((message) {
      queue = queue.then((_) => handleMessage(message)).catchError((_) {});
    });
  }

  static Future<void> _cleanupDir(String dirPath) async {
    final d = Directory(dirPath);
    if (await d.exists()) {
      await d.delete(recursive: true);
    }
  }
}

final ttsIsolateServiceProvider = Provider<TtsIsolateService>((ref) {
  final service = TtsIsolateService();
  ref.onDispose(service.dispose);
  return service;
});
