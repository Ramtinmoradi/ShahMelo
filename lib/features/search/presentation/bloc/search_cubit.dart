import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shahmelo/shared/domain/entities/library_collections.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

class SearchState extends Equatable {
  const SearchState({
    this.query = '',
    this.tracks = const [],
    this.albums = const [],
    this.artists = const [],
  });

  final String query;
  final List<Track> tracks;
  final List<Album> albums;
  final List<Artist> artists;

  bool get hasQuery => query.trim().isNotEmpty;
  bool get hasResults =>
      tracks.isNotEmpty || albums.isNotEmpty || artists.isNotEmpty;

  @override
  List<Object?> get props => [query, tracks, albums, artists];
}

class SearchCubit extends Cubit<SearchState> {
  SearchCubit() : super(const SearchState());

  void search({
    required String query,
    required List<Track> allTracks,
    required List<Album> allAlbums,
    required List<Artist> allArtists,
  }) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      emit(const SearchState());
      return;
    }

    final matchedTracks = allTracks
        .where(
          (t) =>
              t.title.toLowerCase().contains(normalized) ||
              t.artist.toLowerCase().contains(normalized) ||
              t.album.toLowerCase().contains(normalized),
        )
        .toList(growable: false);

    final matchedAlbums = allAlbums
        .where(
          (a) =>
              a.title.toLowerCase().contains(normalized) ||
              a.artist.toLowerCase().contains(normalized),
        )
        .toList(growable: false);

    final matchedArtists = allArtists
        .where((a) => a.name.toLowerCase().contains(normalized))
        .toList(growable: false);

    emit(
      SearchState(
        query: query,
        tracks: matchedTracks,
        albums: matchedAlbums,
        artists: matchedArtists,
      ),
    );
  }

  void clear() => emit(const SearchState());
}
