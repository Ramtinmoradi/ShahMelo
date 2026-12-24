import '../../domain/entities/track.dart';

enum MusicLibraryStatus {
  initial,
  permissionRequired,
  requestingPermission,
  permissionDenied,
  permanentlyDenied,
  scanning,
  success,
  empty,
  failure,
}

class MusicLibraryState {
  const MusicLibraryState({
    this.status = MusicLibraryStatus.initial,
    this.tracks = const [],
    this.message,
  });

  final MusicLibraryStatus status;
  final List<Track> tracks;
  final String? message;

  MusicLibraryState copyWith({
    MusicLibraryStatus? status,
    List<Track>? tracks,
    String? message,
  }) => MusicLibraryState(
    status: status ?? this.status,
    tracks: tracks ?? this.tracks,
    message: message ?? this.message,
  );
}
