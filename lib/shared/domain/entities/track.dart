import 'package:equatable/equatable.dart';

class Track extends Equatable {
  const Track({
    required this.id,
    required this.contentUri,
    required this.title,
    required this.artist,
    required this.album,
    required this.albumId,
    required this.artistId,
    required this.duration,
    required this.fileSize,
    required this.mimeType,
    required this.displayName,
    required this.relativePath,
    required this.dateModifiedMs,
    this.trackNumber = 0,
    this.artworkUri,
    this.isAvailable = true,
  });

  final String id;
  final String contentUri;
  final String title;
  final String artist;
  final String album;
  final String albumId;
  final String artistId;
  final Duration duration;
  final int fileSize;
  final String mimeType;
  final String displayName;
  final String relativePath;
  final int dateModifiedMs;
  final int trackNumber;
  final String? artworkUri;
  final bool isAvailable;

  String get artworkCacheKey {
    if (!isAvailable) return 'track:$id';
    final uri = artworkUri?.trim();
    if (uri != null && uri.isNotEmpty) {
      return 'artwork:$uri|${album.toLowerCase()}|${artist.toLowerCase()}';
    }
    return 'track:$contentUri:$dateModifiedMs:$fileSize';
  }

  Track copyWith({bool? isAvailable}) {
    return Track(
      id: id,
      contentUri: contentUri,
      title: title,
      artist: artist,
      album: album,
      albumId: albumId,
      artistId: artistId,
      duration: duration,
      fileSize: fileSize,
      mimeType: mimeType,
      displayName: displayName,
      relativePath: relativePath,
      dateModifiedMs: dateModifiedMs,
      trackNumber: trackNumber,
      artworkUri: artworkUri,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  List<Object?> get props => [
    id,
    contentUri,
    title,
    artist,
    album,
    albumId,
    artistId,
    duration,
    fileSize,
    mimeType,
    displayName,
    relativePath,
    dateModifiedMs,
    trackNumber,
    artworkUri,
    isAvailable,
  ];
}
