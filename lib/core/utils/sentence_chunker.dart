/// Splits raw text into natural sentence-level chunks for progressive
/// offline synthesis (PRD F-04 & F-05).
///
/// Ensures:
/// - First chunk is short enough so first audio plays within ~2 seconds.
/// - No empty chunks are emitted.
/// - Devanagari danda (`।` / `॥`) and standard punctuation (`. ! ? \n`) are handled.
class SentenceChunker {
  SentenceChunker._();

  static const int maxChunkChars = 240;

  /// Split [text] into ordered non-empty synthesis chunks.
  static List<String> chunk(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return const [];

    // Split on newlines first so paragraph breaks stay crisp.
    final paragraphs = trimmed.split(RegExp(r'\r?\n+'));
    final chunks = <String>[];

    for (final paragraph in paragraphs) {
      final p = paragraph.trim();
      if (p.isEmpty) continue;

      final sentencePattern = RegExp(
        r'[^.!?।॥]+(?:[.!?।॥]+(?=\s|$)|$)',
        multiLine: true,
      );
      final matches = sentencePattern.allMatches(p);

      var buffer = StringBuffer();
      for (final match in matches) {
        final sentence = match.group(0)?.trim() ?? '';
        if (sentence.isEmpty) continue;

        if (sentence.length > maxChunkChars) {
          if (buffer.isNotEmpty) {
            chunks.add(buffer.toString().trim());
            buffer = StringBuffer();
          }
          chunks.addAll(_splitLongSentence(sentence));
          continue;
        }

        // Keep the very first chunk as a single short sentence for fast TTFA.
        if (chunks.isEmpty && buffer.isEmpty) {
          chunks.add(sentence);
          continue;
        }

        final candidateLen =
            buffer.isEmpty ? sentence.length : buffer.length + 1 + sentence.length;
        if (candidateLen <= maxChunkChars) {
          if (buffer.isNotEmpty) buffer.write(' ');
          buffer.write(sentence);
        } else {
          if (buffer.isNotEmpty) {
            chunks.add(buffer.toString().trim());
          }
          buffer = StringBuffer(sentence);
        }
      }

      if (buffer.isNotEmpty) {
        chunks.add(buffer.toString().trim());
      }
    }

    return chunks.where((c) => c.trim().isNotEmpty).toList(growable: false);
  }

  static List<String> _splitLongSentence(String sentence) {
    final out = <String>[];
    final clauses = sentence.split(RegExp(r'(?<=[,;:\u2014])\s+'));
    var buf = StringBuffer();

    for (final clause in clauses) {
      final c = clause.trim();
      if (c.isEmpty) continue;
      if (c.length > maxChunkChars) {
        if (buf.isNotEmpty) {
          out.add(buf.toString().trim());
          buf = StringBuffer();
        }
        // Word wrap at maxChunkChars
        final words = c.split(RegExp(r'\s+'));
        for (final w in words) {
          if (buf.isEmpty) {
            buf.write(w);
          } else if (buf.length + 1 + w.length <= maxChunkChars) {
            buf.write(' ');
            buf.write(w);
          } else {
            out.add(buf.toString().trim());
            buf = StringBuffer(w);
          }
        }
      } else if (buf.isEmpty) {
        buf.write(c);
      } else if (buf.length + 1 + c.length <= maxChunkChars) {
        buf.write(' ');
        buf.write(c);
      } else {
        out.add(buf.toString().trim());
        buf = StringBuffer(c);
      }
    }
    if (buf.isNotEmpty) {
      out.add(buf.toString().trim());
    }
    return out;
  }

  /// Derives a clip title from the first words of [text] (PRD F-08).
  static String titleFromText(String text, {int maxChars = 48}) {
    final cleaned = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (cleaned.isEmpty) return 'Untitled Clip';
    if (cleaned.length <= maxChars) return cleaned;
    final cut = cleaned.substring(0, maxChars);
    final lastSpace = cut.lastIndexOf(' ');
    if (lastSpace > 16) {
      return '${cut.substring(0, lastSpace)}…';
    }
    return '$cut…';
  }
}
