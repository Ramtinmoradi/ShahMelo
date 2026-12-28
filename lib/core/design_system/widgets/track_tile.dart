import 'package:material_ui/material_ui.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/artwork_widget.dart';
import 'package:shahmelo/core/design_system/widgets/selection_checkbox.dart';
import 'package:shahmelo/core/utils/duration_formatter.dart';

class TrackTile extends StatelessWidget {
  const TrackTile({
    super.key,
    required this.title,
    required this.artist,
    required this.duration,
    required this.onTap,
    this.contentUri,
    this.artworkCacheKey,
    this.artworkUri,
    this.artworkLoader,
    this.isPlaying = false,
    this.isUnavailable = false,
    this.trackIndex,
    this.showArtwork = true,
    this.showDivider = false,
    this.showDragHandle = false,
    this.dragHandleIndex,
    this.isSelected,
    this.onSelectionChanged,
    this.isFavorite,
    this.onFavoritePressed,
    this.onRemovePressed,
    this.onMorePressed,
  });

  final String title;
  final String artist;
  final Duration duration;
  final VoidCallback? onTap;
  final String? contentUri;
  final String? artworkCacheKey;
  final String? artworkUri;
  final ArtworkLoader? artworkLoader;
  final bool isPlaying;
  final bool isUnavailable;
  final int? trackIndex;
  final bool showArtwork;
  final bool showDivider;
  final bool showDragHandle;
  final int? dragHandleIndex;
  final bool? isSelected;
  final ValueChanged<bool>? onSelectionChanged;
  final bool? isFavorite;
  final VoidCallback? onFavoritePressed;
  final VoidCallback? onRemovePressed;
  final VoidCallback? onMorePressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;

    final Widget leading = _buildLeading(colors);

    return RepaintBoundary(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: isPlaying ? colors.surfaceSubtle : Colors.transparent,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: AppSpacing.trackRowMinHeight,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s12,
                    vertical: AppSpacing.s8,
                  ),
                  child: Row(
                    children: [
                      if (showDragHandle) ...[
                        _buildDragHandle(colors),
                        const SizedBox(width: AppSpacing.s8),
                      ],
                      leading,
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodyMedium.copyWith(
                                fontWeight: isPlaying
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: isUnavailable
                                    ? colors.textTertiary
                                    : colors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              isUnavailable ? '$artist · Unavailable' : artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelMedium.copyWith(
                                color: isUnavailable
                                    ? colors.textTertiary
                                    : colors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s8),
                      Text(
                        DurationFormatter.format(duration),
                        style: AppTypography.duration.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      if (onFavoritePressed != null)
                        IconButton(
                          onPressed: onFavoritePressed,
                          iconSize: 20,
                          tooltip: (isFavorite ?? false)
                              ? 'Remove from favorites'
                              : 'Add to favorites',
                          icon: Icon(
                            (isFavorite ?? false)
                                ? Icons.favorite_rounded
                                : Icons.favorite_border_rounded,
                            color: (isFavorite ?? false)
                                ? colors.accentCoral
                                : colors.iconSecondary,
                          ),
                        ),
                      if (isSelected != null && onSelectionChanged != null)
                        SelectionCheckbox(
                          selected: isSelected!,
                          onChanged: onSelectionChanged!,
                          semanticLabel: 'Select $title',
                        ),
                      if (onRemovePressed != null)
                        IconButton(
                          onPressed: onRemovePressed,
                          iconSize: 20,
                          tooltip: 'Remove $title',
                          icon: Icon(
                            Icons.close_rounded,
                            color: colors.iconSecondary,
                          ),
                        ),
                      if (onMorePressed != null)
                        IconButton(
                          onPressed: onMorePressed,
                          iconSize: 20,
                          tooltip: 'More options for $title',
                          icon: Icon(
                            Icons.more_vert_rounded,
                            color: colors.iconSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (showDivider)
            Divider(height: 1, thickness: 1, color: colors.divider),
        ],
      ),
    );
  }

  Widget _buildLeading(ShahmeloThemeExtension colors) {
    if (!showArtwork && trackIndex != null) {
      return SizedBox(
        width: AppSpacing.s32,
        height: AppSpacing.trackArtworkSize,
        child: Center(
          child: isPlaying
              ? Icon(Icons.equalizer_rounded, size: 20, color: colors.primary)
              : Text(
                  '$trackIndex',
                  style: AppTypography.duration.copyWith(
                    color: colors.textSecondary,
                    fontSize: 13,
                  ),
                ),
        ),
      );
    }

    return ArtworkWidget(
      contentUri: contentUri,
      cacheKey: artworkCacheKey,
      artworkUri: artworkUri,
      size: AppSpacing.trackArtworkSize,
      borderRadius: AppRadius.smRadius,
      loader: artworkLoader,
      showPlayingOverlay: isPlaying,
      placeholderIcon: isUnavailable
          ? Icons.music_off_rounded
          : Icons.music_note_rounded,
    );
  }

  Widget _buildDragHandle(ShahmeloThemeExtension colors) {
    final handle = SizedBox(
      width: 28,
      height: AppSpacing.minTouchTarget,
      child: Center(
        child: Icon(
          Icons.drag_handle_rounded,
          size: 20,
          color: colors.iconSecondary,
        ),
      ),
    );
    if (dragHandleIndex != null) {
      return ReorderableDragStartListener(
        index: dragHandleIndex!,
        child: handle,
      );
    }
    return handle;
  }
}
