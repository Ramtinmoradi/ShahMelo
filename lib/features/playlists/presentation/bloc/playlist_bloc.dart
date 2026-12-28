import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shahmelo/features/playlists/domain/usecases/playlist_usecases.dart';
import 'package:shahmelo/shared/domain/entities/playlist_and_permission.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';

enum PlaylistStatus { initial, loading, loaded, failure }

sealed class PlaylistEvent extends Equatable {
  const PlaylistEvent();
  @override
  List<Object?> get props => [];
}

final class PlaylistsLoaded extends PlaylistEvent {
  const PlaylistsLoaded();
}

final class PlaylistCreated extends PlaylistEvent {
  const PlaylistCreated({required this.name, required this.tracks});
  final String name;
  final List<Track> tracks;
  @override
  List<Object?> get props => [name, tracks];
}

final class PlaylistRenamed extends PlaylistEvent {
  const PlaylistRenamed({required this.playlistId, required this.name});
  final int playlistId;
  final String name;
  @override
  List<Object?> get props => [playlistId, name];
}

final class PlaylistDeleted extends PlaylistEvent {
  const PlaylistDeleted(this.playlistId);
  final int playlistId;
  @override
  List<Object?> get props => [playlistId];
}

final class PlaylistTracksAdded extends PlaylistEvent {
  const PlaylistTracksAdded({required this.playlistId, required this.tracks});
  final int playlistId;
  final List<Track> tracks;
  @override
  List<Object?> get props => [playlistId, tracks];
}

final class PlaylistTrackRemoved extends PlaylistEvent {
  const PlaylistTrackRemoved({required this.playlistId, required this.trackId});
  final int playlistId;
  final String trackId;
  @override
  List<Object?> get props => [playlistId, trackId];
}

final class PlaylistTracksReordered extends PlaylistEvent {
  const PlaylistTracksReordered({
    required this.playlistId,
    required this.oldIndex,
    required this.newIndex,
  });
  final int playlistId;
  final int oldIndex;
  final int newIndex;
  @override
  List<Object?> get props => [playlistId, oldIndex, newIndex];
}

class PlaylistState extends Equatable {
  const PlaylistState({
    this.status = PlaylistStatus.initial,
    this.playlists = const [],
    this.errorMessage,
  });

  final PlaylistStatus status;
  final List<Playlist> playlists;
  final String? errorMessage;

  Playlist? findById(int id) {
    for (final p in playlists) {
      if (p.id == id) return p;
    }
    return null;
  }

  PlaylistState copyWith({
    PlaylistStatus? status,
    List<Playlist>? playlists,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PlaylistState(
      status: status ?? this.status,
      playlists: playlists ?? this.playlists,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, playlists, errorMessage];
}

class PlaylistBloc extends Bloc<PlaylistEvent, PlaylistState> {
  PlaylistBloc({
    required GetPlaylistsUseCase getPlaylists,
    required CreatePlaylistUseCase createPlaylist,
    required RenamePlaylistUseCase renamePlaylist,
    required DeletePlaylistUseCase deletePlaylist,
    required AddTracksToPlaylistUseCase addTracksToPlaylist,
    required RemovePlaylistTrackUseCase removePlaylistTrack,
    required ReorderPlaylistTracksUseCase reorderPlaylistTracks,
  }) : _getPlaylists = getPlaylists,
       _createPlaylist = createPlaylist,
       _renamePlaylist = renamePlaylist,
       _deletePlaylist = deletePlaylist,
       _addTracksToPlaylist = addTracksToPlaylist,
       _removePlaylistTrack = removePlaylistTrack,
       _reorderPlaylistTracks = reorderPlaylistTracks,
       super(const PlaylistState()) {
    on<PlaylistsLoaded>(_onLoad);
    on<PlaylistCreated>(_onCreate);
    on<PlaylistRenamed>(_onRename);
    on<PlaylistDeleted>(_onDelete);
    on<PlaylistTracksAdded>(_onAddTracks);
    on<PlaylistTrackRemoved>(_onRemoveTrack);
    on<PlaylistTracksReordered>(_onReorder);
  }

  final GetPlaylistsUseCase _getPlaylists;
  final CreatePlaylistUseCase _createPlaylist;
  final RenamePlaylistUseCase _renamePlaylist;
  final DeletePlaylistUseCase _deletePlaylist;
  final AddTracksToPlaylistUseCase _addTracksToPlaylist;
  final RemovePlaylistTrackUseCase _removePlaylistTrack;
  final ReorderPlaylistTracksUseCase _reorderPlaylistTracks;

  static String? validatePlaylistInput({
    required String name,
    required int selectedTrackCount,
  }) {
    if (name.trim().isEmpty) return 'Enter a playlist name.';
    if (selectedTrackCount <= 0) return 'Select at least one song.';
    return null;
  }

  Future<void> _onLoad(
    PlaylistsLoaded event,
    Emitter<PlaylistState> emit,
  ) async {
    emit(state.copyWith(status: PlaylistStatus.loading, clearError: true));
    try {
      final playlists = await _getPlaylists();
      emit(state.copyWith(status: PlaylistStatus.loaded, playlists: playlists));
    } catch (_) {
      emit(
        state.copyWith(
          status: PlaylistStatus.failure,
          errorMessage: 'Unable to load playlists.',
        ),
      );
    }
  }

  Future<void> _onCreate(
    PlaylistCreated event,
    Emitter<PlaylistState> emit,
  ) async {
    final validationError = validatePlaylistInput(
      name: event.name,
      selectedTrackCount: event.tracks.length,
    );
    if (validationError != null) {
      emit(state.copyWith(errorMessage: validationError));
      return;
    }
    try {
      await _createPlaylist(name: event.name, tracks: event.tracks);
      final playlists = await _getPlaylists();
      emit(
        state.copyWith(
          status: PlaylistStatus.loaded,
          playlists: playlists,
          clearError: true,
        ),
      );
    } catch (_) {
      emit(state.copyWith(errorMessage: 'Unable to create playlist.'));
    }
  }

  Future<void> _onRename(
    PlaylistRenamed event,
    Emitter<PlaylistState> emit,
  ) async {
    if (event.name.trim().isEmpty) return;
    await _runMutation(
      emit,
      'Unable to rename playlist.',
      () => _renamePlaylist(playlistId: event.playlistId, name: event.name),
    );
  }

  Future<void> _onDelete(
    PlaylistDeleted event,
    Emitter<PlaylistState> emit,
  ) async {
    await _runMutation(
      emit,
      'Unable to delete playlist.',
      () => _deletePlaylist(event.playlistId),
    );
  }

  Future<void> _onAddTracks(
    PlaylistTracksAdded event,
    Emitter<PlaylistState> emit,
  ) async {
    if (event.tracks.isEmpty) return;
    await _runMutation(
      emit,
      'Unable to add tracks to playlist.',
      () => _addTracksToPlaylist(
        playlistId: event.playlistId,
        tracks: event.tracks,
      ),
    );
  }

  Future<void> _onRemoveTrack(
    PlaylistTrackRemoved event,
    Emitter<PlaylistState> emit,
  ) async {
    await _runMutation(
      emit,
      'Unable to remove track from playlist.',
      () => _removePlaylistTrack(
        playlistId: event.playlistId,
        trackId: event.trackId,
      ),
    );
  }

  Future<void> _onReorder(
    PlaylistTracksReordered event,
    Emitter<PlaylistState> emit,
  ) async {
    final playlist = state.findById(event.playlistId);
    if (playlist == null) return;

    final ids = playlist.trackRefs.map((track) => track.trackId).toList();
    if (event.oldIndex < 0 || event.oldIndex >= ids.length) return;
    if (event.newIndex < 0 || event.newIndex >= ids.length) return;

    final moved = ids.removeAt(event.oldIndex);
    ids.insert(event.newIndex.clamp(0, ids.length), moved);

    await _runMutation(
      emit,
      'Unable to reorder playlist tracks.',
      () => _reorderPlaylistTracks(
        playlistId: event.playlistId,
        orderedTrackIds: ids,
      ),
    );
  }

  Future<void> _runMutation(
    Emitter<PlaylistState> emit,
    String errorMessage,
    Future<void> Function() mutation,
  ) async {
    try {
      await mutation();
      final playlists = await _getPlaylists();
      emit(
        state.copyWith(
          status: PlaylistStatus.loaded,
          playlists: playlists,
          clearError: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: PlaylistStatus.failure,
          errorMessage: errorMessage,
        ),
      );
    }
  }
}
