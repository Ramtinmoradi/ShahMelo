import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/track_artwork.dart';
import '../../domain/playback_repository.dart';
import '../cubit/player_cubit.dart';

class NowPlayingPage extends StatelessWidget {
  const NowPlayingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PlayerCubit(getIt<PlaybackRepository>()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Now Playing'),
          actions: [
            IconButton(
              onPressed: () => context.push('/queue'),
              icon: const Icon(Icons.queue_music),
              tooltip: 'Up next',
            ),
          ],
        ),
        body: BlocBuilder<PlayerCubit, PlayerState>(
          builder: (context, state) {
            final item = state.mediaItem;
            if (item == null) {
              return const Center(child: Text('Nothing is playing'));
            }
            final artwork =
                item.extras?['artworkAsset'] as String? ??
                'assets/artwork/artwork_0.jpeg';
            final position = state.playbackState?.position ?? Duration.zero;
            final duration = item.duration ?? Duration.zero;
            final maximum = duration.inMilliseconds.toDouble().clamp(
              1.0,
              double.infinity,
            );
            final sliderValue = position.inMilliseconds.toDouble().clamp(
              0.0,
              maximum,
            );
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: [
                  const Spacer(),
                  TrackArtwork(asset: artwork, size: 280),
                  const SizedBox(height: AppSpacing.xl),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      item.title,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(item.artist ?? ''),
                  ),
                  Slider(
                    value: sliderValue,
                    max: maximum,
                    onChanged: (value) => context.read<PlayerCubit>().seek(
                      Duration(milliseconds: value.round()),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () => context.read<PlayerCubit>().select(
                          (state.playbackState?.queueIndex ?? 1) - 1,
                        ),
                        icon: const Icon(Icons.skip_previous),
                      ),
                      IconButton(
                        onPressed: state.isPlaying
                            ? context.read<PlayerCubit>().pause
                            : context.read<PlayerCubit>().play,
                        icon: Icon(
                          state.isPlaying
                              ? Icons.pause_circle
                              : Icons.play_circle,
                          size: 56,
                        ),
                      ),
                      IconButton(
                        onPressed: () => context.read<PlayerCubit>().select(
                          (state.playbackState?.queueIndex ?? -1) + 1,
                        ),
                        icon: const Icon(Icons.skip_next),
                      ),
                    ],
                  ),
                  const Spacer(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
