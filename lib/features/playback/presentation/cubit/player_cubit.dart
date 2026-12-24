import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/playback_repository.dart';

class PlayerCubit extends Cubit<PlayerState> {
  PlayerCubit(this.repository) : super(const PlayerState()) {
    _mediaSubscription = repository.mediaItemStream.listen(
      (item) => emit(state.copyWith(mediaItem: item)),
    );
    _playbackSubscription = repository.playbackStateStream.listen(
      (playback) => emit(state.copyWith(playbackState: playback)),
    );
    _queueSubscription = repository.queueStream.listen(
      (items) => emit(state.copyWith(queue: items)),
    );
  }

  final PlaybackRepository repository;
  StreamSubscription<MediaItem?>? _mediaSubscription;
  StreamSubscription<PlaybackState>? _playbackSubscription;
  StreamSubscription<List<MediaItem>>? _queueSubscription;

  Future<void> play() => repository.play();

  Future<void> pause() => repository.pause();

  Future<void> select(int index) => repository.skipToQueueItem(index);

  Future<void> seek(Duration position) => repository.seek(position);

  Future<void> remove(int index) => repository.removeQueueItemAt(index);

  Future<void> move(int currentIndex, int newIndex) =>
      repository.moveQueueItem(currentIndex, newIndex);

  Future<void> setShuffle(AudioServiceShuffleMode mode) =>
      repository.setShuffleMode(mode);

  Future<void> setRepeat(AudioServiceRepeatMode mode) =>
      repository.setRepeatMode(mode);

  @override
  Future<void> close() async {
    await _mediaSubscription?.cancel();
    await _playbackSubscription?.cancel();
    await _queueSubscription?.cancel();
    return super.close();
  }
}

class PlayerState {
  const PlayerState({
    this.mediaItem,
    this.playbackState,
    this.queue = const [],
  });

  final MediaItem? mediaItem;
  final PlaybackState? playbackState;
  final List<MediaItem> queue;

  bool get isPlaying => playbackState?.playing ?? false;

  PlayerState copyWith({
    MediaItem? mediaItem,
    PlaybackState? playbackState,
    List<MediaItem>? queue,
  }) => PlayerState(
    mediaItem: mediaItem ?? this.mediaItem,
    playbackState: playbackState ?? this.playbackState,
    queue: queue ?? this.queue,
  );
}
