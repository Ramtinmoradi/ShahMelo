import 'package:equatable/equatable.dart';

enum AudioPermissionStatus {
  granted,
  notDetermined,
  denied,
  permanentlyDenied,
}

class PlaylistTrackRef extends Equatable {
  const PlaylistTrackRef({
    required this.trackId,
    required this.position,
    required this.titleSnapshot,
    required this.artistSnapshot,
    required this.durationMsSnapshot,
    required this.contentUriSnapshot,
  });

  final String trackId;
  final int position;
  final String titleSnapshot;
  final String artistSnapshot;
  final int durationMsSnapshot;
  final String contentUriSnapshot;

  @override
  List<Object?> get props => [
        trackId,
        position,
        titleSnapshot,
        artistSnapshot,
        durationMsSnapshot,
        contentUriSnapshot,
      ];
}

class Playlist extends Equatable {
  const Playlist({
    required this.id,
    required this.name,
    required this.createdAtMs,
    required this.updatedAtMs,
    required this.trackRefs,
  });

  final int id;
  final String name;
  final int createdAtMs;
  final int updatedAtMs;
  final List<PlaylistTrackRef> trackRefs;

  int get trackCount => trackRefs.length;

  Duration get totalDuration => Duration(
        milliseconds: trackRefs.fold<int>(
          0,
          (sum, ref) => sum + ref.durationMsSnapshot,
        ),
      );

  @override
  List<Object?> get props => [id, name, createdAtMs, updatedAtMs, trackRefs];
}
