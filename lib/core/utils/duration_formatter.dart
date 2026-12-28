abstract final class DurationFormatter {
  static String format(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 86400 * 10);
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final mm = minutes.toString().padLeft(2, '0');
    final ss = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      return '$hours:$mm:$ss';
    }
    return '$mm:$ss';
  }

  static String formatTotalLabel(Duration total) {
    final totalMinutes = total.inMinutes;
    if (totalMinutes < 60) {
      return '$totalMinutes min';
    }
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    final mm = minutes.toString().padLeft(2, '0');
    return '$hours hr $mm min';
  }

  static String formatAudioBadge(String mimeType) {
    final lower = mimeType.toLowerCase();
    if (lower.contains('flac')) return 'FLAC · Lossless';
    if (lower.contains('wav')) return 'WAV · Uncompressed';
    if (lower.contains('mp4') ||
        lower.contains('m4a') ||
        lower.contains('aac')) {
      return 'AAC · Local';
    }
    if (lower.contains('ogg') || lower.contains('opus')) return 'OGG · Local';
    if (lower.contains('mpeg') || lower.contains('mp3')) return 'MP3 · Local';
    return 'Local audio';
  }
}
