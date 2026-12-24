import 'package:flutter/services.dart';

class MediaStoreDataSource {
  MediaStoreDataSource({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('melora/media_store');

  final MethodChannel _channel;

  Future<List<Map<String, dynamic>>> queryAudioTracks() async {
    final result = await _channel.invokeMethod<List<dynamic>>(
      'queryAudioTracks',
    );
    return (result ?? const [])
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList(growable: false);
  }

  Future<Uint8List?> getAudioTrackArtwork(String contentUri) async {
    return _channel.invokeMethod<Uint8List>('getAudioTrackArtwork', {
      'contentUri': contentUri,
    });
  }
}
