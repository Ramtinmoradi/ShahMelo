import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../domain/usecases/get_local_tracks.dart';
import 'music_library_state.dart';

class MusicLibraryCubit extends Cubit<MusicLibraryState> {
  MusicLibraryCubit(this.getLocalTracks) : super(const MusicLibraryState());

  final GetLocalTracks getLocalTracks;
  bool _isScanning = false;

  Future<void> scan() async {
    if (_isScanning) return;
    _isScanning = true;
    emit(state.copyWith(status: MusicLibraryStatus.requestingPermission));
    try {
      final permission = await Permission.audio.status;
      if (!permission.isGranted) {
        final result = await Permission.audio.request();
        if (result.isPermanentlyDenied) {
          emit(state.copyWith(status: MusicLibraryStatus.permanentlyDenied));
          return;
        }
        if (!result.isGranted) {
          emit(state.copyWith(status: MusicLibraryStatus.permissionDenied));
          return;
        }
      }
      emit(state.copyWith(status: MusicLibraryStatus.scanning));
      final tracks = await getLocalTracks();
      emit(
        state.copyWith(
          status: tracks.isEmpty
              ? MusicLibraryStatus.empty
              : MusicLibraryStatus.success,
          tracks: tracks,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: MusicLibraryStatus.failure,
          message: error.toString(),
        ),
      );
    } finally {
      _isScanning = false;
    }
  }

  Future<void> openSettings() async {
    await openAppSettings();
  }
}
