import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:melora/app/router/app_router.dart';
import 'package:melora/core/design_system/theme/app_theme.dart';
import 'package:melora/core/di/service_locator.dart';
import 'package:melora/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:melora/features/library/domain/repositories/library_repository.dart';
import 'package:melora/features/library/presentation/bloc/library_bloc.dart';
import 'package:melora/features/player/presentation/bloc/player_bloc.dart';
import 'package:melora/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:melora/features/search/presentation/bloc/search_cubit.dart';
import 'package:melora/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:melora/features/sleep_timer/presentation/bloc/sleep_timer_cubit.dart';

class MeloraApp extends StatefulWidget {
  const MeloraApp({super.key});

  @override
  State<MeloraApp> createState() => _MeloraAppState();
}

class _MeloraAppState extends State<MeloraApp> {
  late final GoRouter _router = createAppRouter(
    libraryRepository: sl<LibraryRepository>(),
  );

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LibraryBloc>(
          create: (_) => sl<LibraryBloc>()..add(const LibraryInitialized()),
        ),
        BlocProvider<PlayerBloc>(
          create: (_) => sl<PlayerBloc>(),
        ),
        BlocProvider<PlaylistBloc>(
          create: (_) => sl<PlaylistBloc>()..add(const PlaylistsLoaded()),
        ),
        BlocProvider<FavoritesCubit>(
          create: (_) => sl<FavoritesCubit>()..loadFavorites(),
        ),
        BlocProvider<SettingsCubit>(
          create: (_) => sl<SettingsCubit>()..loadSettings(),
        ),
        BlocProvider<SleepTimerCubit>(
          create: (_) => sl<SleepTimerCubit>(),
        ),
        BlocProvider<SearchCubit>(
          create: (_) => sl<SearchCubit>(),
        ),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) {
          return MaterialApp.router(
            title: 'Melora',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            routerConfig: _router,
            builder: (context, child) => MaterialUiCompatibilityBridge(
              child: child ?? const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}
