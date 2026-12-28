import 'package:equatable/equatable.dart';
import 'package:shahmelo/shared/domain/entities/library_collections.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

class LibrarySnapshot extends Equatable {
  const LibrarySnapshot({
    required this.tracks,
    required this.albums,
    required this.artists,
    required this.folders,
  });

  final List<Track> tracks;
  final List<Album> albums;
  final List<Artist> artists;
  final List<AudioFolder> folders;

  @override
  List<Object?> get props => [tracks, albums, artists, folders];
}
