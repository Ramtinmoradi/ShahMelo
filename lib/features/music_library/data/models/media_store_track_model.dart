import '../../domain/entities/track.dart';

class MediaStoreTrackModel {
  const MediaStoreTrackModel({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.albumId,
    required this.durationMs,
    required this.sizeBytes,
    required this.dateAddedMs,
    required this.mimeType,
    required this.contentUri,
  });

  final String id;
  final String title;
  final String artist;
  final String? album;
  final String? albumId;
  final int durationMs;
  final int sizeBytes;
  final int dateAddedMs;
  final String? mimeType;
  final String contentUri;

  factory MediaStoreTrackModel.fromMap(Map<String, dynamic> map) {
    final title = _text(map['title'], fallback: 'Unknown title');
    final artist = _text(map['artist'], fallback: 'Unknown artist');
    final volume = _text(map['volumeName'], fallback: 'external');
    final mediaId = _text(map['mediaId'], fallback: map['contentUri'] ?? title);
    return MediaStoreTrackModel(
      id: '$volume:$mediaId',
      title: title,
      artist: artist,
      album: _nullableText(map['album']),
      albumId: _nullableText(map['albumId']),
      durationMs: _integer(map['durationMs']),
      sizeBytes: _integer(map['sizeBytes']),
      dateAddedMs: _integer(map['dateAddedMs']),
      mimeType: _nullableText(map['mimeType']),
      contentUri: _text(map['contentUri'], fallback: ''),
    );
  }

  Track toEntity() {
    return Track(
      id: id,
      title: title,
      artist: artist,
      album: album,
      albumId: albumId,
      durationMs: durationMs,
      sizeBytes: sizeBytes,
      dateAdded: DateTime.fromMillisecondsSinceEpoch(dateAddedMs),
      mimeType: mimeType,
      contentUri: contentUri,
    );
  }

  static String _text(Object? value, {required String fallback}) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? fallback : text;
  }

  static String? _nullableText(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  static int _integer(Object? value) =>
      value is num ? value.toInt() : int.tryParse('$value') ?? 0;
}
