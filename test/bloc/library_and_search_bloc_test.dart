import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shahmelo/core/error/exceptions.dart';
import 'package:shahmelo/features/library/domain/entities/scan_progress.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/library/domain/usecases/library_usecases.dart';
import 'package:shahmelo/features/library/presentation/bloc/library_bloc.dart';
import 'package:shahmelo/features/search/presentation/bloc/search_cubit.dart';
import 'package:shahmelo/shared/domain/entities/library_snapshot.dart';
import 'package:shahmelo/shared/domain/entities/playlist_and_permission.dart';
import 'package:shahmelo/shared/domain/entities/track.dart';
import 'package:mocktail/mocktail.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository {}

Track _sampleTrack(String id, String title, String artist) => Track(
  id: id,
  contentUri: 'content://media/external/audio/media/$id',
  title: title,
  artist: artist,
  album: 'Sample Album',
  albumId: '1',
  artistId: '1',
  duration: const Duration(minutes: 3, seconds: 20),
  fileSize: 1024,
  mimeType: 'audio/mpeg',
  displayName: '$title.mp3',
  relativePath: 'Music',
  dateModifiedMs: 1700000000000,
);

void main() {
  late _MockLibraryRepository repo;

  setUpAll(() {
    registerFallbackValue(LibrarySortOption.titleAsc);
  });

  setUp(() {
    repo = _MockLibraryRepository();
    when(() => repo.watchScanProgress())
        .thenAnswer((_) => const Stream<ScanProgress>.empty());
    when(() => repo.getRecentlyPlayedIds()).thenAnswer((_) async => const []);
    when(() => repo.sortTracks(any(), any()))
        .thenAnswer((inv) async => inv.positionalArguments[0] as List<Track>);
    when(() => repo.buildSnapshot(any(), any())).thenAnswer((inv) async {
      final tracks = inv.positionalArguments[0] as List<Track>;
      return LibrarySnapshot(
        tracks: tracks,
        albums: const [],
        artists: const [],
        folders: const [],
      );
    });
  });

  LibraryBloc buildBloc() => LibraryBloc(
    checkPermission: CheckAudioPermissionUseCase(repo),
    requestPermission: RequestAudioPermissionUseCase(repo),
    openAppSettings: OpenAppSettingsUseCase(repo),
    scanLocalAudio: ScanLocalAudioUseCase(repo),
    groupCollections: GroupLibraryCollectionsUseCase(repo),
    libraryRepository: repo,
  );

  blocTest<LibraryBloc, LibraryState>(
    'emits permissionRequired when audio permission is not determined',
    build: () {
      when(() => repo.checkAudioPermission())
          .thenAnswer((_) async => AudioPermissionStatus.notDetermined);
      return buildBloc();
    },
    act: (bloc) => bloc.add(const LibraryInitialized()),
    expect: () => [
      const LibraryState(status: LibraryStatus.checkingPermission),
      const LibraryState(
        status: LibraryStatus.permissionRequired,
        permissionStatus: AudioPermissionStatus.notDetermined,
      ),
    ],
  );

  blocTest<LibraryBloc, LibraryState>(
    'emits empty state when MediaStore returns no audio files',
    build: () {
      when(() => repo.scanLocalAudio())
          .thenAnswer((_) async => const <Track>[]);
      return buildBloc();
    },
    act: (bloc) => bloc.add(const LibraryScanRequested()),
    expect: () => [
      const LibraryState(status: LibraryStatus.scanning, scannedCount: 0),
      isA<LibraryState>().having(
        (s) => s.status,
        'status',
        LibraryStatus.empty,
      ),
    ],
  );

  blocTest<LibraryBloc, LibraryState>(
    'emits scanFailed when MediaStore throws MediaScanException',
    build: () {
      when(() => repo.scanLocalAudio())
          .thenThrow(const MediaScanException('Query failed'));
      return buildBloc();
    },
    act: (bloc) => bloc.add(const LibraryScanRequested()),
    expect: () => [
      const LibraryState(status: LibraryStatus.scanning, scannedCount: 0),
      isA<LibraryState>()
          .having((s) => s.status, 'status', LibraryStatus.scanFailed)
          .having((s) => s.errorMessage, 'errorMessage', 'Query failed'),
    ],
  );

  test('SearchCubit filters local tracks accurately and clears cleanly', () {
    final cubit = SearchCubit();
    final tracks = [
      _sampleTrack('1', 'Midnight City', 'M83'),
      _sampleTrack('2', 'Blinding Lights', 'The Weeknd'),
    ];
    cubit.search(
      query: 'weeknd',
      allTracks: tracks,
      allAlbums: const [],
      allArtists: const [],
    );
    expect(cubit.state.tracks.length, 1);
    expect(cubit.state.tracks.first.id, '2');

    cubit.clear();
    expect(cubit.state.hasQuery, isFalse);
    expect(cubit.state.hasResults, isFalse);
    cubit.close();
  });
}
