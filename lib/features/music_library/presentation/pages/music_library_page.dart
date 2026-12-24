import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../cubit/music_library_cubit.dart';
import '../cubit/music_library_state.dart';
import '../widgets/library_content.dart';

class MusicLibraryPage extends StatelessWidget {
  const MusicLibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: [
          IconButton(
            onPressed: () => context.read<MusicLibraryCubit>().scan(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Rescan music',
          ),
        ],
      ),
      body: BlocBuilder<MusicLibraryCubit, MusicLibraryState>(
        builder: (context, state) {
          switch (state.status) {
            case MusicLibraryStatus.success:
              return LibraryContent(tracks: state.tracks);
            case MusicLibraryStatus.scanning:
            case MusicLibraryStatus.requestingPermission:
              return const Center(child: CircularProgressIndicator());
            case MusicLibraryStatus.empty:
              return _MessageState(
                icon: Icons.library_music_outlined,
                title: 'No music found',
                action: 'Scan again',
                onPressed: () => context.read<MusicLibraryCubit>().scan(),
              );
            case MusicLibraryStatus.permissionDenied:
              return _MessageState(
                icon: Icons.lock_outline,
                title: 'Music access is required',
                action: 'Allow access',
                onPressed: () => context.read<MusicLibraryCubit>().scan(),
              );
            case MusicLibraryStatus.permanentlyDenied:
              return _MessageState(
                icon: Icons.settings_outlined,
                title: 'Music access is disabled',
                action: 'Open settings',
                onPressed: () =>
                    context.read<MusicLibraryCubit>().openSettings(),
              );
            case MusicLibraryStatus.failure:
              return _MessageState(
                icon: Icons.error_outline,
                title: 'Could not scan music',
                action: 'Try again',
                onPressed: () => context.read<MusicLibraryCubit>().scan(),
              );
            case MusicLibraryStatus.initial:
            case MusicLibraryStatus.permissionRequired:
              return _MessageState(
                icon: Icons.library_music_outlined,
                title: 'Discover music on this device',
                action: 'Scan music',
                onPressed: () => context.read<MusicLibraryCubit>().scan(),
              );
          }
        },
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.title,
    required this.action,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: onPressed, child: Text(action)),
          ],
        ),
      ),
    );
  }
}
