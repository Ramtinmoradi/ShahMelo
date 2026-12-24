import 'package:flutter_test/flutter_test.dart';
import 'package:melora/features/music_library/domain/entities/track.dart';
import 'package:melora/features/playback/domain/audio_track_mapper.dart';

void main() {
  final track = Track(
    id: 'external:42',
    title: 'Local Song',
    artist: 'Local Artist',
    album: 'Local Album',
    albumId: '7',
    durationMs: 187000,
    sizeBytes: 123456,
    dateAdded: DateTime.fromMillisecondsSinceEpoch(1700000000000),
    mimeType: 'audio/mpeg',
    contentUri: 'content://media/external/audio/media/42',
  );

  test('maps a MediaStore track to a playable MediaItem', () {
    final item = mediaItemFromTrack(track);

    expect(item.id, track.id);
    expect(item.title, track.title);
    expect(item.artist, track.artist);
    expect(item.duration, const Duration(minutes: 3, seconds: 7));
    expect(item.artUri, isNull);
    expect(item.extras?['contentUri'], track.contentUri);
  });

  test('maps MediaItem metadata back to one Track entity', () {
    final restored = trackFromMediaItem(mediaItemFromTrack(track));

    expect(restored.id, track.id);
    expect(restored.title, track.title);
    expect(restored.artist, track.artist);
    expect(restored.album, track.album);
    expect(restored.durationMs, track.durationMs);
    expect(restored.sizeBytes, track.sizeBytes);
    expect(restored.dateAdded, track.dateAdded);
    expect(restored.mimeType, track.mimeType);
    expect(restored.contentUri, track.contentUri);
  });
}
