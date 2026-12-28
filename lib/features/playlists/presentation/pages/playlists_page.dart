import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/app/router/app_routes.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/app_buttons.dart';
import 'package:shahmelo/core/utils/duration_formatter.dart';
import 'package:shahmelo/features/favorites/presentation/bloc/favorites_cubit.dart';
import 'package:shahmelo/features/playlists/presentation/bloc/playlist_bloc.dart';

class PlaylistsPage extends StatelessWidget {
  const PlaylistsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    final favCount = context.watch<FavoritesCubit>().state.favoriteIds.length;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
                child: Row(
                  children: [
                    Text(
                      'Playlists',
                      style: AppTypography.headlineLarge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    AppIconButton(
                      icon: Icons.add_rounded,
                      tooltip: 'Create playlist',
                      onPressed: () => context.push(AppRoutes.createPlaylist),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: BlocBuilder<PlaylistBloc, PlaylistState>(
                  builder: (context, state) {
                    return ListView(
                      children: [
                        Material(
                          color: colors.surface,
                          borderRadius: AppRadius.mdRadius,
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(
                              AppSpacing.s12,
                            ),
                            leading: Container(
                              width: AppSpacing.s48,
                              height: AppSpacing.s48,
                              decoration: BoxDecoration(
                                color: colors.accentCoral.withValues(alpha: 0.14),
                                borderRadius: AppRadius.smRadius,
                              ),
                              child: Icon(
                                Icons.favorite_border_rounded,
                                color: colors.accentCoral,
                              ),
                            ),
                            title: Text(
                              'Favorites',
                              style: AppTypography.titleMedium.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              '$favCount tracks',
                              style: AppTypography.duration.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            trailing: Icon(
                              Icons.chevron_right_rounded,
                              color: colors.iconSecondary,
                            ),
                            onTap: () => context.push(AppRoutes.favorites),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s16),
                        if (state.playlists.isEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.s24),
                            child: Column(
                              children: [
                                Text(
                                  'No custom playlists yet',
                                  style: AppTypography.titleMedium.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s8),
                                Text(
                                  'Group your local songs into playlists stored offline on your device.',
                                  textAlign: TextAlign.center,
                                  style: AppTypography.bodyRegular.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s16),
                                PrimaryButton(
                                  label: 'Create playlist',
                                  icon: Icons.add_rounded,
                                  onPressed: () =>
                                      context.push(AppRoutes.createPlaylist),
                                ),
                              ],
                            ),
                          )
                        else
                          Material(
                            color: colors.surface,
                            borderRadius: AppRadius.mdRadius,
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              children: List.generate(state.playlists.length, (
                                i,
                              ) {
                                final playlist = state.playlists[i];
                                return Column(
                                  children: [
                                    ListTile(
                                      contentPadding: const EdgeInsets.all(
                                        AppSpacing.s12,
                                      ),
                                      leading: Container(
                                        width: AppSpacing.s48,
                                        height: AppSpacing.s48,
                                        decoration: BoxDecoration(
                                          color: colors.surfaceSubtle,
                                          borderRadius: AppRadius.smRadius,
                                        ),
                                        child: Icon(
                                          Icons.queue_music_rounded,
                                          color: colors.iconPrimary,
                                        ),
                                      ),
                                      title: Text(
                                        playlist.name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.titleMedium
                                            .copyWith(
                                              color: colors.textPrimary,
                                            ),
                                      ),
                                      subtitle: Text(
                                        '${playlist.trackCount} tracks · ${DurationFormatter.formatTotalLabel(playlist.totalDuration)}',
                                        style: AppTypography.duration.copyWith(
                                          color: colors.textSecondary,
                                        ),
                                      ),
                                      trailing: Icon(
                                        Icons.chevron_right_rounded,
                                        color: colors.iconSecondary,
                                      ),
                                      onTap: () => context.push(
                                        AppRoutes.playlistDetailPath(
                                          playlist.id,
                                        ),
                                      ),
                                    ),
                                    if (i < state.playlists.length - 1)
                                      Divider(color: colors.divider, height: 1),
                                  ],
                                );
                              }),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
