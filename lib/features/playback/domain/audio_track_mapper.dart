import 'package:audio_service/audio_service.dart';

import '../../music_library/domain/entities/track.dart';

MediaItem mediaItemFromTrack(Track track) {
  return MediaItem(
    id: track.id,
    title: track.title,
    artist: track.artist,
    album: track.album,
    duration: Duration(milliseconds: track.durationMs),
    artUri: null,
    extras: <String, dynamic>{
      'contentUri': track.contentUri,
      'mimeType': track.mimeType,
      'sizeBytes': track.sizeBytes,
      'dateAddedMs': track.dateAdded.millisecondsSinceEpoch,
      if (track.artworkAsset != null) 'artworkAsset': track.artworkAsset,
    },
  );
}

Track trackFromMediaItem(MediaItem item) {
  final extras = item.extras ?? const <String, dynamic>{};
  return Track(
    id: item.id,
    title: item.title,
    artist: item.artist ?? '',
    album: item.album,
    durationMs: item.duration?.inMilliseconds ?? 0,
    sizeBytes: (extras['sizeBytes'] as num?)?.toInt() ?? 0,
    dateAdded: DateTime.fromMillisecondsSinceEpoch(
      (extras['dateAddedMs'] as num?)?.toInt() ?? 0,
    ),
    mimeType: extras['mimeType'] as String?,
    contentUri: extras['contentUri'] as String? ?? item.id,
  );
}
