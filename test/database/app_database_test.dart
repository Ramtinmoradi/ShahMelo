import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shahmelo/core/database/app_database.dart';
import 'package:shahmelo/features/playlists/data/datasources/playlist_local_datasource.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

Track _track(String id, String title) => Track(
  id: id,
  contentUri: 'content://media/external/audio/media/$id',
  title: title,
  artist: 'Artist $id',
  album: 'Album $id',
  albumId: id,
  artistId: id,
  duration: const Duration(minutes: 3),
  fileSize: 1024,
  mimeType: 'audio/mpeg',
  displayName: '$title.mp3',
  relativePath: 'Music',
  dateModifiedMs: 1700000000000,
);

void main() {
  late AppDatabase db;
  late PlaylistLocalDataSource dataSource;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dataSource = PlaylistLocalDataSource(database: db);
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'creates playlist, persists track order, reorders, and deletes cleanly',
    () async {
      final id = await dataSource.createPlaylist(
        name: 'Evening Drive',
        tracks: [_track('1', 'Track One'), _track('2', 'Track Two')],
      );

      var all = await dataSource.fetchAllPlaylists();
      expect(all.length, 1);
      expect(all.first.trackRefs.map((e) => e.trackId).toList(), ['1', '2']);

      await dataSource.reorderTracks(
        playlistId: id,
        orderedTrackIds: ['2', '1'],
      );
      all = await dataSource.fetchAllPlaylists();
      expect(all.first.trackRefs.map((e) => e.trackId).toList(), ['2', '1']);

      await dataSource.renamePlaylist(playlistId: id, name: 'Night Drive');
      all = await dataSource.fetchAllPlaylists();
      expect(all.first.name, 'Night Drive');

      await dataSource.deletePlaylist(id);
      all = await dataSource.fetchAllPlaylists();
      expect(all, isEmpty);
    },
  );
}
