import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:melora/core/design_system/radius/app_radius.dart';
import 'package:melora/core/design_system/theme/melora_theme_extension.dart';

typedef ArtworkLoader = Future<Uint8List?> Function(String contentUri);

class ArtworkWidget extends StatefulWidget {
  const ArtworkWidget({
    super.key,
    required this.contentUri,
    required this.size,
    this.borderRadius = AppRadius.smRadius,
    this.loader,
    this.showPlayingOverlay = false,
    this.placeholderIcon = Icons.music_note_rounded,
  });

  final String? contentUri;
  final double size;
  final BorderRadius borderRadius;
  final ArtworkLoader? loader;
  final bool showPlayingOverlay;
  final IconData placeholderIcon;

  @override
  State<ArtworkWidget> createState() => _ArtworkWidgetState();
}

class _ArtworkWidgetState extends State<ArtworkWidget> {
  static final Map<String, Uint8List?> _memoryCache = <String, Uint8List?>{};
  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ArtworkWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contentUri != widget.contentUri) {
      _load();
    }
  }

  Future<void> _load() async {
    final uri = widget.contentUri;
    final loader = widget.loader;
    if (uri == null || uri.isEmpty || loader == null) {
      if (mounted && _bytes != null) setState(() => _bytes = null);
      return;
    }

    if (_memoryCache.containsKey(uri)) {
      if (mounted) setState(() => _bytes = _memoryCache[uri]);
      return;
    }

    Uint8List? result;
    try {
      result = await loader(uri);
    } catch (_) {
      result = null;
    }
    if (result != null && result.isNotEmpty) {
      _memoryCache[uri] = result;
    }
    if (mounted && widget.contentUri == uri) {
      setState(() => _bytes = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.meloraColors;
    final bytes = _bytes;

    return ClipRRect(
      borderRadius: widget.borderRadius,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (bytes != null && bytes.isNotEmpty)
              Image.memory(
                bytes,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, __, ___) {
                  final uri = widget.contentUri;
                  if (uri != null) _memoryCache.remove(uri);
                  return _buildPlaceholder(colors);
                },
              )
            else
              _buildPlaceholder(colors),
            if (widget.showPlayingOverlay)
              Container(
                color: Colors.black.withValues(alpha: 0.45),
                alignment: Alignment.center,
                child: const _EqualizerIndicator(color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(MeloraThemeExtension colors) {
    return Container(
      color: colors.surfaceSubtle,
      alignment: Alignment.center,
      child: Icon(
        widget.placeholderIcon,
        size: (widget.size * 0.42).clamp(16, 64),
        color: colors.iconSecondary,
      ),
    );
  }
}

class _EqualizerIndicator extends StatelessWidget {
  const _EqualizerIndicator({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _bar(color, 8),
        const SizedBox(width: 2),
        _bar(color, 14),
        const SizedBox(width: 2),
        _bar(color, 10),
      ],
    );
  }

  Widget _bar(Color color, double height) {
    return Container(
      width: 3,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(1.5),
      ),
    );
  }
}
