import 'package:equatable/equatable.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

class Album extends Equatable {
  const Album({
    required this.id,
    required this.title,
    required this.artist,
    required this.tracks,
    this.artworkContentUri,
    this.artworkUri,
  });

  final String id;
  final String title;
  final String artist;
  final List<Track> tracks;
  final String? artworkContentUri;
  final String? artworkUri;

  String get artworkCacheKey {
    final uri = artworkUri?.trim();
    if (uri != null && uri.isNotEmpty) {
      return 'artwork:$uri|${title.toLowerCase()}|${artist.toLowerCase()}';
    }
    return 'album-track:${artworkContentUri ?? id}';
  }

  int get trackCount => tracks.length;

  Duration get totalDuration =>
      tracks.fold(Duration.zero, (total, track) => total + track.duration);

  @override
  List<Object?> get props => [
    id,
    title,
    artist,
    tracks,
    artworkContentUri,
    artworkUri,
  ];
}

class Artist extends Equatable {
  const Artist({
    required this.id,
    required this.name,
    required this.albums,
    required this.tracks,
    this.artworkContentUri,
    this.artworkUri,
  });

  final String id;
  final String name;
  final List<Album> albums;
  final List<Track> tracks;
  final String? artworkContentUri;
  final String? artworkUri;

  String get artworkCacheKey {
    final uri = artworkUri?.trim();
    if (uri != null && uri.isNotEmpty) {
      return 'artist-art:$uri|${name.toLowerCase()}';
    }
    return 'artist-track:${artworkContentUri ?? id}';
  }

  int get albumCount => albums.length;
  int get trackCount => tracks.length;

  @override
  List<Object?> get props => [
    id,
    name,
    albums,
    tracks,
    artworkContentUri,
    artworkUri,
  ];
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
