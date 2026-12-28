import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/core/design_system/widgets/app_buttons.dart';
import 'package:shahmelo/core/design_system/widgets/track_tile.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/library/presentation/bloc/library_bloc.dart';
import 'package:shahmelo/features/playlists/presentation/bloc/playlist_bloc.dart';

class CreatePlaylistPage extends StatefulWidget {
  const CreatePlaylistPage({super.key, required this.libraryRepository});

  final LibraryRepository libraryRepository;

  @override
  State<CreatePlaylistPage> createState() => _CreatePlaylistPageState();
}

class _CreatePlaylistPageState extends State<CreatePlaylistPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _selectedIds = <String>{};
  String? _validationError;

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _save(BuildContext context) {
    final allTracks = context.read<LibraryBloc>().state.tracks;
    final selectedTracks = allTracks
        .where((t) => _selectedIds.contains(t.id))
        .toList(growable: false);
    final error = PlaylistBloc.validatePlaylistInput(
      name: _nameController.text,
      selectedTrackCount: selectedTracks.length,
    );
    if (error != null) {
      setState(() => _validationError = error);
      return;
    }

    context.read<PlaylistBloc>().add(
      PlaylistCreated(
        name: _nameController.text.trim(),
        tracks: selectedTracks,
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    final allTracks = context.watch<LibraryBloc>().state.tracks;
    final query = _searchController.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? allTracks
        : allTracks
              .where(
                (t) =>
                    t.title.toLowerCase().contains(query) ||
                    t.artist.toLowerCase().contains(query),
              )
              .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 80,
        leading: TextButton(
          onPressed: () => context.pop(),
          child: Text(
            'Cancel',
            style: AppTypography.bodyMedium.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ),
        title: const Text('New playlist'),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s12),
            child: PrimaryButton(
              label: 'Save',
              onPressed: () => _save(context),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.s8),
            Text(
              'Playlist name',
              style: AppTypography.labelMedium.copyWith(
                color: colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.s8),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'Evening Ambient'),
              onChanged: (_) {
                if (_validationError != null) {
                  setState(() => _validationError = null);
                }
              },
            ),
            if (_validationError != null) ...[
              const SizedBox(height: AppSpacing.s8),
              Text(
                _validationError!,
                style: AppTypography.labelMedium.copyWith(
                  color: colors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.s20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Select songs',
                  style: AppTypography.titleMedium.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
                Text(
                  '${_selectedIds.length} selected',
                  style: AppTypography.duration.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.s8),
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search local songs...',
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: colors.iconSecondary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s12),
            Expanded(
              child: Material(
                color: colors.surface,
                borderRadius: AppRadius.mdRadius,
                clipBehavior: Clip.antiAlias,
                child: ListView.builder(
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final track = filtered[index];
                    final isSelected = _selectedIds.contains(track.id);
                    return TrackTile(
                      title: track.title,
                      artist: track.artist,
                      duration: track.duration,
                      contentUri: track.contentUri,
                      artworkLoader: widget.libraryRepository.loadArtwork,
                      isSelected: isSelected,
                      showDivider: index < filtered.length - 1,
                      onTap: () {
                        setState(() {
                          if (isSelected) {
                            _selectedIds.remove(track.id);
                          } else {
                            _selectedIds.add(track.id);
                          }
                          _validationError = null;
                        });
                      },
                      onSelectionChanged: (checked) {
                        setState(() {
                          if (checked) {
                            _selectedIds.add(track.id);
                          } else {
                            _selectedIds.remove(track.id);
                          }
                          _validationError = null;
                        });
                      },
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s16),
          ],
        ),
      ),
    );
  }
}
