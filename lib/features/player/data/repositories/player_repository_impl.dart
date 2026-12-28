import 'package:shahmelo/features/player/data/services/shahmelo_audio_handler.dart';
import 'package:shahmelo/features/player/domain/entities/repeat_mode_option.dart';
import 'package:shahmelo/features/player/domain/repositories/player_repository.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

class PlayerRepositoryImpl implements PlayerRepository {
  const PlayerRepositoryImpl({required ShahmeloAudioHandler audioHandler})
    : _handler = audioHandler;

  final ShahmeloAudioHandler _handler;

  @override
  List<Track> get currentQueue => _handler.currentQueue;

  @override
  Track? get currentTrack => _handler.currentTrack;

  @override
  bool get shuffleEnabled => _handler.shuffleEnabled;

  @override
  RepeatModeOption get repeatMode => _handler.repeatMode;

  @override
  Stream<List<Track>> get queueStream => _handler.queueTracksStream;

  @override
  Stream<Track?> get currentTrackStream => _handler.currentTrackStream;

  @override
  Stream<Duration> get positionStream => _handler.positionStream;

  @override
  Stream<Duration?> get durationStream => _handler.durationStream;

  @override
  Stream<bool> get playingStream => _handler.playingStream;

  @override
  Stream<bool> get shuffleStream => _handler.shuffleStream;

  @override
  Stream<RepeatModeOption> get repeatStream => _handler.repeatStream;

  @override
  Stream<String?> get errorStream => _handler.errorStream;

  @override
  Future<void> playQueue(
    List<Track> tracks, {
    int initialIndex = 0,
    bool autoPlay = true,
  }) => _handler.setQueueAndPlay(
    tracks,
    initialIndex: initialIndex,
    autoPlay: autoPlay,
  );

  @override
  Future<void> play() => _handler.play();

  @override
  Future<void> pause() => _handler.pause();

  @override
  Future<void> stop() => _handler.stop();

  @override
  Future<void> seek(Duration position) => _handler.seek(position);

  @override
  Future<void> skipToNext() => _handler.skipToNext();

  @override
  Future<void> skipToPrevious() => _handler.skipToPrevious();

  @override
  Future<void> skipToIndex(int index) => _handler.skipToQueueIndex(index);

  @override
  Future<void> addToQueue(Track track) => _handler.addTrackToQueue(track);

  @override
  Future<void> removeFromQueue(int index) => _handler.removeTrackAt(index);

  @override
  Future<void> reorderQueue(int oldIndex, int newIndex) =>
      _handler.reorderQueue(oldIndex, newIndex);

  @override
  Future<void> clearQueue() => _handler.clearQueue();

  @override
  Future<void> toggleShuffle() => _handler.toggleShuffle();

  @override
  Future<void> cycleRepeatMode() => _handler.cycleRepeatMode();

  @override
  void setStopAfterCurrentTrack(bool enabled) =>
      _handler.setStopAfterCurrentTrack(enabled);
}
