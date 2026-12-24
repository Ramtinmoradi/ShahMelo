import 'package:flutter_test/flutter_test.dart';

import 'package:melora/features/music_library/data/models/media_store_track_model.dart';
import 'package:melora/features/music_library/domain/entities/track.dart';

void main() {
  test('parses MediaStore metadata and builds stable volume-aware id', () {
    final track = MediaStoreTrackModel.fromMap({
      'mediaId': '42',
      'volumeName': 'external',
      'title': 'Song',
      'artist': '',
      'durationMs': 205000,
      'sizeBytes': 100,
      'dateAddedMs': 1000,
      'contentUri': 'content://media/external/audio/media/42',
    }).toEntity();

    expect(track.id, 'external:42');
    expect(track.title, 'Song');
    expect(track.artist, 'Unknown artist');
    expect(track.duration, '3:25');
    expect(track.dateAdded, DateTime.fromMillisecondsSinceEpoch(1000));
  });

  test('handles invalid and missing numeric values safely', () {
    final track = MediaStoreTrackModel.fromMap({
      'contentUri': 'content://track',
    }).toEntity();

    expect(track.durationMs, 0);
    expect(track.sizeBytes, 0);
    expect(track.contentUri, 'content://track');
  });

  test('Track duration uses minute and padded second format', () {
    final track = Track(
      id: 'id',
      title: 'Title',
      artist: 'Artist',
      durationMs: 65000,
      sizeBytes: 0,
      dateAdded: nullDate,
      contentUri: 'uri',
    );
    expect(track.duration, '1:05');
  });
}

final nullDate = DateTime.fromMillisecondsSinceEpoch(0);
