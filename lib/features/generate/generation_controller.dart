import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/vaani_tokens.dart';
import '../../core/utils/sentence_chunker.dart';
import '../../data/db/app_database.dart';
import '../../data/repositories/clip_repository.dart';
import '../../data/repositories/preferences_repository.dart';
import '../../data/repositories/voice_repository.dart';
import '../../services/audio/audio_player_service.dart';
import '../../services/tts/tts_isolate_service.dart';

class GenerationState {
  const GenerationState({
    this.text = '',
    this.isGenerating = false,
    this.progress = 0.0,
    this.activeRequestId,
    this.chunksCompleted = 0,
    this.totalChunks = 0,
    this.lastClip,
    this.errorMessage,
  });

  final String text;
  final bool isGenerating;
  final double progress;
  final String? activeRequestId;
  final int chunksCompleted;
  final int totalChunks;
  final ClipsTableData? lastClip;
  final String? errorMessage;

  GenerationState copyWith({
    String? text,
    bool? isGenerating,
    double? progress,
    String? activeRequestId,
    bool clearRequestId = false,
    int? chunksCompleted,
    int? totalChunks,
    ClipsTableData? lastClip,
    bool clearLastClip = false,
    String? errorMessage,
    bool clearError = false,
  }) {
    return GenerationState(
      text: text ?? this.text,
      isGenerating: isGenerating ?? this.isGenerating,
      progress: progress ?? this.progress,
      activeRequestId:
          clearRequestId ? null : (activeRequestId ?? this.activeRequestId),
      chunksCompleted: chunksCompleted ?? this.chunksCompleted,
      totalChunks: totalChunks ?? this.totalChunks,
      lastClip: clearLastClip ? null : (lastClip ?? this.lastClip),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class GenerationController extends Notifier<GenerationState> {
  StreamSubscription<TtsEvent>? _sub;

  @override
  GenerationState build() {
    ref.onDispose(() => _sub?.cancel());
    return const GenerationState();
  }

  void setText(String value) {
    final bounded = value.length > 20000 ? value.substring(0, 20000) : value;
    state = state.copyWith(text: bounded, clearError: true);
  }

  void loadForRegenerate(ClipsTableData clip) {
    state = state.copyWith(
      text: clip.textContent,
      clearError: true,
      clearLastClip: true,
    );
    unawaited(ref.read(preferencesProvider.notifier).setDefaultVoiceId(clip.voiceId));
    unawaited(ref.read(preferencesProvider.notifier).setSelectedSpeakerId(clip.speakerId));
    unawaited(ref.read(preferencesProvider.notifier).setDefaultSpeed(clip.speed));
  }

  Future<void> generate() async {
    if (state.isGenerating) return;
    final trimmed = state.text.trim();
    if (trimmed.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Type or paste some text to generate speech.',
      );
      return;
    }

    final prefs = ref.read(preferencesProvider);
    final voiceRepo = ref.read(voiceRepositoryProvider);
    var voice = await voiceRepo.getVoice(prefs.defaultVoiceId);

    // Fall back to any installed voice if default isn't installed.
    if (voice == null ||
        voice.downloadState != VoiceDownloadStatus.installed.name) {
      final all = await voiceRepo.watchInstalledVoices().first;
      if (all.isNotEmpty) {
        voice = all.first;
        await ref.read(preferencesProvider.notifier).setDefaultVoiceId(voice.id);
      }
    }

    if (voice == null ||
        voice.downloadState != VoiceDownloadStatus.installed.name) {
      state = state.copyWith(
        errorMessage:
            'No voice installed yet. Open Voices to download a voice first.',
      );
      return;
    }

    final selectedVoice = voice;
    final requestId = 'clip_${DateTime.now().millisecondsSinceEpoch}';
    final title = SentenceChunker.titleFromText(trimmed);

    state = state.copyWith(
      isGenerating: true,
      progress: 0.04,
      activeRequestId: requestId,
      chunksCompleted: 0,
      totalChunks: 0,
      clearError: true,
      clearLastClip: true,
    );

    final player = ref.read(audioPlayerProvider.notifier);
    await player.beginStreamingSession(
      title: title,
      voiceName: selectedVoice.name,
      languageLabel: selectedVoice.languageLabel,
      accentColorHex: selectedVoice.accentColorHex,
    );

    final tts = ref.read(ttsIsolateServiceProvider);
    await _sub?.cancel();
    _sub = tts
        .synthesize(
          requestId: requestId,
          voice: selectedVoice,
          text: trimmed,
          speakerId: prefs.selectedSpeakerId,
          speed: prefs.defaultSpeed,
        )
        .listen((event) async {
      if (event is TtsStarted) {
        state = state.copyWith(
          totalChunks: event.totalChunks,
          progress: 0.08,
        );
      } else if (event is TtsChunkReady) {
        final completed = event.chunkIndex + 1;
        final pct = event.totalChunks > 0
            ? (completed / event.totalChunks).clamp(0.08, 0.96)
            : 0.5;
        state = state.copyWith(
          chunksCompleted: completed,
          totalChunks: event.totalChunks,
          progress: pct,
        );
        await player.appendStreamingChunk(
          event.chunkFilePath,
          event.durationMs,
        );
      } else if (event is TtsCompleted) {
        final clipCompanion = ClipsTableCompanion.insert(
          id: requestId,
          title: title,
          textContent: trimmed,
          voiceId: selectedVoice.id,
          voiceName: selectedVoice.name,
          languageLabel: selectedVoice.languageLabel,
          speakerId: Value(prefs.selectedSpeakerId),
          speed: Value(prefs.defaultSpeed),
          durationMs: event.durationMs,
          filePath: event.finalWavPath,
          fileSizeBytes: event.fileSizeBytes,
          waveformJson: Value(jsonEncode(event.waveform)),
          accentColorHex: selectedVoice.accentColorHex,
        );
        await ref.read(clipRepositoryProvider).insertClip(clipCompanion);

        final savedClip = ClipsTableData(
          id: requestId,
          title: title,
          textContent: trimmed,
          voiceId: selectedVoice.id,
          voiceName: selectedVoice.name,
          languageLabel: selectedVoice.languageLabel,
          speakerId: prefs.selectedSpeakerId,
          speed: prefs.defaultSpeed,
          durationMs: event.durationMs,
          filePath: event.finalWavPath,
          fileSizeBytes: event.fileSizeBytes,
          waveformJson: jsonEncode(event.waveform),
          accentColorHex: selectedVoice.accentColorHex,
          createdAt: DateTime.now(),
        );

        await player.finalizeStreamingClip(savedClip);
        unawaited(VaaniHaptics.medium());

        state = state.copyWith(
          isGenerating: false,
          progress: 1.0,
          clearRequestId: true,
          lastClip: savedClip,
        );
      } else if (event is TtsCancelled) {
        await player.stopAndClear();
        state = state.copyWith(
          isGenerating: false,
          progress: 0.0,
          clearRequestId: true,
        );
      } else if (event is TtsFailed) {
        await player.stopAndClear();
        state = state.copyWith(
          isGenerating: false,
          progress: 0.0,
          clearRequestId: true,
          errorMessage: event.message,
        );
      }
    });
  }

  Future<void> cancel() async {
    final reqId = state.activeRequestId;
    if (reqId != null) {
      ref.read(ttsIsolateServiceProvider).cancelSynthesis(reqId);
    }
    await ref.read(audioPlayerProvider.notifier).stopAndClear();
    state = state.copyWith(
      isGenerating: false,
      progress: 0.0,
      clearRequestId: true,
    );
  }
}

final generationProvider =
    NotifierProvider<GenerationController, GenerationState>(
  GenerationController.new,
);
