import 'package:drift/drift.dart';

class Playlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 120)();
  IntColumn get createdAtMs => integer()();
  IntColumn get updatedAtMs => integer()();
}

class PlaylistTracks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get playlistId => integer().references(Playlists, #id, onDelete: KeyAction.cascade)();
  TextColumn get trackId => text()();
  IntColumn get position => integer()();
  TextColumn get titleSnapshot => text()();
  TextColumn get artistSnapshot => text()();
  IntColumn get durationMsSnapshot => integer()();
  TextColumn get contentUriSnapshot => text()();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
        {playlistId, trackId},
      ];
}

class Favorites extends Table {
  TextColumn get trackId => text()();
  IntColumn get addedAtMs => integer()();
  TextColumn get titleSnapshot => text()();
  TextColumn get artistSnapshot => text()();
  IntColumn get durationMsSnapshot => integer()();
  TextColumn get contentUriSnapshot => text()();

  @override
  Set<Column<Object>> get primaryKey => {trackId};
}

class RecentlyPlayed extends Table {
  TextColumn get trackId => text()();
  IntColumn get playedAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => {trackId};
}

class AppSettings extends Table {
  TextColumn get settingKey => text()();
  TextColumn get settingValue => text()();

  @override
  Set<Column<Object>> get primaryKey => {settingKey};
}
