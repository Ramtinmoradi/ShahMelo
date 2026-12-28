import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/app/router/app_router.dart';
import 'package:shahmelo/core/design_system/theme/app_theme.dart';
import 'package:shahmelo/core/di/service_locator.dart';
import 'package:shahmelo/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/library/presentation/bloc/library_bloc.dart';
import 'package:shahmelo/features/player/presentation/bloc/player_bloc.dart';
import 'package:shahmelo/features/playlists/presentation/bloc/playlist_bloc.dart';
import 'package:shahmelo/features/search/presentation/bloc/search_cubit.dart';
import 'package:shahmelo/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:shahmelo/features/sleep_timer/presentation/bloc/sleep_timer_cubit.dart';

class ShahmeloApp extends StatefulWidget {
  const ShahmeloApp({super.key});

  @override
  State<ShahmeloApp> createState() => _ShahmeloAppState();
}

class _ShahmeloAppState extends State<ShahmeloApp> {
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
        BlocProvider<PlayerBloc>(create: (_) => sl<PlayerBloc>()),
        BlocProvider<PlaylistBloc>(
          create: (_) => sl<PlaylistBloc>()..add(const PlaylistsLoaded()),
        ),
        BlocProvider<FavoritesCubit>(
          create: (_) => sl<FavoritesCubit>()..loadFavorites(),
        ),
        BlocProvider<SettingsCubit>(
          create: (_) => sl<SettingsCubit>()..loadSettings(),
        ),
        BlocProvider<SleepTimerCubit>(create: (_) => sl<SleepTimerCubit>()),
        BlocProvider<SearchCubit>(create: (_) => sl<SearchCubit>()),
      ],
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) {
          return MaterialApp.router(
            title: 'Shahmelo',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
