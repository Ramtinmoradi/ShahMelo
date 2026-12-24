import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/track_artwork.dart';
import '../../../playback/domain/playback_repository.dart';
import '../../../playback/presentation/cubit/player_cubit.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PlayerCubit(getIt<PlaybackRepository>()),
      child: BlocBuilder<PlayerCubit, PlayerState>(
        builder: (context, state) {
          final item = state.mediaItem;
          if (item == null) return const SizedBox.shrink();
          return _MiniPlayerContent(item: item, isPlaying: state.isPlaying);
        },
      ),
    );
  }
}

class _MiniPlayerContent extends StatelessWidget {
  const _MiniPlayerContent({required this.item, required this.isPlaying});

  final MediaItem item;
  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final artwork =
        item.extras?['artworkAsset'] as String? ??
        'assets/artwork/artwork_0.jpeg';
    return GestureDetector(
      onTap: () => context.push('/now-playing'),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(AppRadius.player),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          children: [
            TrackArtwork(asset: artwork, size: 40),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    item.artist ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: .6),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => isPlaying
                  ? context.read<PlayerCubit>().pause()
                  : context.read<PlayerCubit>().play(),
              icon: Icon(isPlaying ? Icons.pause : Icons.play_arrow),
              tooltip: isPlaying ? 'Pause' : 'Play',
            ),
          ],
        ),
      ),
    );
  }
}
