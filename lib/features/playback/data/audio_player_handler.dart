import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

class MeloraAudioHandler extends BaseAudioHandler
    with QueueHandler, SeekHandler {
  MeloraAudioHandler({AudioPlayer? player})
    : _player = player ?? AudioPlayer() {
    _player.playbackEventStream.listen(_broadcastState);
    _player.currentIndexStream.listen(_broadcastCurrentItem);
    _player.durationStream.listen(_updateDuration);
    _player.playerStateStream.listen(_broadcastState);
  }

  final AudioPlayer _player;
  StreamSubscription<dynamic>? _interruptionSubscription;
  StreamSubscription<dynamic>? _becomingNoisySubscription;

  AudioPlayer get player => _player;

  Future<void> configureSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    _interruptionSubscription ??= session.interruptionEventStream.listen((
      event,
    ) {
      if (event.begin) {
        if (event.type == AudioInterruptionType.pause ||
            event.type == AudioInterruptionType.unknown) {
          pause();
        }
      } else if (event.type == AudioInterruptionType.pause ||
          event.type == AudioInterruptionType.unknown) {
        play();
      }
    });
    _becomingNoisySubscription ??= session.becomingNoisyEventStream.listen((_) {
      pause();
    });
  }

  Future<void> setQueueItems(List<MediaItem> items) async {
    await _player.setAudioSources(
      items
          .map(
            (item) => AudioSource.uri(
              Uri.parse(item.extras?['contentUri'] as String? ?? item.id),
              tag: item,
            ),
          )
          .toList(growable: false),
      preload: false,
    );
    queue.add(List<MediaItem>.unmodifiable(items));
    if (items.isNotEmpty) {
      await _setCurrentIndex(0, play: false);
    }
  }

  @override
  Future<void> play() async {
    await configureSession();
    await _player.play();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    await _player.stop();
    mediaItem.add(null);
    playbackState.add(
      playbackState.value.copyWith(
        playing: false,
        processingState: AudioProcessingState.idle,
      ),
    );
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    await _setCurrentIndex(index, play: _player.playing);
  }

  @override
  Future<void> skipToNext() async {
    final index = _player.nextIndex;
    if (index != null) await skipToQueueItem(index);
  }

  @override
  Future<void> skipToPrevious() async {
    final index = _player.previousIndex;
    if (index != null) await skipToQueueItem(index);
  }

  @override
  Future<void> removeQueueItemAt(int index) async {
    if (index < 0 || index >= queue.value.length) return;
    await _player.removeAudioSourceAt(index);
    final items = List<MediaItem>.from(queue.value)..removeAt(index);
    queue.add(List<MediaItem>.unmodifiable(items));
    if (items.isEmpty) mediaItem.add(null);
  }

  Future<void> moveQueueItem(int currentIndex, int newIndex) async {
    if (currentIndex < 0 || currentIndex >= queue.value.length) return;
    if (newIndex < 0 || newIndex >= queue.value.length) return;
    await _player.moveAudioSource(currentIndex, newIndex);
    final items = List<MediaItem>.from(queue.value);
    final item = items.removeAt(currentIndex);
    items.insert(newIndex, item);
    queue.add(List<MediaItem>.unmodifiable(items));
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    await _player.setShuffleModeEnabled(
      shuffleMode != AudioServiceShuffleMode.none,
    );
    playbackState.add(playbackState.value.copyWith(shuffleMode: shuffleMode));
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    final loopMode = switch (repeatMode) {
      AudioServiceRepeatMode.none => LoopMode.off,
      AudioServiceRepeatMode.one => LoopMode.one,
      AudioServiceRepeatMode.all => LoopMode.all,
      AudioServiceRepeatMode.group => LoopMode.all,
    };
    await _player.setLoopMode(loopMode);
    playbackState.add(playbackState.value.copyWith(repeatMode: repeatMode));
  }

  Future<void> _setCurrentIndex(int index, {required bool play}) async {
    await _player.seek(Duration.zero, index: index);
    final item = queue.value[index];
    mediaItem.add(item);
    playbackState.add(playbackState.value.copyWith(queueIndex: index));
    if (play) await _player.play();
  }

  void _broadcastCurrentItem(int? index) {
    if (index == null || index < 0 || index >= queue.value.length) return;
    mediaItem.add(queue.value[index]);
    playbackState.add(playbackState.value.copyWith(queueIndex: index));
  }

  void _updateDuration(Duration? duration) {
    final item = mediaItem.value;
    if (item == null || duration == null) return;
    mediaItem.add(item.copyWith(duration: duration));
  }

  void _broadcastState([Object? _]) {
    final processingState = switch (_player.processingState) {
      ProcessingState.idle => AudioProcessingState.idle,
      ProcessingState.loading => AudioProcessingState.loading,
      ProcessingState.buffering => AudioProcessingState.buffering,
      ProcessingState.ready => AudioProcessingState.ready,
      ProcessingState.completed => AudioProcessingState.completed,
    };
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          if (_player.hasPrevious) MediaControl.skipToPrevious,
          _player.playing ? MediaControl.pause : MediaControl.play,
          if (_player.hasNext) MediaControl.skipToNext,
          MediaControl.stop,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 2],
        playing: _player.playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        processingState: processingState,
        queueIndex: _player.currentIndex,
      ),
    );
  }

  @override
  Future<void> onTaskRemoved() async {
    await stop();
  }

  Future<void> dispose() async {
    await _interruptionSubscription?.cancel();
    await _becomingNoisySubscription?.cancel();
    await _player.dispose();
  }
}
