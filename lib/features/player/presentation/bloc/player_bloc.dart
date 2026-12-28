import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shahmelo/features/player/domain/entities/repeat_mode_option.dart';
import 'package:shahmelo/features/player/domain/repositories/player_repository.dart';
import 'package:shahmelo/features/player/domain/usecases/player_usecases.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

sealed class PlayerEvent extends Equatable {
  const PlayerEvent();

  @override
  List<Object?> get props => [];
}

final class PlayerPlayTrackRequested extends PlayerEvent {
  const PlayerPlayTrackRequested(this.track, {this.queue});

  final Track track;
  final List<Track>? queue;

  @override
  List<Object?> get props => [track, queue];
}

final class PlayerPlayQueueRequested extends PlayerEvent {
  const PlayerPlayQueueRequested(
    this.tracks, {
    this.initialIndex = 0,
    this.shuffle = false,
  });

  final List<Track> tracks;
  final int initialIndex;
  final bool shuffle;

  @override
  List<Object?> get props => [tracks, initialIndex, shuffle];
}

final class PlayerTogglePlayPauseRequested extends PlayerEvent {
  const PlayerTogglePlayPauseRequested();
}

final class PlayerSeekRequested extends PlayerEvent {
  const PlayerSeekRequested(this.position);

  final Duration position;

  @override
  List<Object?> get props => [position];
}

final class PlayerSkipNextRequested extends PlayerEvent {
  const PlayerSkipNextRequested();
}

final class PlayerSkipPreviousRequested extends PlayerEvent {
  const PlayerSkipPreviousRequested();
}

final class PlayerSkipToIndexRequested extends PlayerEvent {
  const PlayerSkipToIndexRequested(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

final class PlayerAddToQueueRequested extends PlayerEvent {
  const PlayerAddToQueueRequested(this.track);

  final Track track;

  @override
  List<Object?> get props => [track];
}

final class PlayerRemoveFromQueueRequested extends PlayerEvent {
  const PlayerRemoveFromQueueRequested(this.index);

  final int index;

  @override
  List<Object?> get props => [index];
}

final class PlayerReorderQueueRequested extends PlayerEvent {
  const PlayerReorderQueueRequested(this.oldIndex, this.newIndex);

  final int oldIndex;
  final int newIndex;

  @override
  List<Object?> get props => [oldIndex, newIndex];
}

final class PlayerClearQueueRequested extends PlayerEvent {
  const PlayerClearQueueRequested();
}

final class PlayerToggleShuffleRequested extends PlayerEvent {
  const PlayerToggleShuffleRequested();
}

final class PlayerCycleRepeatRequested extends PlayerEvent {
  const PlayerCycleRepeatRequested();
}

final class PlayerClearErrorRequested extends PlayerEvent {
  const PlayerClearErrorRequested();
}

final class _PlayerQueueUpdated extends PlayerEvent {
  const _PlayerQueueUpdated(this.queue);
  final List<Track> queue;
  @override
  List<Object?> get props => [queue];
}

final class _PlayerTrackUpdated extends PlayerEvent {
  const _PlayerTrackUpdated(this.track);
  final Track? track;
  @override
  List<Object?> get props => [track];
}

final class _PlayerPlayingUpdated extends PlayerEvent {
  const _PlayerPlayingUpdated(this.isPlaying);
  final bool isPlaying;
  @override
  List<Object?> get props => [isPlaying];
}

final class _PlayerPositionUpdated extends PlayerEvent {
  const _PlayerPositionUpdated(this.position);
  final Duration position;
  @override
  List<Object?> get props => [position];
}

final class _PlayerDurationUpdated extends PlayerEvent {
  const _PlayerDurationUpdated(this.duration);
  final Duration? duration;
  @override
  List<Object?> get props => [duration];
}

final class _PlayerShuffleUpdated extends PlayerEvent {
  const _PlayerShuffleUpdated(this.enabled);
  final bool enabled;
  @override
  List<Object?> get props => [enabled];
}

final class _PlayerRepeatUpdated extends PlayerEvent {
  const _PlayerRepeatUpdated(this.mode);
  final RepeatModeOption mode;
  @override
  List<Object?> get props => [mode];
}

final class _PlayerErrorUpdated extends PlayerEvent {
  const _PlayerErrorUpdated(this.errorMessage);
  final String? errorMessage;
  @override
  List<Object?> get props => [errorMessage];
}

class PlayerState extends Equatable {
  const PlayerState({
    this.queue = const [],
    this.currentTrack,
    this.isPlaying = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.shuffleEnabled = false,
    this.repeatMode = RepeatModeOption.off,
    this.errorMessage,
  });

  final List<Track> queue;
  final Track? currentTrack;
  final bool isPlaying;
  final Duration position;
  final Duration duration;
  final bool shuffleEnabled;
  final RepeatModeOption repeatMode;
  final String? errorMessage;

  bool get hasActiveTrack => currentTrack != null;

  double get progressFraction {
    final totalMs = duration.inMilliseconds;
    if (totalMs <= 0) return 0;
    return (position.inMilliseconds / totalMs).clamp(0.0, 1.0);
  }

  PlayerState copyWith({
    List<Track>? queue,
    Track? currentTrack,
    bool clearCurrentTrack = false,
    bool? isPlaying,
    Duration? position,
    Duration? duration,
    bool? shuffleEnabled,
    RepeatModeOption? repeatMode,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PlayerState(
      queue: queue ?? this.queue,
      currentTrack: clearCurrentTrack
          ? null
          : (currentTrack ?? this.currentTrack),
      isPlaying: isPlaying ?? this.isPlaying,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      shuffleEnabled: shuffleEnabled ?? this.shuffleEnabled,
      repeatMode: repeatMode ?? this.repeatMode,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    queue,
    currentTrack,
    isPlaying,
    position,
    duration,
    shuffleEnabled,
    repeatMode,
    errorMessage,
  ];
}

class PlayerBloc extends Bloc<PlayerEvent, PlayerState> {
  PlayerBloc({
    required PlayerRepository repository,
    required PlayTrackUseCase playTrack,
    required PlayQueueUseCase playQueue,
    void Function(String trackId)? onTrackStarted,
  }) : _repository = repository,
       _playTrack = playTrack,
       _playQueue = playQueue,
       _onTrackStarted = onTrackStarted,
       super(
         PlayerState(
           queue: repository.currentQueue,
           currentTrack: repository.currentTrack,
           shuffleEnabled: repository.shuffleEnabled,
           repeatMode: repository.repeatMode,
         ),
       ) {
    on<PlayerPlayTrackRequested>(_onPlayTrack);
    on<PlayerPlayQueueRequested>(_onPlayQueue);
    on<PlayerTogglePlayPauseRequested>(_onTogglePlayPause);
    on<PlayerSeekRequested>((e, _) => _repository.seek(e.position));
    on<PlayerSkipNextRequested>((_, __) => _repository.skipToNext());
    on<PlayerSkipPreviousRequested>((_, __) => _repository.skipToPrevious());
    on<PlayerSkipToIndexRequested>((e, _) => _repository.skipToIndex(e.index));
    on<PlayerAddToQueueRequested>((e, _) => _repository.addToQueue(e.track));
    on<PlayerRemoveFromQueueRequested>(
      (e, _) => _repository.removeFromQueue(e.index),
    );
    on<PlayerReorderQueueRequested>(
      (e, _) => _repository.reorderQueue(e.oldIndex, e.newIndex),
    );
    on<PlayerClearQueueRequested>((_, __) => _repository.clearQueue());
    on<PlayerToggleShuffleRequested>((_, __) => _repository.toggleShuffle());
    on<PlayerCycleRepeatRequested>((_, __) => _repository.cycleRepeatMode());
    on<PlayerClearErrorRequested>(
      (_, emit) => emit(state.copyWith(clearError: true)),
    );

    on<_PlayerQueueUpdated>((e, emit) => emit(state.copyWith(queue: e.queue)));
    on<_PlayerTrackUpdated>((e, emit) {
      if (e.track != null) {
        _onTrackStarted?.call(e.track!.id);
        emit(
          state.copyWith(
            currentTrack: e.track,
            duration: e.track!.duration,
            clearError: true,
          ),
        );
      } else {
        emit(
          state.copyWith(
            clearCurrentTrack: true,
            position: Duration.zero,
            duration: Duration.zero,
          ),
        );
      }
    });
    on<_PlayerPlayingUpdated>(
      (e, emit) => emit(state.copyWith(isPlaying: e.isPlaying)),
    );
    on<_PlayerPositionUpdated>(
      (e, emit) => emit(state.copyWith(position: e.position)),
    );
    on<_PlayerDurationUpdated>((e, emit) {
      if (e.duration != null) {
        emit(state.copyWith(duration: e.duration));
      }
    });
    on<_PlayerShuffleUpdated>(
      (e, emit) => emit(state.copyWith(shuffleEnabled: e.enabled)),
    );
    on<_PlayerRepeatUpdated>(
      (e, emit) => emit(state.copyWith(repeatMode: e.mode)),
    );
    on<_PlayerErrorUpdated>(
      (e, emit) => emit(
        state.copyWith(
          errorMessage: e.errorMessage,
          clearError: e.errorMessage == null,
        ),
      ),
    );

    _subscriptions.addAll([
      _repository.queueStream.listen((q) => add(_PlayerQueueUpdated(q))),
      _repository.currentTrackStream.listen((t) => add(_PlayerTrackUpdated(t))),
      _repository.playingStream.listen((p) => add(_PlayerPlayingUpdated(p))),
      _repository.positionStream.listen(
        (pos) => add(_PlayerPositionUpdated(pos)),
      ),
      _repository.durationStream.listen(
        (dur) => add(_PlayerDurationUpdated(dur)),
      ),
      _repository.shuffleStream.listen((s) => add(_PlayerShuffleUpdated(s))),
      _repository.repeatStream.listen((r) => add(_PlayerRepeatUpdated(r))),
      _repository.errorStream.listen((err) => add(_PlayerErrorUpdated(err))),
    ]);
  }

  final PlayerRepository _repository;
  final PlayTrackUseCase _playTrack;
  final PlayQueueUseCase _playQueue;
  final void Function(String trackId)? _onTrackStarted;
  final List<StreamSubscription<Object?>> _subscriptions = [];

  Future<void> _onPlayTrack(
    PlayerPlayTrackRequested event,
    Emitter<PlayerState> emit,
  ) async {
    await _playTrack(event.track, contextQueue: event.queue);
  }

  Future<void> _onPlayQueue(
    PlayerPlayQueueRequested event,
    Emitter<PlayerState> emit,
  ) async {
    if (event.tracks.isEmpty) return;
    if (event.shuffle && !_repository.shuffleEnabled) {
      await _repository.toggleShuffle();
    }
    await _playQueue(event.tracks, initialIndex: event.initialIndex);
  }

  Future<void> _onTogglePlayPause(
    PlayerTogglePlayPauseRequested event,
    Emitter<PlayerState> emit,
  ) async {
    if (state.isPlaying) {
      await _repository.pause();
    } else if (state.hasActiveTrack) {
      await _repository.play();
    }
  }

  @override
  Future<void> close() async {
    for (final sub in _subscriptions) {
      await sub.cancel();
    }
    return super.close();
  }
}
