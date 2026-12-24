import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/pages/home_page.dart';
import '../../features/music_library/presentation/cubit/music_library_cubit.dart';
import '../../features/music_library/presentation/pages/music_library_page.dart';
import '../../features/playback/presentation/pages/now_playing_page.dart';
import '../../features/playback/presentation/pages/queue_page.dart';
import '../di/injection.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomePage()),
    GoRoute(
      path: '/library',
      builder: (context, state) => BlocProvider(
        create: (_) => MusicLibraryCubit(getIt())..scan(),
        child: const MusicLibraryPage(),
      ),
    ),
    GoRoute(
      path: '/now-playing',
      builder: (context, state) => const NowPlayingPage(),
    ),
    GoRoute(path: '/queue', builder: (context, state) => const QueuePage()),
  ],
);
