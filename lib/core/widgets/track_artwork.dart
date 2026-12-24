import 'package:flutter/material.dart';

import '../constants/app_constants.dart';

class TrackArtwork extends StatelessWidget {
  const TrackArtwork({
    required this.asset,
    required this.size,
    this.radius = AppRadius.small,
    super.key,
  });

  final String asset;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => ColoredBox(
          color: Theme.of(context).colorScheme.secondary,
          child: Icon(Icons.music_note, size: size * .45),
        ),
      ),
    );
  }
}
