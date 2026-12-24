import 'package:flutter/material.dart';

import '../../../../app/di/injection.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/track_artwork.dart';
import '../../domain/entities/track.dart';
import '../../../playback/domain/playback_repository.dart';

class LibraryContent extends StatelessWidget {
  const LibraryContent({required this.tracks, super.key});

  final List<Track> tracks;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.sm,
        AppSpacing.xl,
        AppSpacing.xxl,
      ),
      itemCount: tracks.length,
      separatorBuilder: (_, index) =>
          Divider(color: Theme.of(context).dividerColor, height: 1),
      itemBuilder: (context, index) {
        final track = tracks[index];
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () =>
                getIt<PlaybackRepository>().playTracks(tracks, index: index),
            child: SizedBox(
              height: 64,
              child: Row(
                children: [
                  TrackArtwork(
                    asset:
                        track.artworkAsset ?? 'assets/artwork/artwork_0.jpeg',
                    size: 40,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          track.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        Text(
                          track.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface
                                    .withValues(alpha: .6),
                              ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    track.duration,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
