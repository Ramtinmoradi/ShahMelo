import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:shahmelo/app/router/app_routes.dart';
import 'package:shahmelo/core/design_system/spacing/app_spacing.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';
import 'package:shahmelo/core/design_system/typography/app_typography.dart';
import 'package:shahmelo/features/library/domain/repositories/library_repository.dart';
import 'package:shahmelo/features/player/presentation/widgets/mini_player.dart';

class BottomNavigationShell extends StatelessWidget {
  const BottomNavigationShell({
    super.key,
    required this.child,
    required this.libraryRepository,
  });

  final Widget child;
  final LibraryRepository libraryRepository;

  int _selectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    if (location.startsWith(AppRoutes.library) ||
        location.startsWith('/albums') ||
        location.startsWith('/artists') ||
        location.startsWith('/folders')) {
      return 1;
    }
    if (location.startsWith(AppRoutes.playlists) ||
        location.startsWith(AppRoutes.favorites)) {
      return 2;
    }
    if (location.startsWith(AppRoutes.settings)) {
      return 3;
    }
    return 0;
  }

  void _onDestinationTap(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go(AppRoutes.home);
      case 1:
        context.go(AppRoutes.library);
      case 2:
        context.go(AppRoutes.playlists);
      case 3:
        context.go(AppRoutes.settings);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
    final selectedIndex = _selectedIndex(context);

    const destinations = <_NavItem>[
      _NavItem(
        label: 'Home',
        icon: Icons.home_outlined,
        selectedIcon: Icons.home_rounded,
      ),
      _NavItem(
        label: 'Library',
        icon: Icons.library_music_outlined,
        selectedIcon: Icons.library_music_rounded,
      ),
      _NavItem(
        label: 'Playlists',
        icon: Icons.queue_music_outlined,
        selectedIcon: Icons.queue_music_rounded,
      ),
      _NavItem(
        label: 'Settings',
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings_rounded,
      ),
    ];

    return Scaffold(
      body: child,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MiniPlayer(libraryRepository: libraryRepository),
          Divider(height: 1, thickness: 1, color: colors.divider),
          Container(
            color: colors.surface,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s8,
                ),
                child: Row(
                  children: List.generate(destinations.length, (index) {
                    final item = destinations[index];
                    final isSelected = index == selectedIndex;
                    final color = isSelected
                        ? colors.navSelected
                        : colors.navUnselected;
                    return Expanded(
                      child: InkWell(
                        onTap: () => _onDestinationTap(context, index),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.s4,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isSelected ? item.selectedIcon : item.icon,
                                size: 22,
                                color: color,
                              ),
                              const SizedBox(height: AppSpacing.s4),
                              Text(
                                item.label,
                                style: AppTypography.labelMedium.copyWith(
                                  color: color,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}
