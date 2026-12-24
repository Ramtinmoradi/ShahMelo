class Track {
  const Track({
    required this.id,
    required this.title,
    required this.artist,
    this.album,
    this.albumId,
    required this.durationMs,
    required this.sizeBytes,
    required this.dateAdded,
    this.mimeType,
    required this.contentUri,
    this.artworkAsset,
  });

  final String id;
  final String title;
  final String artist;
  final String? album;
  final String? albumId;
  final int durationMs;
  final int sizeBytes;
  final DateTime dateAdded;
  final String? mimeType;
  final String contentUri;
  final String? artworkAsset;

  String get duration {
    final totalSeconds = durationMs ~/ 1000;
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }
}
