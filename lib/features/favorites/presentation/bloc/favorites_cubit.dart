import 'package:bloc/bloc.dart';
import 'package:drift/drift.dart';
import 'package:equatable/equatable.dart';
import 'package:melora/core/database/app_database.dart';
import 'package:melora/shared/domain/entities/track.dart';

class FavoritesState extends Equatable {
  const FavoritesState({this.favoriteIds = const {}});

  final Set<String> favoriteIds;

  bool isFavorite(String trackId) => favoriteIds.contains(trackId);

  @override
  List<Object?> get props => [favoriteIds];
}

class FavoritesCubit extends Cubit<FavoritesState> {
  FavoritesCubit({required AppDatabase database})
      : _database = database,
        super(const FavoritesState());

  final AppDatabase _database;

  Future<void> loadFavorites() async {
    final rows = await _database.customSelect(
      'SELECT track_id FROM favorites ORDER BY added_at_ms DESC',
    ).get();
    emit(
      FavoritesState(
        favoriteIds: rows.map((r) => r.read<String>('track_id')).toSet(),
      ),
    );
  }

  Future<void> toggleFavorite(Track track) async {
    final next = Set<String>.from(state.favoriteIds);
    if (next.contains(track.id)) {
      await _database.customUpdate(
        'DELETE FROM favorites WHERE track_id = ?',
        variables: [Variable.withString(track.id)],
      );
      next.remove(track.id);
    } else {
      await _database.customInsert(
        '''
        INSERT OR REPLACE INTO favorites (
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
      next.add(track.id);
    }
    emit(FavoritesState(favoriteIds: next));
  }
}
