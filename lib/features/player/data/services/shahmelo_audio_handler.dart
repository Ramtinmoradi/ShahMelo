import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shahmelo/features/player/domain/entities/repeat_mode_option.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

typedef MediaArtworkLoader = Future<Uint8List?> Function(
  String contentUri, {
  String? artworkUri,
});

class ShahmeloAudioHandler extends BaseAudioHandler
    with QueueHandler, SeekHandler {
  ShahmeloAudioHandler({
    AudioPlayer? audioPlayer,
    required MediaArtworkLoader artworkLoader,
  }) : _player = audioPlayer ?? AudioPlayer(),
       _artworkLoader = artworkLoader {
    _initAudioSession();
    _bindPlayerStreams();
  }

  static const int _maxArtworkCacheFiles = 24;
  static const String _artworkCacheFilePrefix = 'shahmelo-artwork-v2-';

  final AudioPlayer _player;
  final MediaArtworkLoader _artworkLoader;
  final Map<String, Future<String?>> _pendingArtworkLoads = {};
  int _mediaItemUpdateSequence = 0;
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
  Stream<ProcessingState> get processingStateStream =>
      _player.processingStateStream;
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
    _player.playbackEventStream.listen((_) {
      _broadcastPlaybackState();
    });

    _player.errorStream.listen((_) {
      _errorController.add('Unable to play track');
    });

    _player.currentIndexStream.listen((index) {
      if (index != null && index >= 0 && index < _queueTracks.length) {
        final track = _queueTracks[index];
        _currentTrackController.add(track);
        unawaited(_publishMediaItem(track));
      } else {
        _mediaItemUpdateSequence++;
        _currentTrackController.add(null);
        mediaItem.add(null);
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
      _mediaItemUpdateSequence++;
      await _player.stop();
      await _player.clearAudioSources();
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
      await _player.setAudioSources(sources, initialIndex: safeIndex);
      final active = tracks[safeIndex];
      _currentTrackController.add(active);
      unawaited(_publishMediaItem(active));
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

    if (_player.audioSources.isNotEmpty) {
      await _player.addAudioSource(
        AudioSource.uri(Uri.parse(track.contentUri), tag: _toMediaItem(track)),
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

    if (index < _player.audioSources.length) {
      await _player.removeAudioSourceAt(index);
    }
    if (_queueTracks.isEmpty) {
      _mediaItemUpdateSequence++;
      await stop();
      await _player.clearAudioSources();
      _currentTrackController.add(null);
      mediaItem.add(null);
    }
  }

  Future<void> reorderQueue(int oldIndex, int newIndex) async {
    if (oldIndex < 0 || oldIndex >= _queueTracks.length) return;
    if (newIndex < 0 || newIndex >= _queueTracks.length) return;

    final moved = _queueTracks.removeAt(oldIndex);
    _queueTracks.insert(newIndex, moved);
    queue.add(_queueTracks.map(_toMediaItem).toList(growable: false));
    _queueTracksController.add(currentQueue);

    if (oldIndex < _player.audioSources.length &&
        newIndex < _player.audioSources.length) {
      await _player.moveAudioSource(oldIndex, newIndex);
    }
  }

  Future<void> clearQueue() async {
    _mediaItemUpdateSequence++;
    _queueTracks.clear();
    queue.add(const []);
    _queueTracksController.add(const []);
    await stop();
    await _player.clearAudioSources();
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
      AudioServiceRepeatMode.all ||
      AudioServiceRepeatMode.group => LoopMode.all,
    };
    await _player.setLoopMode(mode);
    _repeatController.add(this.repeatMode);
    _broadcastPlaybackState();
  }

  Future<void> _publishMediaItem(Track track) async {
    final updateSequence = ++_mediaItemUpdateSequence;
    mediaItem.add(_toMediaItem(track));

    final artworkFilePath = await _loadArtworkFile(track);
    if (artworkFilePath == null ||
        updateSequence != _mediaItemUpdateSequence ||
        currentTrack?.id != track.id) {
      return;
    }

    mediaItem.add(_toMediaItem(track, artworkFilePath: artworkFilePath));
  }

  Future<String?> _loadArtworkFile(Track track) async {
    final cacheKey = '${track.id}-${track.dateModifiedMs}';
    final pending = _pendingArtworkLoads.putIfAbsent(
      cacheKey,
      () => _writeArtworkFile(track, cacheKey),
    );

    try {
      return await pending;
    } finally {
      _pendingArtworkLoads.removeWhere(
        (key, value) => key == cacheKey && identical(value, pending),
      );
    }
  }

  Future<String?> _writeArtworkFile(Track track, String cacheKey) async {
    try {
      final cacheDirectory = await getTemporaryDirectory();
      await cacheDirectory.create(recursive: true);
      final encodedKey = Uri.encodeComponent(cacheKey);
      final file = File(
        '${cacheDirectory.path}/$_artworkCacheFilePrefix$encodedKey.jpg',
      );

      if (await file.exists() && await file.length() > 0) {
        await file.setLastModified(DateTime.now());
        return file.path;
      }

      final bytes = await _artworkLoader(
        track.contentUri,
        artworkUri: track.artworkUri,
      );
      if (bytes == null || bytes.isEmpty) return null;

      await file.writeAsBytes(bytes, flush: true);
      await _trimArtworkCache(cacheDirectory);
      return file.path;
    } catch (_) {
      return null;
    }
  }

  Future<void> _trimArtworkCache(Directory cacheDirectory) async {
    final artworkFiles = await cacheDirectory
        .list()
        .where(
          (entry) =>
              entry is File &&
              entry.uri.pathSegments.last.startsWith(_artworkCacheFilePrefix),
        )
        .cast<File>()
        .toList();

    if (artworkFiles.length <= _maxArtworkCacheFiles) return;

    final modifiedAt = <File, DateTime>{};
    for (final file in artworkFiles) {
      modifiedAt[file] = await file.lastModified();
    }
    artworkFiles.sort((a, b) => modifiedAt[b]!.compareTo(modifiedAt[a]!));

    for (final staleFile in artworkFiles.skip(_maxArtworkCacheFiles)) {
      await staleFile.delete();
    }
  }

  MediaItem _toMediaItem(Track track, {String? artworkFilePath}) {
    return MediaItem(
      id: track.id,
      title: track.title,
      artist: track.artist,
      album: track.album,
      duration: track.duration,
      artUri: null,
      extras: {
        'contentUri': track.contentUri,
        if (artworkFilePath != null) 'artCacheFile': artworkFilePath,
      },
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
    _mediaItemUpdateSequence++;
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
