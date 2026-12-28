import 'package:shahmelo/features/player/domain/repositories/player_repository.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

class PlayQueueUseCase {
  const PlayQueueUseCase(this._repository);

  final PlayerRepository _repository;

  Future<void> call(
    List<Track> tracks, {
    int initialIndex = 0,
    bool autoPlay = true,
  }) {
    return _repository.playQueue(
      tracks,
      initialIndex: initialIndex,
      autoPlay: autoPlay,
    );
  }
}

class PlayTrackUseCase {
  const PlayTrackUseCase(this._repository);

  final PlayerRepository _repository;

  Future<void> call(Track track, {List<Track>? contextQueue}) {
    final queue = contextQueue != null && contextQueue.isNotEmpty
        ? contextQueue
        : <Track>[track];
    final index = queue.indexWhere((t) => t.id == track.id);
    return _repository.playQueue(
      queue,
      initialIndex: index >= 0 ? index : 0,
      autoPlay: true,
    );
  }
}
