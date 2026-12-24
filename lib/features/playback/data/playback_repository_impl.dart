import 'package:audio_service/audio_service.dart';

import '../../music_library/domain/entities/track.dart';
import '../domain/audio_track_mapper.dart';
import '../domain/playback_repository.dart';
import 'audio_player_handler.dart';

class PlaybackRepositoryImpl implements PlaybackRepository {
  PlaybackRepositoryImpl(this.handler);

  final MeloraAudioHandler handler;

  @override
  Stream<MediaItem?> get mediaItemStream => handler.mediaItem;

  @override
  Stream<PlaybackState> get playbackStateStream => handler.playbackState;

  @override
  Stream<List<MediaItem>> get queueStream => handler.queue;

  @override
  Future<void> playTracks(List<Track> tracks, {int index = 0}) async {
    final items = tracks.map(mediaItemFromTrack).toList(growable: false);
    await handler.setQueueItems(items);
    await handler.skipToQueueItem(index);
    await handler.play();
  }

  @override
  Future<void> play() => handler.play();

  @override
  Future<void> pause() => handler.pause();

  @override
  Future<void> skipToQueueItem(int index) => handler.skipToQueueItem(index);

  @override
  Future<void> seek(Duration position) => handler.seek(position);

  @override
  Future<void> removeQueueItemAt(int index) => handler.removeQueueItemAt(index);

  @override
  Future<void> moveQueueItem(int currentIndex, int newIndex) =>
      handler.moveQueueItem(currentIndex, newIndex);

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode mode) =>
      handler.setShuffleMode(mode);

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode mode) =>
      handler.setRepeatMode(mode);
}
