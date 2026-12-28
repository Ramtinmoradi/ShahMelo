import 'package:equatable/equatable.dart';
import 'package:melora/shared/domain/entities/track.dart';

class Album extends Equatable {
  const Album({
    required this.id,
    required this.title,
    required this.artist,
    required this.tracks,
    this.artworkContentUri,
  });

  final String id;
  final String title;
  final String artist;
  final List<Track> tracks;
  final String? artworkContentUri;

  int get trackCount => tracks.length;

  Duration get totalDuration => tracks.fold(
        Duration.zero,
        (total, track) => total + track.duration,
      );

  @override
  List<Object?> get props => [id, title, artist, tracks, artworkContentUri];
}

class Artist extends Equatable {
  const Artist({
    required this.id,
    required this.name,
    required this.albums,
    required this.tracks,
    this.artworkContentUri,
  });

  final String id;
  final String name;
  final List<Album> albums;
  final List<Track> tracks;
  final String? artworkContentUri;

  int get albumCount => albums.length;
  int get trackCount => tracks.length;

  @override
  List<Object?> get props => [id, name, albums, tracks, artworkContentUri];
}

class AudioFolder extends Equatable {
  const AudioFolder({
    required this.relativePath,
    required this.name,
    required this.tracks,
  });

  final String relativePath;
  final String name;
  final List<Track> tracks;

  int get trackCount => tracks.length;

  @override
  List<Object?> get props => [relativePath, name, tracks];
}
