import 'package:shahmelo/shared/domain/entities/track.dart';

class TrackModel {
  const TrackModel._();

  static Track fromMediaStoreMap(Map<String, Object?> map) {
    final id = _asString(map['id'], fallback: '');
    final contentUri = _asString(map['contentUri'], fallback: '');
    final displayName = _asString(map['displayName'], fallback: '');
    final rawTitle = _asString(map['title'], fallback: '');
    final title = rawTitle.isNotEmpty ? rawTitle : _fallbackTitle(displayName);
    final artist = _normalize(
      _asString(map['artist'], fallback: ''),
      'Unknown Artist',
    );
    final album = _normalize(
      _asString(map['album'], fallback: ''),
      'Unknown Album',
    );
    final albumId = _asString(map['albumId'], fallback: '0');
    final artistId = _asString(map['artistId'], fallback: '0');
    final durationMs = _asInt(map['durationMs']);
    final fileSize = _asInt(map['fileSize']);
    final mimeType = _asString(map['mimeType'], fallback: '');
    final relativePath = _asString(map['relativePath'], fallback: 'Music');
    final dateModifiedMs = _asInt(map['dateModifiedMs']);
    final trackNumber = _asInt(map['trackNumber']);
    final artworkUri = map['artworkUri'] is String
        ? map['artworkUri'] as String
        : null;

    return Track(
      id: id,
      contentUri: contentUri,
      title: title,
      artist: artist,
      album: album,
      albumId: albumId,
      artistId: artistId,
      duration: Duration(milliseconds: durationMs < 0 ? 0 : durationMs),
      fileSize: fileSize < 0 ? 0 : fileSize,
      mimeType: mimeType,
      displayName: displayName,
      relativePath: relativePath.isEmpty ? 'Music' : relativePath,
      dateModifiedMs: dateModifiedMs,
      trackNumber: trackNumber,
      artworkUri: artworkUri,
    );
  }

  static String _asString(Object? value, {required String fallback}) {
    if (value is String) return value.trim();
    if (value != null) return value.toString().trim();
    return fallback;
  }

  static int _asInt(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static String _normalize(String value, String fallback) {
    if (value.isEmpty || value.toLowerCase() == '<unknown>') {
      return fallback;
    }
    return value;
  }

  static String _fallbackTitle(String displayName) {
    if (displayName.isEmpty) return 'Untitled Track';
    final dot = displayName.lastIndexOf('.');
    return dot > 0 ? displayName.substring(0, dot) : displayName;
  }
}
