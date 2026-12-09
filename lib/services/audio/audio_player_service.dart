import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../data/db/app_database.dart';

/// Immutable snapshot of the currently loaded audio clip & playback state.
class VaaniPlayerState {
  const VaaniPlayerState({
    this.activeClip,
    this.isPlaying = false,
    this.isStreamingChunks = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.playbackSpeed = 1.0,
    this.waveform = const [],
  });

  final ClipsTableData? activeClip;
  final bool isPlaying;
  final bool isStreamingChunks;
  final Duration position;
  final Duration duration;
  final double playbackSpeed;
  final List<double> waveform;

  bool get hasClip => activeClip != null;

  VaaniPlayerState copyWith({
    ClipsTableData? activeClip,
    bool clearClip = false,
    bool? isPlaying,
    bool? isStreamingChunks,
    Duration? position,
    Duration? duration,
    double? playbackSpeed,
    List<double>? waveform,
  }) {
    return VaaniPlayerState(
      activeClip: clearClip ? null : (activeClip ?? this.activeClip),
      isPlaying: isPlaying ?? this.isPlaying,
      isStreamingChunks: isStreamingChunks ?? this.isStreamingChunks,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      waveform: waveform ?? this.waveform,
    );
  }
}

/// Manages `just_audio` playback for both progressive synthesis chunks and
/// saved library clips (PRD F-05, mini-player & full player sheet).
class AudioPlayerController extends Notifier<VaaniPlayerState> {
  late final AudioPlayer _player;
  late final AudioPlayer _previewPlayer;
  final List<StreamSubscription<dynamic>> _subs = [];
  StreamSubscription<ProcessingState>? _finalizeSub;
  Directory? _streamingWorkDir;
  bool _hasStartedFirstChunk = false;

  @override
  VaaniPlayerState build() {
    _player = AudioPlayer();
    _previewPlayer = AudioPlayer();

    _subs.add(
      _player.playingStream.listen((playing) {
        state = state.copyWith(isPlaying: playing);
      }),
    );

    _subs.add(
      _player.positionStream.listen((pos) {
        if (!state.isStreamingChunks) {
          state = state.copyWith(position: pos);
        }
      }),
    );

    _subs.add(
      _player.durationStream.listen((dur) {
        if (dur != null && !state.isStreamingChunks) {
          state = state.copyWith(duration: dur);
        }
      }),
    );

    _subs.add(
      _player.playerStateStream.listen((ps) {
        if (ps.processingState == ProcessingState.completed &&
            !state.isStreamingChunks) {
          state = state.copyWith(isPlaying: false, position: state.duration);
        }
      }),
    );

    ref.onDispose(() {
      _finalizeSub?.cancel();
      for (final s in _subs) {
        s.cancel();
      }
      _player.dispose();
      _previewPlayer.dispose();
    });

    return const VaaniPlayerState();
  }

  Future<void> _cancelFinalizeSub() async {
    await _finalizeSub?.cancel();
    _finalizeSub = null;
  }

  Future<void> _cleanupStreamingWorkDir() async {
    final dir = _streamingWorkDir;
    _streamingWorkDir = null;
    if (dir != null) {
      try {
        if (await dir.exists()) {
          await dir.delete(recursive: true);
        }
      } catch (_) {}
    }
  }

  Future<void> _stopPreviewIfPlaying() async {
    if (_previewPlayer.playing) {
      await _previewPlayer.stop();
    }
  }

  Future<void> _swapFinalizedClip({required bool resumePlaying}) async {
    final clip = state.activeClip;
    if (clip == null || clip.filePath.isEmpty) return;
    if (!await File(clip.filePath).exists()) return;
    await _cancelFinalizeSub();
    await _player.setFilePath(clip.filePath);
    if (!resumePlaying) {
      await _player.pause();
      await _player.seek(Duration.zero);
    }
    state = state.copyWith(
      isStreamingChunks: false,
      position: Duration.zero,
    );
    await _cleanupStreamingWorkDir();
  }

  /// Prepares the player for incoming sentence chunks so playback begins as
  /// soon as the first chunk finishes synthesizing (PRD F-05).
  Future<void> beginStreamingSession({
    required String title,
    required String voiceName,
    required String languageLabel,
    required int accentColorHex,
  }) async {
    await _cancelFinalizeSub();
    await _stopPreviewIfPlaying();
    _hasStartedFirstChunk = false;
    await _player.stop();
    await _cleanupStreamingWorkDir();
    await _player.setSpeed(1.0);
    state = VaaniPlayerState(
      activeClip: ClipsTableData(
        id: 'streaming',
        title: title,
        textContent: '',
        voiceId: '',
        voiceName: voiceName,
        languageLabel: languageLabel,
        speakerId: 0,
        speed: 1.0,
        durationMs: 0,
        filePath: '',
        fileSizeBytes: 0,
        waveformJson: '[]',
        accentColorHex: accentColorHex,
        createdAt: DateTime.now(),
      ),
      isStreamingChunks: true,
      playbackSpeed: 1.0,
    );
  }

  /// Appends a newly synthesized chunk WAV file and starts playback immediately
  /// on chunk 0.
  Future<void> appendStreamingChunk(String filePath, int chunkDurationMs) async {
    _streamingWorkDir ??= File(filePath).parent;
    final source = AudioSource.file(filePath);
    if (!_hasStartedFirstChunk) {
      _hasStartedFirstChunk = true;
      await _player.setAudioSources([source]);
      state = state.copyWith(
        duration: Duration(milliseconds: chunkDurationMs),
      );
      unawaited(_player.play());
    } else {
      await _player.addAudioSource(source);
      state = state.copyWith(
        duration: state.duration + Duration(milliseconds: chunkDurationMs),
      );
    }
  }

  /// Finalizes streaming onto the canonical merged WAV clip without jarring
  /// interruption if already finished, or loads the finalized clip seamlessly.
  Future<void> finalizeStreamingClip(ClipsTableData clip) async {
    await _cancelFinalizeSub();
    final wasPlaying = _player.playing;
    final waveform = parseWaveform(clip.waveformJson);

    // If playback already ended or user hasn't finished listening, bind the
    // canonical file so seek/replay operates over the full merged clip.
    if (!wasPlaying) {
      await _player.setFilePath(clip.filePath);
      await _cleanupStreamingWorkDir();
      state = state.copyWith(
        activeClip: clip,
        isStreamingChunks: false,
        duration: Duration(milliseconds: clip.durationMs),
        waveform: waveform,
      );
      return;
    }

    // Keep chunk queue active until completion, while surfacing full metadata
    // and keeping isStreamingChunks true until swapped to the merged WAV.
    state = state.copyWith(
      activeClip: clip,
      isStreamingChunks: true,
      duration: Duration(milliseconds: clip.durationMs),
      waveform: waveform,
    );

    _finalizeSub = _player.processingStateStream
        .where((s) => s == ProcessingState.completed)
        .take(1)
        .listen((_) async {
      if (state.activeClip?.id == clip.id &&
          await File(clip.filePath).exists()) {
        await _player.setFilePath(clip.filePath);
        await _player.pause();
        await _player.seek(Duration.zero);
        state = state.copyWith(
          isStreamingChunks: false,
          isPlaying: false,
          position: Duration.zero,
        );
        await _cleanupStreamingWorkDir();
      }
    });
  }

  /// Loads and plays a saved [ClipsTableData] from Library or Generate.
  Future<void> loadAndPlayClip(ClipsTableData clip, {bool autoPlay = true}) async {
    if (!await File(clip.filePath).exists()) return;
    await _cancelFinalizeSub();
    await _stopPreviewIfPlaying();
    await _player.stop();
    await _cleanupStreamingWorkDir();
    await _player.setSpeed(state.playbackSpeed);
    final dur = await _player.setFilePath(clip.filePath);
    state = state.copyWith(
      activeClip: clip,
      isStreamingChunks: false,
      position: Duration.zero,
      duration: dur ?? Duration(milliseconds: clip.durationMs),
      waveform: parseWaveform(clip.waveformJson),
    );
    if (autoPlay) {
      await _player.play();
    }
  }

  /// Plays an arbitrary temporary WAV file (used for Voices preview clips)
  /// without disturbing the active library/generated clip in the mini-player.
  Future<void> playPreviewFile(String wavPath) async {
    if (!await File(wavPath).exists()) return;
    if (_player.playing) {
      await _player.pause();
    }
    await _previewPlayer.stop();
    await _previewPlayer.setSpeed(1.0);
    await _previewPlayer.setFilePath(wavPath);
    await _previewPlayer.play();
  }

  Future<void> togglePlayPause() async {
    if (_player.playing) {
      await _player.pause();
    } else {
      await _stopPreviewIfPlaying();
      if (_player.processingState == ProcessingState.completed) {
        if (state.isStreamingChunks &&
            state.activeClip != null &&
            state.activeClip!.filePath.isNotEmpty) {
          await _swapFinalizedClip(resumePlaying: true);
        } else {
          await _player.seek(Duration.zero);
        }
      }
      await _player.play();
    }
  }

  Future<void> pause() => _player.pause();

  Future<void> stopAndClear() async {
    await _cancelFinalizeSub();
    await _player.stop();
    await _cleanupStreamingWorkDir();
    state = const VaaniPlayerState();
  }

  Future<void> seek(Duration position) async {
    if (state.isStreamingChunks &&
        state.activeClip != null &&
        state.activeClip!.filePath.isNotEmpty) {
      final wasPlaying = _player.playing;
      await _swapFinalizedClip(resumePlaying: wasPlaying);
    }
    final maxDur = state.duration;
    final clamped = position < Duration.zero
        ? Duration.zero
        : (maxDur > Duration.zero && position > maxDur ? maxDur : position);
    await _player.seek(clamped);
    state = state.copyWith(position: clamped);
  }

  Future<void> seekRelative(Duration delta) async {
    final current = state.isStreamingChunks ? state.position : _player.position;
    await seek(current + delta);
  }

  Future<void> replay() async {
    await _stopPreviewIfPlaying();
    await _cancelFinalizeSub();
    if (state.activeClip != null &&
        state.activeClip!.filePath.isNotEmpty &&
        await File(state.activeClip!.filePath).exists()) {
      await _player.setFilePath(state.activeClip!.filePath);
      await _cleanupStreamingWorkDir();
    }
    state = state.copyWith(
      isStreamingChunks: false,
      position: Duration.zero,
    );
    await _player.seek(Duration.zero);
    await _player.play();
  }

  Future<void> setSpeed(double speed) async {
    final clamped = speed.clamp(0.5, 2.0);
    await _player.setSpeed(clamped);
    state = state.copyWith(playbackSpeed: clamped);
  }

  static List<double> parseWaveform(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => (e as num).toDouble()).toList(growable: false);
      }
    } catch (_) {}
    return const [];
  }
}

final audioPlayerProvider =
    NotifierProvider<AudioPlayerController, VaaniPlayerState>(
  AudioPlayerController.new,
);
