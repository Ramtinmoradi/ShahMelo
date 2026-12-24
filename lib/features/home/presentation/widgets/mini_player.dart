import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/track_artwork.dart';
import '../../domain/entities/track.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({required this.track, super.key});

  final Track track;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLight = theme.brightness == Brightness.light;
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: isLight ? theme.colorScheme.surface : const Color(0xFF242424),
        borderRadius: BorderRadius.circular(AppRadius.player),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          TrackArtwork(asset: track.artwork, size: 40),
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
                  style: theme.textTheme.bodyMedium,
                ),
                Text(
                  track.artist,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: .6),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.pause,
              color: theme.colorScheme.onPrimary,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }
}
