import 'package:audio_service/audio_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/playback_repository.dart';
import '../cubit/player_cubit.dart';

class QueuePage extends StatelessWidget {
  const QueuePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => PlayerCubit(getIt<PlaybackRepository>()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Up Next'),
          actions: [
            IconButton(
              onPressed: () => context.read<PlayerCubit>().setShuffle(
                AudioServiceShuffleMode.all,
              ),
              icon: const Icon(Icons.shuffle),
              tooltip: 'Shuffle',
            ),
            IconButton(
              onPressed: () => context.read<PlayerCubit>().setRepeat(
                AudioServiceRepeatMode.all,
              ),
              icon: const Icon(Icons.repeat),
              tooltip: 'Repeat all',
            ),
          ],
        ),
        body: BlocBuilder<PlayerCubit, PlayerState>(
          builder: (context, state) {
            if (state.queue.isEmpty) {
              return const Center(child: Text('Queue is empty'));
            }
            final current = state.playbackState?.queueIndex;
            return ReorderableListView.builder(
              padding: const EdgeInsets.all(AppSpacing.xl),
              itemCount: state.queue.length,
              onReorder: (oldIndex, newIndex) {
                if (newIndex > oldIndex) newIndex -= 1;
                context.read<PlayerCubit>().move(oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final item = state.queue[index];
                return ListTile(
                  key: ValueKey(item.id),
                  selected: current == index,
                  title: Text(item.title),
                  subtitle: Text(item.artist ?? ''),
                  trailing: IconButton(
                    onPressed: () => context.read<PlayerCubit>().remove(index),
                    icon: const Icon(Icons.close),
                    tooltip: 'Remove from queue',
                  ),
                  onTap: () => context.read<PlayerCubit>().select(index),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
