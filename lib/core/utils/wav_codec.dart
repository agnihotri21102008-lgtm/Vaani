import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

/// Pure Dart RIFF/WAV encoder, merger, and waveform analyzer.
///
/// Writes standard 16-bit signed PCM mono WAV files (compatible with every
/// Android/iOS media player and share target, PRD Acceptance Criterion #4).
class WavCodec {
  WavCodec._();

  static const int _headerSize = 44;

  /// Converts float32 PCM samples in `[-1.0, 1.0]` to 16-bit PCM WAV bytes.
  static Uint8List encodePcm16Wav(Float32List samples, int sampleRate) {
    final dataBytes = samples.length * 2;
    final totalBytes = _headerSize + dataBytes;
    final buffer = ByteData(totalBytes);

    // RIFF header
    _writeAscii(buffer, 0, 'RIFF');
    buffer.setUint32(4, 36 + dataBytes, Endian.little);
    _writeAscii(buffer, 8, 'WAVE');

    // fmt subchunk
    _writeAscii(buffer, 12, 'fmt ');
    buffer.setUint32(16, 16, Endian.little); // PCM subchunk size
    buffer.setUint16(20, 1, Endian.little); // AudioFormat = 1 (PCM)
    buffer.setUint16(22, 1, Endian.little); // NumChannels = 1 (Mono)
    buffer.setUint32(24, sampleRate, Endian.little);
    buffer.setUint32(28, sampleRate * 2, Endian.little); // ByteRate
    buffer.setUint16(32, 2, Endian.little); // BlockAlign
    buffer.setUint16(34, 16, Endian.little); // BitsPerSample

    // data subchunk
    _writeAscii(buffer, 36, 'data');
    buffer.setUint32(40, dataBytes, Endian.little);

    var offset = _headerSize;
    for (var i = 0; i < samples.length; i++) {
      final clamped = samples[i].clamp(-1.0, 1.0);
      final pcm = (clamped * 32767.0).round().clamp(-32768, 32767);
      buffer.setInt16(offset, pcm, Endian.little);
      offset += 2;
    }

    return buffer.buffer.asUint8List();
  }

  /// Writes float32 PCM samples to a canonical 16-bit PCM WAV file at [path].
  static Future<void> writeWavFile({
    required String path,
    required Float32List samples,
    required int sampleRate,
  }) async {
    final file = File(path);
    await file.parent.create(recursive: true);
    final bytes = encodePcm16Wav(samples, sampleRate);
    await file.writeAsBytes(bytes, flush: true);
  }

  /// Merges multiple mono 16-bit PCM WAV chunk files into one canonical WAV
  /// file at [outputPath], inserting a short [gapMs] silence between chunks.
  static Future<({int durationMs, List<double> waveform})> mergeChunkWavFiles({
    required List<String> chunkPaths,
    required String outputPath,
    int gapMs = 80,
  }) async {
    if (chunkPaths.isEmpty) {
      throw ArgumentError('chunkPaths must not be empty');
    }

    final pcmChunks = <Uint8List>[];
    var sampleRate = 22050;

    for (final path in chunkPaths) {
      final bytes = await File(path).readAsBytes();
      if (bytes.length <= _headerSize) continue;
      final header = ByteData.sublistView(bytes, 0, _headerSize);
      sampleRate = header.getUint32(24, Endian.little);
      final dataOffset = _findDataChunkOffset(bytes);
      if (dataOffset < 0 || dataOffset + 8 >= bytes.length) continue;
      final dataLen = ByteData.sublistView(bytes, dataOffset + 4, dataOffset + 8)
          .getUint32(0, Endian.little);
      final end = math.min(bytes.length, dataOffset + 8 + dataLen);
      if (end > dataOffset + 8) {
        pcmChunks.add(bytes.sublist(dataOffset + 8, end));
      }
    }

    final gapSampleCount = ((sampleRate * gapMs) / 1000).round();
    final gapBytes = Uint8List(gapSampleCount * 2);

    var totalPcmBytes = 0;
    for (var i = 0; i < pcmChunks.length; i++) {
      totalPcmBytes += pcmChunks[i].length;
      if (i + 1 < pcmChunks.length) {
        totalPcmBytes += gapBytes.length;
      }
    }

    final outBytes = Uint8List(_headerSize + totalPcmBytes);
    final hdr = ByteData.sublistView(outBytes, 0, _headerSize);
    _writeAscii(hdr, 0, 'RIFF');
    hdr.setUint32(4, 36 + totalPcmBytes, Endian.little);
    _writeAscii(hdr, 8, 'WAVE');
    _writeAscii(hdr, 12, 'fmt ');
    hdr.setUint32(16, 16, Endian.little);
    hdr.setUint16(20, 1, Endian.little);
    hdr.setUint16(22, 1, Endian.little);
    hdr.setUint32(24, sampleRate, Endian.little);
    hdr.setUint32(28, sampleRate * 2, Endian.little);
    hdr.setUint16(32, 2, Endian.little);
    hdr.setUint16(34, 16, Endian.little);
    _writeAscii(hdr, 36, 'data');
    hdr.setUint32(40, totalPcmBytes, Endian.little);

    var cursor = _headerSize;
    for (var i = 0; i < pcmChunks.length; i++) {
      final chunk = pcmChunks[i];
      outBytes.setRange(cursor, cursor + chunk.length, chunk);
      cursor += chunk.length;
      if (i + 1 < pcmChunks.length) {
        outBytes.setRange(cursor, cursor + gapBytes.length, gapBytes);
        cursor += gapBytes.length;
      }
    }

    final outFile = File(outputPath);
    await outFile.parent.create(recursive: true);
    await outFile.writeAsBytes(outBytes, flush: true);

    final totalSamples = totalPcmBytes ~/ 2;
    final durationMs = sampleRate > 0 ? ((totalSamples * 1000) / sampleRate).round() : 0;
    final waveform = extractWaveformFromPcm16(
      Uint8List.sublistView(outBytes, _headerSize),
      bars: 44,
    );

    return (durationMs: durationMs, waveform: waveform);
  }

  /// Computes normalized `[0.08, 1.0]` peak-RMS waveform bars from float samples.
  static List<double> extractWaveform(Float32List samples, {int bars = 44}) {
    if (samples.isEmpty || bars <= 0) {
      return List<double>.filled(bars, 0.12);
    }
    final step = math.max(1, samples.length ~/ bars);
    final result = <double>[];
    var peakMax = 0.001;

    for (var b = 0; b < bars; b++) {
      final start = b * step;
      if (start >= samples.length) {
        result.add(0.08);
        continue;
      }
      final end = math.min(samples.length, start + step);
      var sumSq = 0.0;
      for (var i = start; i < end; i++) {
        final s = samples[i];
        sumSq += s * s;
      }
      final rms = math.sqrt(sumSq / (end - start));
      if (rms > peakMax) peakMax = rms;
      result.add(rms);
    }

    return result
        .map((v) => (0.12 + 0.88 * (v / peakMax)).clamp(0.12, 1.0))
        .toList(growable: false);
  }

  /// Computes normalized `[0.12, 1.0]` waveform bars from raw 16-bit PCM bytes.
  static List<double> extractWaveformFromPcm16(Uint8List pcmBytes, {int bars = 44}) {
    final sampleCount = pcmBytes.length ~/ 2;
    if (sampleCount == 0) return List<double>.filled(bars, 0.12);
    final data = ByteData.sublistView(pcmBytes);
    final step = math.max(1, sampleCount ~/ bars);
    final raw = <double>[];
    var peakMax = 0.001;

    for (var b = 0; b < bars; b++) {
      final start = b * step;
      if (start >= sampleCount) {
        raw.add(0.0);
        continue;
      }
      final end = math.min(sampleCount, start + step);
      var sumSq = 0.0;
      for (var i = start; i < end; i++) {
        final v = data.getInt16(i * 2, Endian.little) / 32768.0;
        sumSq += v * v;
      }
      final rms = math.sqrt(sumSq / (end - start));
      if (rms > peakMax) peakMax = rms;
      raw.add(rms);
    }

    return raw
        .map((v) => (0.12 + 0.88 * (v / peakMax)).clamp(0.12, 1.0))
        .toList(growable: false);
  }

  static int _findDataChunkOffset(Uint8List bytes) {
    var pos = 12;
    while (pos + 8 <= bytes.length) {
      final id = String.fromCharCodes(bytes.sublist(pos, pos + 4));
      if (id == 'data') return pos;
      final size = ByteData.sublistView(bytes, pos + 4, pos + 8)
          .getUint32(0, Endian.little);
      pos += 8 + size + (size.isOdd ? 1 : 0);
    }
    return -1;
  }

  static void _writeAscii(ByteData data, int offset, String value) {
    for (var i = 0; i < value.length; i++) {
      data.setUint8(offset + i, value.codeUnitAt(i));
    }
  }
}
