import 'package:flutter_test/flutter_test.dart';
import 'package:shahmelo/core/platform/media_store_channel_contract.dart';
import 'package:shahmelo/core/utils/duration_formatter.dart';
import 'package:shahmelo/features/library/data/datasources/media_store_datasource.dart';
import 'package:shahmelo/features/library/data/models/track_model.dart';
import 'package:shahmelo/features/library/data/repositories/library_repository_impl.dart';
import 'package:shahmelo/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:shahmelo/shared/domain/entities/playlist_and_permission.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

class _FakeMediaStoreDataSource extends Fake implements MediaStoreDataSource {}

Track _track({
  required String id,
  required String title,
  required String artist,
  required String album,
  required String albumId,
  required String artistId,
}) {
  return Track(
    id: id,
    contentUri: 'content://media/external/audio/media/$id',
    title: title,
    artist: artist,
    album: album,
    albumId: albumId,
    artistId: artistId,
    duration: const Duration(minutes: 3),
    fileSize: 1024,
    mimeType: 'audio/mpeg',
    displayName: '$title.mp3',
    relativePath: 'Music',
    dateModifiedMs: 1700000000000,
  );
}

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
        'track:content://media/external/audio/media/101:1700000000000:4096',
      );
    });

    test(
      'keeps embedded artwork cache isolated per track in the same album',
      () {
        final first = TrackModel.fromMediaStoreMap({
          'id': '201',
          'contentUri': 'content://media/external/audio/media/201',
          'title': 'First Track',
          'artist': 'Artist',
          'album': 'Shared Album',
          'albumId': '42',
          'artworkUri': 'content://media/external/audio/albumart/42',
        });
        final second = TrackModel.fromMediaStoreMap({
          'id': '202',
          'contentUri': 'content://media/external/audio/media/202',
          'title': 'Second Track',
          'artist': 'Artist',
          'album': 'Shared Album',
          'albumId': '42',
          'artworkUri': 'content://media/external/audio/albumart/42',
        });

        expect(first.artworkCacheKey, isNot(second.artworkCacheKey));
        expect(first.artworkCacheKey, contains('/201'));
        expect(second.artworkCacheKey, contains('/202'));
      },
    );

    test(
      'does not share artwork cache across tracks with conflicting album ids',
      () {
        final first = TrackModel.fromMediaStoreMap({
          'id': '301',
          'contentUri': 'content://media/external/audio/media/301',
          'title': 'First Track',
          'artist': 'Artist A',
          'album': 'Album A',
          'albumId': '42',
          'artworkUri': 'content://media/external/audio/albumart/42',
        });
        final second = TrackModel.fromMediaStoreMap({
          'id': '302',
          'contentUri': 'content://media/external/audio/media/302',
          'title': 'Second Track',
          'artist': 'Artist B',
          'album': 'Album B',
          'albumId': '42',
          'artworkUri': 'content://media/external/audio/albumart/42',
        });

        expect(first.artworkCacheKey, isNot(second.artworkCacheKey));
        expect(first.artworkCacheKey, contains('/301'));
        expect(second.artworkCacheKey, contains('/302'));
      },
    );
  });

  group('Library collection grouping', () {
    test('keeps albums with colliding MediaStore ids separate', () {
      final repository = LibraryRepositoryImpl(
        dataSource: _FakeMediaStoreDataSource(),
      );
      final albums = repository.groupAlbums([
        _track(
          id: '11',
          title: 'Track A',
          artist: 'Artist A',
          album: 'Album A',
          albumId: '42',
          artistId: '1',
        ),
        _track(
          id: '12',
          title: 'Track B',
          artist: 'Artist B',
          album: 'Album B',
          albumId: '42',
          artistId: '2',
        ),
      ]);

      expect(albums, hasLength(2));
      expect(albums.map((album) => album.title).toSet(), {
        'Album A',
        'Album B',
      });
      expect(albums.map((album) => album.id).toSet(), hasLength(2));
    });

    test('groups artist albums in one pass without mixing artists', () {
      final repository = LibraryRepositoryImpl(
        dataSource: _FakeMediaStoreDataSource(),
      );
      final tracks = [
        _track(
          id: '1',
          title: 'First Track',
          artist: 'Artist A',
          album: 'Album One',
          albumId: '10',
          artistId: '1',
        ),
        _track(
          id: '2',
          title: 'Second Track',
          artist: 'Artist A',
          album: 'Album One',
          albumId: '10',
          artistId: '1',
        ),
        _track(
          id: '3',
          title: 'Third Track',
          artist: 'Artist A',
          album: 'Album Two',
          albumId: '20',
          artistId: '1',
        ),
        _track(
          id: '4',
          title: 'Another Artist Track',
          artist: 'Artist B',
          album: 'Album One',
          albumId: '10',
          artistId: '2',
        ),
      ];

      final artists = repository.groupArtists(tracks);

      expect(artists.map((artist) => artist.name), ['Artist A', 'Artist B']);
      expect(artists[0].albumCount, 2);
      expect(artists[0].albums.map((album) => album.trackCount), [2, 1]);
      expect(
        artists[0].albums.first.tracks.map((track) => track.artist).toSet(),
        {'Artist A'},
      );
      expect(artists[1].albumCount, 1);
      expect(artists[1].albums.single.trackCount, 1);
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
