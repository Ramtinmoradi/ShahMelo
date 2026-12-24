import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_chip.dart';

class LibrarySection extends StatelessWidget {
  const LibrarySection({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.95,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: const [
        AppChip(icon: Icons.music_note, label: 'All songs', value: '148'),
        AppChip(icon: Icons.album_outlined, label: 'Albums', value: '24'),
        AppChip(icon: Icons.person_outline, label: 'Artists', value: '19'),
        AppChip(icon: Icons.folder_outlined, label: 'Folders', value: '6'),
      ],
    );
  }
}
