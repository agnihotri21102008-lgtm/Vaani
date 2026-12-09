import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:vaani/core/utils/formatters.dart';
import 'package:vaani/core/utils/sentence_chunker.dart';
import 'package:vaani/core/utils/wav_codec.dart';
import 'package:vaani/data/catalog/voice_catalog.dart';
import 'package:vaani/services/audio/audio_player_service.dart';

void main() {
  group('SentenceChunker', () {
    test('returns empty list for blank input', () {
      expect(SentenceChunker.chunk('   \n\t  '), isEmpty);
    });

    test('splits first sentence separately for fast first audio', () {
      const text =
          'Hello world! This is the second sentence. And here is a third sentence.';
      final chunks = SentenceChunker.chunk(text);
      expect(chunks.length, greaterThanOrEqualTo(2));
      expect(chunks.first, equals('Hello world!'));
    });

    test('handles Hindi Devanagari danda punctuation', () {
      const text = 'नमस्ते दुनिया। यह वाणी ऐप है। क्या हाल हैं?';
      final chunks = SentenceChunker.chunk(text);
      expect(chunks.length, greaterThanOrEqualTo(2));
      expect(chunks.first, equals('नमस्ते दुनिया।'));
    });

    test('splits long sentences under maxChunkChars', () {
      final longSentence = List.filled(50, 'word').join(' ');
      final chunks = SentenceChunker.chunk(longSentence);
      expect(chunks.length, greaterThan(1));
      for (final c in chunks) {
        expect(c.length, lessThanOrEqualTo(SentenceChunker.maxChunkChars));
      }
    });

    test('derives clip title from first words', () {
      expect(SentenceChunker.titleFromText('  Hello   world! '), 'Hello world!');
      expect(SentenceChunker.titleFromText(''), 'Untitled Clip');
    });
  });

  group('WavCodec', () {
    test('encodes valid RIFF/WAVE 16-bit PCM header and payload', () {
      final samples = Float32List.fromList([0.0, 0.5, -0.5, 1.0, -1.0]);
      final wav = WavCodec.encodePcm16Wav(samples, 22050);

      expect(String.fromCharCodes(wav.sublist(0, 4)), equals('RIFF'));
      expect(String.fromCharCodes(wav.sublist(8, 12)), equals('WAVE'));
      expect(String.fromCharCodes(wav.sublist(12, 16)), equals('fmt '));
      expect(String.fromCharCodes(wav.sublist(36, 40)), equals('data'));
      expect(wav.length, equals(44 + samples.length * 2));

      final bd = ByteData.sublistView(wav);
      expect(bd.getUint32(24, Endian.little), equals(22050));
      expect(bd.getUint16(34, Endian.little), equals(16));
      expect(bd.getInt16(44, Endian.little), equals(0));
      expect(bd.getInt16(44 + 6, Endian.little), equals(32767));
      expect(bd.getInt16(44 + 8, Endian.little), equals(-32767));
    });

    test('merges multiple chunk WAV files into one valid WAV', () async {
      final tempDir = await Directory.systemTemp.createTemp('vaani_wav_test_');
      try {
        final c1 = '${tempDir.path}/c1.wav';
        final c2 = '${tempDir.path}/c2.wav';
        final out = '${tempDir.path}/out.wav';

        await WavCodec.writeWavFile(
          path: c1,
          samples: Float32List.fromList(List.filled(2205, 0.25)),
          sampleRate: 22050,
        );
        await WavCodec.writeWavFile(
          path: c2,
          samples: Float32List.fromList(List.filled(2205, -0.25)),
          sampleRate: 22050,
        );

        final merged = await WavCodec.mergeChunkWavFiles(
          chunkPaths: [c1, c2],
          outputPath: out,
          gapMs: 100,
        );

        expect(await File(out).exists(), isTrue);
        expect(merged.durationMs, inInclusiveRange(280, 320));
        expect(merged.waveform.length, equals(44));
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });

  group('VoiceCatalog', () {
    test('contains valid entries with unique IDs and SHA-256 digests', () {
      final ids = <String>{};
      final shaPattern = RegExp(r'^[0-9a-f]{64}$');
      for (final entry in VoiceCatalog.entries) {
        expect(ids.add(entry.id), isTrue, reason: 'Duplicate ID ${entry.id}');
        expect(entry.archiveSizeBytes, greaterThan(1000000));
        expect(shaPattern.hasMatch(entry.sha256), isTrue);
        expect(entry.archiveUrl, startsWith('https://'));
        expect(entry.archiveUrl.contains('-fp16'), isFalse);
      }
      expect(ids.contains(VoiceCatalog.defaultVoiceId), isTrue);
    });
  });

  group('AudioPlayerController.parseWaveform', () {
    test('parses valid numeric JSON arrays and ignores malformed input', () {
      expect(
        AudioPlayerController.parseWaveform('[0, 0.25, 1]'),
        equals([0.0, 0.25, 1.0]),
      );
      expect(AudioPlayerController.parseWaveform('[]'), isEmpty);
      expect(AudioPlayerController.parseWaveform('not-json'), isEmpty);
      expect(AudioPlayerController.parseWaveform('{"a": 1}'), isEmpty);
    });
  });

  group('VaaniFormatters', () {
    test('formats duration, bytes, and speed labels', () {
      expect(VaaniFormatters.durationMs(65000), equals('01:05'));
      expect(VaaniFormatters.bytes(512), equals('512 B'));
      expect(VaaniFormatters.bytes(1024 * 1024 * 35), equals('35.0 MB'));
      expect(VaaniFormatters.speedLabel(1.0), equals('1×'));
      expect(VaaniFormatters.speedLabel(1.25), equals('1.25×'));
    });
  });
}
