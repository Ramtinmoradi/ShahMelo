import 'package:flutter_test/flutter_test.dart';
import 'package:melora/core/platform/media_store_channel_contract.dart';
import 'package:melora/core/utils/duration_formatter.dart';
import 'package:melora/features/library/data/models/track_model.dart';
import 'package:melora/features/library/data/repositories/library_repository_impl.dart';
import 'package:melora/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:melora/shared/domain/entities/playlist_and_permission.dart';

void main() {
  group('TrackModel', () {
    test('normalizes missing artist and album metadata safely', () {
      final track = TrackModel.fromMediaStoreMap({
        'id': '101',
        'contentUri': 'content://media/external/audio/media/101',
        'title': '',
        'artist': '<unknown>',
        'album': '',
        'albumId': '0',
        'artistId': '0',
        'durationMs': 200000,
        'fileSize': 4096,
        'mimeType': 'audio/mpeg',
        'displayName': 'midnight_song.mp3',
        'relativePath': 'Music/Chill',
        'dateModifiedMs': 1700000000000,
        'trackNumber': 2,
      });

      expect(track.id, '101');
      expect(track.title, 'midnight_song');
      expect(track.artist, 'Unknown Artist');
      expect(track.album, 'Unknown Album');
      expect(track.duration, const Duration(milliseconds: 200000));
      expect(track.relativePath, 'Music/Chill');
      expect(
        track.artworkCacheKey,
        'album:meta:unknown album|unknown artist',
      );
    });

    test('shares artwork identity across tracks from the same album', () {
      final first = TrackModel.fromMediaStoreMap({
        'id': '201',
        'contentUri': 'content://media/external/audio/media/201',
        'title': 'First Track',
        'artist': 'Artist',
        'album': 'Shared Album',
        'albumId': '42',
      });
      final second = TrackModel.fromMediaStoreMap({
        'id': '202',
        'contentUri': 'content://media/external/audio/media/202',
        'title': 'Second Track',
        'artist': 'Artist',
        'album': 'Shared Album',
        'albumId': '42',
      });

      expect(first.artworkCacheKey, 'album:42');
      expect(second.artworkCacheKey, first.artworkCacheKey);
    });
  });

  group('Permission status mapping', () {
    test('maps every MediaStore channel status accurately', () {
      expect(
        LibraryRepositoryImpl.mapPermissionStatus(
          MediaStoreChannelContract.statusGranted,
        ),
        AudioPermissionStatus.granted,
      );
      expect(
        LibraryRepositoryImpl.mapPermissionStatus(
          MediaStoreChannelContract.statusDenied,
        ),
        AudioPermissionStatus.denied,
      );
      expect(
        LibraryRepositoryImpl.mapPermissionStatus(
          MediaStoreChannelContract.statusPermanentlyDenied,
        ),
        AudioPermissionStatus.permanentlyDenied,
      );
      expect(
        LibraryRepositoryImpl.mapPermissionStatus(
          MediaStoreChannelContract.statusNotDetermined,
        ),
        AudioPermissionStatus.notDetermined,
      );
    });
  });

  group('DurationFormatter', () {
    test('formats mm:ss and h:mm:ss cleanly', () {
      expect(DurationFormatter.format(const Duration(seconds: 200)), '03:20');
      expect(
        DurationFormatter.format(
          const Duration(hours: 1, minutes: 5, seconds: 9),
        ),
        '1:05:09',
      );
      expect(
        DurationFormatter.formatTotalLabel(const Duration(minutes: 64)),
        '1 hr 04 min',
      );
    });
  });

  group('Playlist validation', () {
    test('rejects empty name and empty track selection', () {
      expect(
        PlaylistBloc.validatePlaylistInput(name: '   ', selectedTrackCount: 2),
        isNotNull,
      );
      expect(
        PlaylistBloc.validatePlaylistInput(
          name: 'Late Night',
          selectedTrackCount: 0,
        ),
        isNotNull,
      );
      expect(
        PlaylistBloc.validatePlaylistInput(
          name: 'Late Night',
          selectedTrackCount: 1,
        ),
        isNull,
      );
    });
  });
}
