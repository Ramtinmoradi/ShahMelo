import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:melora/shared/domain/entities/track.dart';

enum RepeatModeOption {
  off,
  one,
  all,
}

class MeloraAudioHandler extends BaseAudioHandler with QueueHandler, SeekHandler {
  MeloraAudioHandler({AudioPlayer? audioPlayer})
      : _player = audioPlayer ?? AudioPlayer() {
    _initAudioSession();
    _bindPlayerStreams();
  }

  final AudioPlayer _player;
  final List<Track> _queueTracks = <Track>[];
  final StreamController<String?> _errorController =
      StreamController<String?>.broadcast();
  final StreamController<List<Track>> _queueTracksController =
      StreamController<List<Track>>.broadcast();
  final StreamController<Track?> _currentTrackController =
      StreamController<Track?>.broadcast();
  final StreamController<bool> _shuffleController =
      StreamController<bool>.broadcast();
  final StreamController<RepeatModeOption> _repeatController =
      StreamController<RepeatModeOption>.broadcast();

  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<void>? _noisySub;
  bool _stopAfterCurrentTrack = false;
  bool _resumeAfterInterruption = false;

  AudioPlayer get player => _player;
  List<Track> get currentQueue => List.unmodifiable(_queueTracks);
  Stream<List<Track>> get queueTracksStream => _queueTracksController.stream;
  Stream<Track?> get currentTrackStream => _currentTrackController.stream;
  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<bool> get playingStream => _player.playingStream;
  Stream<ProcessingState> get processingStateStream => _player.processingStateStream;
  Stream<bool> get shuffleStream => _shuffleController.stream;
  Stream<RepeatModeOption> get repeatStream => _repeatController.stream;
  Stream<String?> get errorStream => _errorController.stream;

  Track? get currentTrack {
    final idx = _player.currentIndex;
    if (idx == null || idx < 0 || idx >= _queueTracks.length) return null;
    return _queueTracks[idx];
  }

  bool get shuffleEnabled => _player.shuffleModeEnabled;

  RepeatModeOption get repeatMode => switch (_player.loopMode) {
        LoopMode.off => RepeatModeOption.off,
        LoopMode.one => RepeatModeOption.one,
        LoopMode.all => RepeatModeOption.all,
      };

  void setStopAfterCurrentTrack(bool enabled) {
    _stopAfterCurrentTrack = enabled;
  }

  Future<void> _initAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    _interruptionSub = session.interruptionEventStream.listen((event) async {
      if (event.begin) {
        switch (event.type) {
          case AudioInterruptionType.duck:
            await _player.setVolume(0.35);
          case AudioInterruptionType.pause:
          case AudioInterruptionType.unknown:
            _resumeAfterInterruption = _player.playing;
            await pause();
        }
      } else {
        switch (event.type) {
          case AudioInterruptionType.duck:
            await _player.setVolume(1.0);
          case AudioInterruptionType.pause:
            if (_resumeAfterInterruption) {
              _resumeAfterInterruption = false;
              await play();
            }
          case AudioInterruptionType.unknown:
            _resumeAfterInterruption = false;
        }
      }
    });

    _noisySub = session.becomingNoisyEventStream.listen((_) async {
      await pause();
    });
  }

  void _bindPlayerStreams() {
    _player.playbackEventStream.listen(
      (event) {
        _broadcastPlaybackState();
      },
      onError: (Object error, StackTrace stackTrace) {
        _errorController.add('Unable to play track');
      },
    );

    _player.currentIndexStream.listen((index) {
      if (index != null && index >= 0 && index < _queueTracks.length) {
        final track = _queueTracks[index];
        mediaItem.add(_toMediaItem(track));
        _currentTrackController.add(track);
      } else {
        _currentTrackController.add(null);
      }
      _broadcastPlaybackState();
    });

    _player.processingStateStream.listen((state) async {
      if (state == ProcessingState.completed && _stopAfterCurrentTrack) {
        _stopAfterCurrentTrack = false;
        await pause();
        await seek(Duration.zero);
      }
    });
  }

  Future<void> setQueueAndPlay(
    List<Track> tracks, {
    int initialIndex = 0,
    bool autoPlay = true,
  }) async {
    _errorController.add(null);
    _queueTracks
      ..clear()
      ..addAll(tracks);

    final mediaItems = tracks.map(_toMediaItem).toList(growable: false);
    queue.add(mediaItems);
    _queueTracksController.add(currentQueue);

    if (tracks.isEmpty) {
      await _player.stop();
      _currentTrackController.add(null);
      mediaItem.add(null);
      return;
    }

    final safeIndex = initialIndex.clamp(0, tracks.length - 1);
    final sources = tracks
        .map(
          (track) => AudioSource.uri(
            Uri.parse(track.contentUri),
            tag: _toMediaItem(track),
          ),
        )
        .toList(growable: false);

    try {
      await _player.setAudioSource(
        ConcatenatingAudioSource(children: sources),
        initialIndex: safeIndex,
      );
      final active = tracks[safeIndex];
      mediaItem.add(_toMediaItem(active));
      _currentTrackController.add(active);
      if (autoPlay) {
        await play();
      }
    } catch (_) {
      _errorController.add('Unable to play track');
    }
  }

  Future<void> addTrackToQueue(Track track) async {
    _queueTracks.add(track);
    queue.add(_queueTracks.map(_toMediaItem).toList(growable: false));
    _queueTracksController.add(currentQueue);

    final source = _player.audioSource;
    if (source is ConcatenatingAudioSource) {
      await source.add(
        AudioSource.uri(
          Uri.parse(track.contentUri),
          tag: _toMediaItem(track),
        ),
      );
    } else {
      await setQueueAndPlay([track], autoPlay: false);
    }
  }

  Future<void> removeTrackAt(int index) async {
    if (index < 0 || index >= _queueTracks.length) return;
    _queueTracks.removeAt(index);
    queue.add(_queueTracks.map(_toMediaItem).toList(growable: false));
    _queueTracksController.add(currentQueue);

    final source = _player.audioSource;
    if (source is ConcatenatingAudioSource && index < source.length) {
      await source.removeAt(index);
    }
    if (_queueTracks.isEmpty) {
      await stop();
      _currentTrackController.add(null);
      mediaItem.add(null);
    }
  }

  Future<void> reorderQueue(int oldIndex, int newIndex) async {
    if (oldIndex < 0 || oldIndex >= _queueTracks.length) return;
    final adjustedNew = newIndex > oldIndex ? newIndex - 1 : newIndex;
    if (adjustedNew < 0 || adjustedNew >= _queueTracks.length) return;

    final moved = _queueTracks.removeAt(oldIndex);
    _queueTracks.insert(adjustedNew, moved);
    queue.add(_queueTracks.map(_toMediaItem).toList(growable: false));
    _queueTracksController.add(currentQueue);

    final source = _player.audioSource;
    if (source is ConcatenatingAudioSource) {
      await source.move(oldIndex, adjustedNew);
    }
  }

  Future<void> clearQueue() async {
    _queueTracks.clear();
    queue.add(const []);
    _queueTracksController.add(const []);
    await stop();
    _currentTrackController.add(null);
    mediaItem.add(null);
  }

  Future<void> skipToQueueIndex(int index) async {
    if (index < 0 || index >= _queueTracks.length) return;
    try {
      await _player.seek(Duration.zero, index: index);
      await play();
    } catch (_) {
      _errorController.add('Unable to play track');
    }
  }

  Future<void> toggleShuffle() async {
    final next = !_player.shuffleModeEnabled;
    if (next) {
      await _player.shuffle();
    }
    await _player.setShuffleModeEnabled(next);
    _shuffleController.add(next);
    _broadcastPlaybackState();
  }

  Future<void> cycleRepeatMode() async {
    final next = switch (_player.loopMode) {
      LoopMode.off => LoopMode.all,
      LoopMode.all => LoopMode.one,
      LoopMode.one => LoopMode.off,
    };
    await _player.setLoopMode(next);
    _repeatController.add(repeatMode);
    _broadcastPlaybackState();
  }

  @override
  Future<void> play() async {
    try {
      _errorController.add(null);
      await _player.play();
    } catch (_) {
      _errorController.add('Unable to play track');
    }
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop();
  }

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> skipToNext() async {
    if (_stopAfterCurrentTrack) {
      _stopAfterCurrentTrack = false;
      await pause();
      return;
    }
    if (_player.hasNext) {
      await _player.seekToNext();
      if (!_player.playing) await play();
    }
  }

  @override
  Future<void> skipToPrevious() async {
    if (_player.position.inSeconds > 3) {
      await _player.seek(Duration.zero);
      return;
    }
    if (_player.hasPrevious) {
      await _player.seekToPrevious();
      if (!_player.playing) await play();
    } else {
      await _player.seek(Duration.zero);
    }
  }

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async {
    final enabled = shuffleMode != AudioServiceShuffleMode.none;
    if (enabled) await _player.shuffle();
    await _player.setShuffleModeEnabled(enabled);
    _shuffleController.add(enabled);
    _broadcastPlaybackState();
  }

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async {
    final mode = switch (repeatMode) {
      AudioServiceRepeatMode.none => LoopMode.off,
      AudioServiceRepeatMode.one => LoopMode.one,
      AudioServiceRepeatMode.all || AudioServiceRepeatMode.group => LoopMode.all,
    };
    await _player.setLoopMode(mode);
    _repeatController.add(this.repeatMode);
    _broadcastPlaybackState();
  }

  MediaItem _toMediaItem(Track track) {
    return MediaItem(
      id: track.id,
      title: track.title,
      artist: track.artist,
      album: track.album,
      duration: track.duration,
      // MediaStore album-art URIs can exist without a decodable bitmap.
      // Do not pass unverified artwork to audio_service; the UI loads artwork separately.
      artUri: null,
      extras: {'contentUri': track.contentUri},
    );
  }

  void _broadcastPlaybackState() {
    final playing = _player.playing;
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
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: processingState,
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: _player.currentIndex,
        shuffleMode: _player.shuffleModeEnabled
            ? AudioServiceShuffleMode.all
            : AudioServiceShuffleMode.none,
        repeatMode: switch (_player.loopMode) {
          LoopMode.off => AudioServiceRepeatMode.none,
          LoopMode.one => AudioServiceRepeatMode.one,
          LoopMode.all => AudioServiceRepeatMode.all,
        },
      ),
    );
  }

  Future<void> dispose() async {
    await _interruptionSub?.cancel();
    await _noisySub?.cancel();
    await _errorController.close();
    await _queueTracksController.close();
    await _currentTrackController.close();
    await _shuffleController.close();
    await _repeatController.close();
    await _player.dispose();
  }
}
