import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:melora/features/playlists/domain/usecases/playlist_usecases.dart';
import 'package:melora/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:mocktail/mocktail.dart';

class _MockGetPlaylistsUseCase extends Mock implements GetPlaylistsUseCase {}

class _MockCreatePlaylistUseCase extends Mock implements CreatePlaylistUseCase {}

class _MockRenamePlaylistUseCase extends Mock implements RenamePlaylistUseCase {}

class _MockDeletePlaylistUseCase extends Mock implements DeletePlaylistUseCase {}

class _MockAddTracksToPlaylistUseCase extends Mock
    implements AddTracksToPlaylistUseCase {}

class _MockRemovePlaylistTrackUseCase extends Mock
    implements RemovePlaylistTrackUseCase {}

class _MockReorderPlaylistTracksUseCase extends Mock
    implements ReorderPlaylistTracksUseCase {}

void main() {
  late _MockGetPlaylistsUseCase getPlaylists;
  late _MockCreatePlaylistUseCase createPlaylist;
  late _MockRenamePlaylistUseCase renamePlaylist;
  late _MockDeletePlaylistUseCase deletePlaylist;
  late _MockAddTracksToPlaylistUseCase addTracksToPlaylist;
  late _MockRemovePlaylistTrackUseCase removePlaylistTrack;
  late _MockReorderPlaylistTracksUseCase reorderPlaylistTracks;

  setUp(() {
    getPlaylists = _MockGetPlaylistsUseCase();
    createPlaylist = _MockCreatePlaylistUseCase();
    renamePlaylist = _MockRenamePlaylistUseCase();
    deletePlaylist = _MockDeletePlaylistUseCase();
    addTracksToPlaylist = _MockAddTracksToPlaylistUseCase();
    removePlaylistTrack = _MockRemovePlaylistTrackUseCase();
    reorderPlaylistTracks = _MockReorderPlaylistTracksUseCase();
  });

  PlaylistBloc buildBloc() => PlaylistBloc(
        getPlaylists: getPlaylists,
        createPlaylist: createPlaylist,
        renamePlaylist: renamePlaylist,
        deletePlaylist: deletePlaylist,
        addTracksToPlaylist: addTracksToPlaylist,
        removePlaylistTrack: removePlaylistTrack,
        reorderPlaylistTracks: reorderPlaylistTracks,
      );

  blocTest<PlaylistBloc, PlaylistState>(
    'emits a failure state when loading playlists fails',
    setUp: () {
      when(() => getPlaylists()).thenThrow(StateError('Database unavailable'));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const PlaylistsLoaded()),
    expect: () => [
      const PlaylistState(status: PlaylistStatus.loading),
      const PlaylistState(
        status: PlaylistStatus.failure,
        errorMessage: 'Unable to load playlists.',
      ),
    ],
  );

  blocTest<PlaylistBloc, PlaylistState>(
    'emits a failure state when a playlist mutation fails',
    setUp: () {
      when(() => deletePlaylist(99)).thenThrow(StateError('Database unavailable'));
    },
    build: buildBloc,
    act: (bloc) => bloc.add(const PlaylistDeleted(99)),
    expect: () => [
      const PlaylistState(
        status: PlaylistStatus.failure,
        errorMessage: 'Unable to delete playlist.',
      ),
    ],
  );
}
