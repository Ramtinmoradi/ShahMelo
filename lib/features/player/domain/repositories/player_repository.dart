import 'package:shahmelo/features/player/domain/entities/repeat_mode_option.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

abstract interface class PlayerRepository {
  List<Track> get currentQueue;
  Track? get currentTrack;
  bool get shuffleEnabled;
  RepeatModeOption get repeatMode;

  Stream<List<Track>> get queueStream;
  Stream<Track?> get currentTrackStream;
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<bool> get playingStream;
  Stream<bool> get shuffleStream;
  Stream<RepeatModeOption> get repeatStream;
  Stream<String?> get errorStream;

  Future<void> playQueue(
    List<Track> tracks, {
    int initialIndex = 0,
    bool autoPlay = true,
  });
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> skipToNext();
  Future<void> skipToPrevious();
  Future<void> skipToIndex(int index);
  Future<void> addToQueue(Track track);
  Future<void> removeFromQueue(int index);
  Future<void> reorderQueue(int oldIndex, int newIndex);
  Future<void> clearQueue();
  Future<void> toggleShuffle();
  Future<void> cycleRepeatMode();
  void setStopAfterCurrentTrack(bool enabled);
}
