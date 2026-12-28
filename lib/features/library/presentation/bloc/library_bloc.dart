import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shahmelo/core/error/exceptions.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/library/domain/usecases/library_usecases.dart';
import 'package:shahmelo/shared/domain/entities/library_collections.dart';
import 'package:shahmelo/shared/domain/entities/playlist_and_permission.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

enum LibraryStatus {
  initial,
  checkingPermission,
  permissionRequired,
  permissionDenied,
  permissionPermanentlyDenied,
  scanning,
  loaded,
  empty,
  scanFailed,
}

sealed class LibraryEvent extends Equatable {
  const LibraryEvent();

  @override
  List<Object?> get props => [];
}

final class LibraryInitialized extends LibraryEvent {
  const LibraryInitialized();
}

final class LibraryPermissionRequested extends LibraryEvent {
  const LibraryPermissionRequested();
}

final class LibraryAppSettingsOpened extends LibraryEvent {
  const LibraryAppSettingsOpened();
}

final class LibraryScanRequested extends LibraryEvent {
  const LibraryScanRequested();
}

final class LibrarySortChanged extends LibraryEvent {
  const LibrarySortChanged(this.sortOption);

  final LibrarySortOption sortOption;

  @override
  List<Object?> get props => [sortOption];
}

final class LibraryRecentlyPlayedRecorded extends LibraryEvent {
  const LibraryRecentlyPlayedRecorded(this.trackId);

  final String trackId;

  @override
  List<Object?> get props => [trackId];
}

final class _LibraryScanProgressUpdated extends LibraryEvent {
  const _LibraryScanProgressUpdated(this.scannedCount);

  final int scannedCount;

  @override
  List<Object?> get props => [scannedCount];
}

class LibraryState extends Equatable {
  const LibraryState({
    this.status = LibraryStatus.initial,
    this.permissionStatus = AudioPermissionStatus.notDetermined,
    this.tracks = const [],
    this.albums = const [],
    this.artists = const [],
    this.folders = const [],
    this.recentlyPlayedIds = const [],
    this.sortOption = LibrarySortOption.titleAsc,
    this.scannedCount = 0,
    this.errorMessage,
    this.lastScannedAt,
  });

  final LibraryStatus status;
  final AudioPermissionStatus permissionStatus;
  final List<Track> tracks;
  final List<Album> albums;
  final List<Artist> artists;
  final List<AudioFolder> folders;
  final List<String> recentlyPlayedIds;
  final LibrarySortOption sortOption;
  final int scannedCount;
  final String? errorMessage;
  final DateTime? lastScannedAt;

  List<Track> get recentlyPlayedTracks {
    if (recentlyPlayedIds.isEmpty)
      return tracks.take(6).toList(growable: false);
    final byId = {for (final t in tracks) t.id: t};
    final result = <Track>[];
    for (final id in recentlyPlayedIds) {
      final track = byId[id];
      if (track != null) result.add(track);
    }
    return result.isNotEmpty ? result : tracks.take(6).toList(growable: false);
  }

  LibraryState copyWith({
    LibraryStatus? status,
    AudioPermissionStatus? permissionStatus,
    List<Track>? tracks,
    List<Album>? albums,
    List<Artist>? artists,
    List<AudioFolder>? folders,
    List<String>? recentlyPlayedIds,
    LibrarySortOption? sortOption,
    int? scannedCount,
    String? errorMessage,
    bool clearError = false,
    DateTime? lastScannedAt,
  }) {
    return LibraryState(
      status: status ?? this.status,
      permissionStatus: permissionStatus ?? this.permissionStatus,
      tracks: tracks ?? this.tracks,
      albums: albums ?? this.albums,
      artists: artists ?? this.artists,
      folders: folders ?? this.folders,
      recentlyPlayedIds: recentlyPlayedIds ?? this.recentlyPlayedIds,
      sortOption: sortOption ?? this.sortOption,
      scannedCount: scannedCount ?? this.scannedCount,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastScannedAt: lastScannedAt ?? this.lastScannedAt,
    );
  }

  @override
  List<Object?> get props => [
    status,
    permissionStatus,
    tracks,
    albums,
    artists,
    folders,
    recentlyPlayedIds,
    sortOption,
    scannedCount,
    errorMessage,
    lastScannedAt,
  ];
}

class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  LibraryBloc({
    required CheckAudioPermissionUseCase checkPermission,
    required RequestAudioPermissionUseCase requestPermission,
    required OpenAppSettingsUseCase openAppSettings,
    required ScanLocalAudioUseCase scanLocalAudio,
    required GroupLibraryCollectionsUseCase groupCollections,
    required LibraryRepository libraryRepository,
  }) : _checkPermission = checkPermission,
       _requestPermission = requestPermission,
       _openAppSettings = openAppSettings,
       _scanLocalAudio = scanLocalAudio,
       _groupCollections = groupCollections,
       _libraryRepository = libraryRepository,
       super(const LibraryState()) {
    on<LibraryInitialized>(_onInitialized);
    on<LibraryPermissionRequested>(_onPermissionRequested);
    on<LibraryAppSettingsOpened>(_onOpenAppSettings);
    on<LibraryScanRequested>(_onScanRequested);
    on<LibrarySortChanged>(_onSortChanged);
    on<LibraryRecentlyPlayedRecorded>(_onRecentlyPlayedRecorded);
    on<_LibraryScanProgressUpdated>(_onScanProgressUpdated);
  }

  final CheckAudioPermissionUseCase _checkPermission;
  final RequestAudioPermissionUseCase _requestPermission;
  final OpenAppSettingsUseCase _openAppSettings;
  final ScanLocalAudioUseCase _scanLocalAudio;
  final GroupLibraryCollectionsUseCase _groupCollections;
  final LibraryRepository _libraryRepository;

  StreamSubscription<Object?>? _progressSub;

  Future<void> _onInitialized(
    LibraryInitialized event,
    Emitter<LibraryState> emit,
  ) async {
    emit(
      state.copyWith(
        status: LibraryStatus.checkingPermission,
        clearError: true,
      ),
    );
    try {
      final permission = await _checkPermission();
      switch (permission) {
        case AudioPermissionStatus.granted:
          emit(state.copyWith(permissionStatus: permission));
          add(const LibraryScanRequested());
        case AudioPermissionStatus.notDetermined:
          emit(
            state.copyWith(
              permissionStatus: permission,
              status: LibraryStatus.permissionRequired,
            ),
          );
        case AudioPermissionStatus.denied:
          emit(
            state.copyWith(
              permissionStatus: permission,
              status: LibraryStatus.permissionDenied,
            ),
          );
        case AudioPermissionStatus.permanentlyDenied:
          emit(
            state.copyWith(
              permissionStatus: permission,
              status: LibraryStatus.permissionPermanentlyDenied,
            ),
          );
      }
    } on AppException catch (ex) {
      emit(
        state.copyWith(
          status: LibraryStatus.scanFailed,
          errorMessage: ex.message,
        ),
      );
    }
  }

  Future<void> _onPermissionRequested(
    LibraryPermissionRequested event,
    Emitter<LibraryState> emit,
  ) async {
    try {
      final permission = await _requestPermission();
      switch (permission) {
        case AudioPermissionStatus.granted:
          emit(state.copyWith(permissionStatus: permission, clearError: true));
          add(const LibraryScanRequested());
        case AudioPermissionStatus.denied:
          emit(
            state.copyWith(
              permissionStatus: permission,
              status: LibraryStatus.permissionDenied,
            ),
          );
        case AudioPermissionStatus.permanentlyDenied:
          emit(
            state.copyWith(
              permissionStatus: permission,
              status: LibraryStatus.permissionPermanentlyDenied,
            ),
          );
        case AudioPermissionStatus.notDetermined:
          emit(
            state.copyWith(
              permissionStatus: permission,
              status: LibraryStatus.permissionRequired,
            ),
          );
      }
    } on AppException catch (ex) {
      emit(
        state.copyWith(
          status: LibraryStatus.scanFailed,
          errorMessage: ex.message,
        ),
      );
    }
  }

  Future<void> _onOpenAppSettings(
    LibraryAppSettingsOpened event,
    Emitter<LibraryState> emit,
  ) async {
    await _openAppSettings();
  }

  Future<void> _onScanRequested(
    LibraryScanRequested event,
    Emitter<LibraryState> emit,
  ) async {
    emit(
      state.copyWith(
        status: LibraryStatus.scanning,
        scannedCount: 0,
        clearError: true,
      ),
    );

    await _progressSub?.cancel();
    _progressSub = _libraryRepository.watchScanProgress().listen((progress) {
      add(_LibraryScanProgressUpdated(progress.scannedCount));
    }, onError: (_) {});

    try {
      final scanned = await _scanLocalAudio();
      final snapshot = await _groupCollections(
        scanned,
        sortOption: state.sortOption,
      );
      final recentIds = await _libraryRepository.getRecentlyPlayedIds();

      emit(
        state.copyWith(
          status: snapshot.tracks.isEmpty
              ? LibraryStatus.empty
              : LibraryStatus.loaded,
          permissionStatus: AudioPermissionStatus.granted,
          tracks: snapshot.tracks,
          albums: snapshot.albums,
          artists: snapshot.artists,
          folders: snapshot.folders,
          recentlyPlayedIds: recentIds,
          scannedCount: snapshot.tracks.length,
          lastScannedAt: DateTime.now(),
          clearError: true,
        ),
      );
    } on MediaPermissionException {
      final latest = await _checkPermission();
      emit(
        state.copyWith(
          permissionStatus: latest,
          status: latest == AudioPermissionStatus.permanentlyDenied
              ? LibraryStatus.permissionPermanentlyDenied
              : LibraryStatus.permissionDenied,
        ),
      );
    } on AppException catch (ex) {
      emit(
        state.copyWith(
          status: LibraryStatus.scanFailed,
          errorMessage: ex.message,
        ),
      );
    } finally {
      await _progressSub?.cancel();
      _progressSub = null;
    }
  }

  Future<void> _onSortChanged(
    LibrarySortChanged event,
    Emitter<LibraryState> emit,
  ) async {
    final sorted = await _libraryRepository.sortTracks(
      state.tracks,
      event.sortOption,
    );
    emit(state.copyWith(sortOption: event.sortOption, tracks: sorted));
  }

  Future<void> _onRecentlyPlayedRecorded(
    LibraryRecentlyPlayedRecorded event,
    Emitter<LibraryState> emit,
  ) async {
    await _libraryRepository.recordRecentlyPlayed(event.trackId);
    final updated = await _libraryRepository.getRecentlyPlayedIds();
    emit(state.copyWith(recentlyPlayedIds: updated));
  }

  void _onScanProgressUpdated(
    _LibraryScanProgressUpdated event,
    Emitter<LibraryState> emit,
  ) {
    if (state.status == LibraryStatus.scanning) {
      emit(state.copyWith(scannedCount: event.scannedCount));
    }
  }

  @override
  Future<void> close() async {
    await _progressSub?.cancel();
    return super.close();
  }
}
