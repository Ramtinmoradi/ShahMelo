import 'package:audio_service/audio_service.dart';

import '../../music_library/domain/entities/track.dart';

abstract class PlaybackRepository {
  Stream<MediaItem?> get mediaItemStream;
  Stream<PlaybackState> get playbackStateStream;
  Stream<List<MediaItem>> get queueStream;
  Future<void> playTracks(List<Track> tracks, {int index = 0});
  Future<void> play();
  Future<void> pause();
  Future<void> skipToQueueItem(int index);
  Future<void> seek(Duration position);
  Future<void> removeQueueItemAt(int index);
  Future<void> moveQueueItem(int currentIndex, int newIndex);
  Future<void> setShuffleMode(AudioServiceShuffleMode mode);
  Future<void> setRepeatMode(AudioServiceRepeatMode mode);
}
