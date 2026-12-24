import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/get_local_tracks.dart';
import 'music_library_cubit.dart';

class MusicLibraryProvider extends StatelessWidget {
  const MusicLibraryProvider({
    required this.getLocalTracks,
    required this.child,
    super.key,
  });

  final GetLocalTracks getLocalTracks;
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => MusicLibraryCubit(getLocalTracks),
    child: child,
  );
}
