import 'dart:collection';
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:shahmelo/core/design_system/radius/app_radius.dart';
import 'package:shahmelo/core/design_system/theme/shahmelo_theme_extension.dart';

typedef ArtworkLoader = Future<Uint8List?> Function(
  String contentUri, {
  String? artworkUri,
});

class ArtworkWidget extends StatefulWidget {
  const ArtworkWidget({
    super.key,
    required this.contentUri,
    required this.size,
    this.cacheKey,
    this.artworkUri,
    this.borderRadius = AppRadius.smRadius,
    this.loader,
    this.showPlayingOverlay = false,
    this.placeholderIcon = Icons.music_note_rounded,
  });

  final String? contentUri;
  final String? cacheKey;
  final String? artworkUri;
  final double size;
  final BorderRadius borderRadius;
  final ArtworkLoader? loader;
  final bool showPlayingOverlay;
  final IconData placeholderIcon;

  @override
  State<ArtworkWidget> createState() => _ArtworkWidgetState();
}

class _ArtworkWidgetState extends State<ArtworkWidget> {
  static const int _maxCacheEntries = 96;
  static const int _maxCacheBytes = 20 * 1024 * 1024;

  static final LinkedHashMap<String, Uint8List> _memoryCache =
      LinkedHashMap<String, Uint8List>();
  static final Map<String, Future<Uint8List?>> _pendingLoads =
      <String, Future<Uint8List?>>{};
  static final LinkedHashMap<String, DateTime> _failedCache =
      LinkedHashMap<String, DateTime>();
  static const int _maxFailedEntries = 256;
  static const Duration _failureCacheDuration = Duration(seconds: 30);
  static int _memoryCacheBytes = 0;

  Uint8List? _bytes;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant ArtworkWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.contentUri != widget.contentUri ||
        oldWidget.artworkUri != widget.artworkUri ||
        oldWidget.cacheKey != widget.cacheKey) {
      _bytes = null;
      _load();
    }
  }

  String _effectiveCacheKey(String uri) {
    final key = widget.cacheKey?.trim();
    if (key != null && key.isNotEmpty) return key;
    final artworkUri = widget.artworkUri?.trim();
    return artworkUri == null || artworkUri.isEmpty ? uri : artworkUri;
  }

  Future<void> _load() async {
    final uri = widget.contentUri;
    final loader = widget.loader;
    if (uri == null || uri.isEmpty || loader == null) {
      if (mounted && _bytes != null) setState(() => _bytes = null);
      return;
    }

    final key = _effectiveCacheKey(uri);
    final cached = _memoryCache.remove(key);
    if (cached != null) {
      _memoryCache[key] = cached;
      if (mounted &&
          widget.contentUri == uri &&
          _effectiveCacheKey(uri) == key) {
        setState(() => _bytes = cached);
      }
      return;
    }

    final failedAt = _failedCache.remove(key);
    if (failedAt != null &&
        DateTime.now().difference(failedAt) < _failureCacheDuration) {
      _failedCache[key] = failedAt;
      return;
    }

    final pending = _pendingLoads.putIfAbsent(
      key,
      () async => await loader(uri, artworkUri: widget.artworkUri),
    );
    Uint8List? result;
    try {
      result = await pending;
    } catch (_) {
      result = null;
    } finally {
      _pendingLoads.removeWhere(
        (pendingKey, value) => pendingKey == key && identical(value, pending),
      );
    }

    if (result != null && result.isNotEmpty) {
      _failedCache.remove(key);
      _cacheArtwork(key, result);
    } else {
      _rememberFailure(key);
    }
    if (mounted && widget.contentUri == uri && _effectiveCacheKey(uri) == key) {
      setState(() => _bytes = result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.shahmeloColors;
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
                cacheWidth:
                    (widget.size * MediaQuery.devicePixelRatioOf(context))
                        .round()
                        .clamp(1, 1024)
                        .toInt(),
                cacheHeight:
                    (widget.size * MediaQuery.devicePixelRatioOf(context))
                        .round()
                        .clamp(1, 1024)
                        .toInt(),
                gaplessPlayback: true,
                errorBuilder: (_, __, ___) {
                  final uri = widget.contentUri;
                  if (uri != null) {
                    final key = _effectiveCacheKey(uri);
                    _removeCachedArtwork(key);
                    _rememberFailure(key);
                  }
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

  static void _cacheArtwork(String uri, Uint8List bytes) {
    final previous = _memoryCache.remove(uri);
    if (previous != null) {
      _memoryCacheBytes -= previous.lengthInBytes;
    }

    _memoryCache[uri] = bytes;
    _memoryCacheBytes += bytes.lengthInBytes;

    while (_memoryCache.length > _maxCacheEntries ||
        _memoryCacheBytes > _maxCacheBytes) {
      final oldestKey = _memoryCache.keys.first;
      _removeCachedArtwork(oldestKey);
    }
  }

  static void _removeCachedArtwork(String uri) {
    final removed = _memoryCache.remove(uri);
    if (removed != null) {
      _memoryCacheBytes -= removed.lengthInBytes;
    }
  }

  static void _rememberFailure(String key) {
    _failedCache.remove(key);
    _failedCache[key] = DateTime.now();
    while (_failedCache.length > _maxFailedEntries) {
      _failedCache.remove(_failedCache.keys.first);
    }
  }

  Widget _buildPlaceholder(ShahmeloThemeExtension colors) {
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
