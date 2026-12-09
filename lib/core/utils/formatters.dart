/// Human-friendly formatting helpers for durations, file sizes, and dates.
class VaaniFormatters {
  VaaniFormatters._();

  static String duration(Duration d) {
    final totalSeconds = d.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  static String durationMs(int ms) => duration(Duration(milliseconds: ms));

  static String bytes(int byteCount) {
    if (byteCount < 1024) return '$byteCount B';
    if (byteCount < 1024 * 1024) {
      return '${(byteCount / 1024).toStringAsFixed(1)} KB';
    }
    if (byteCount < 1024 * 1024 * 1024) {
      return '${(byteCount / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(byteCount / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
  }

  static String relativeDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes}m ago';
    if (diff.inDays < 1 && date.day == now.day) {
      final h = date.hour.toString().padLeft(2, '0');
      final m = date.minute.toString().padLeft(2, '0');
      return 'Today, $h:$m';
    }
    if (diff.inDays < 2) return 'Yesterday';
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  static String speedLabel(double speed) => '${speed.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '')}×';
}
