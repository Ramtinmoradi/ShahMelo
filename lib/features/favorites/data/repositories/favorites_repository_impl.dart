import 'package:drift/drift.dart';
import 'package:shahmelo/core/database/app_database.dart';
import 'package:shahmelo/features/favorites/domain/repositories/favorites_repository.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

class FavoritesRepositoryImpl implements FavoritesRepository {
  const FavoritesRepositoryImpl({required AppDatabase database})
    : _database = database;

  final AppDatabase _database;

  @override
  Future<Set<String>> getFavoriteIds() async {
    final rows = await _database
        .customSelect(
          'SELECT track_id FROM favorites ORDER BY added_at_ms DESC',
        )
        .get();
    return rows.map((row) => row.read<String>('track_id')).toSet();
  }

  @override
  Future<Set<String>> toggleFavorite(Track track) async {
    await _database.transaction(() async {
      final deleted = await _database.customUpdate(
        'DELETE FROM favorites WHERE track_id = ?',
        variables: [Variable.withString(track.id)],
      );
      if (deleted == 0) {
        await _database.customInsert(
          '''
          INSERT INTO favorites (
            track_id, added_at_ms, title_snapshot, artist_snapshot,
            duration_ms_snapshot, content_uri_snapshot
          ) VALUES (?, ?, ?, ?, ?, ?)
          ''',
          variables: [
            Variable.withString(track.id),
            Variable.withInt(DateTime.now().millisecondsSinceEpoch),
            Variable.withString(track.title),
            Variable.withString(track.artist),
            Variable.withInt(track.duration.inMilliseconds),
            Variable.withString(track.contentUri),
          ],
        );
      }
    });
    return getFavoriteIds();
  }
}
