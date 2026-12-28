import 'package:flutter/services.dart';
import 'package:shahmelo/core/error/exceptions.dart';
import 'package:shahmelo/core/platform/media_store_channel_contract.dart';

class ScanProgressEvent {
  const ScanProgressEvent({
    required this.scannedCount,
    required this.isScanning,
  });

  final int scannedCount;
  final bool isScanning;
}

class MediaStorePlatformAdapter {
  MediaStorePlatformAdapter({
    MethodChannel? methodChannel,
    EventChannel? progressChannel,
  }) : _methodChannel =
           methodChannel ??
           const MethodChannel(MediaStoreChannelContract.methodChannelName),
       _progressChannel =
           progressChannel ??
           const EventChannel(MediaStoreChannelContract.progressChannelName);

  final MethodChannel _methodChannel;
  final EventChannel _progressChannel;

  Future<String> checkAudioPermission() async {
    try {
      final result = await _methodChannel.invokeMethod<String>(
        MediaStoreChannelContract.checkAudioPermission,
      );
      return result ?? MediaStoreChannelContract.statusNotDetermined;
    } on PlatformException catch (ex) {
      throw MediaPermissionException(
        ex.message ?? 'Unable to check audio permission.',
        ex.code,
      );
    }
  }

  Future<String> requestAudioPermission() async {
    try {
      final result = await _methodChannel.invokeMethod<String>(
        MediaStoreChannelContract.requestAudioPermission,
      );
      return result ?? MediaStoreChannelContract.statusDenied;
    } on PlatformException catch (ex) {
      throw MediaPermissionException(
        ex.message ?? 'Unable to request audio permission.',
        ex.code,
      );
    }
  }

  Future<bool> openAppSettings() async {
    try {
      final result = await _methodChannel.invokeMethod<bool>(
        MediaStoreChannelContract.openAppSettings,
      );
      return result ?? false;
    } on PlatformException catch (ex) {
      throw MediaPermissionException(
        ex.message ?? 'Unable to open Android App Settings.',
        ex.code,
      );
    }
  }

  Future<List<Map<String, Object?>>> scanLocalAudio() async {
    try {
      final rawList = await _methodChannel.invokeListMethod<Object?>(
        MediaStoreChannelContract.scanLocalAudio,
      );
      if (rawList == null) return const [];
      return rawList
          .whereType<Map<Object?, Object?>>()
          .map(
            (entry) =>
                entry.map((key, value) => MapEntry(key.toString(), value)),
          )
          .toList(growable: false);
    } on PlatformException catch (ex) {
      if (ex.code == MediaStoreChannelContract.errorPermissionDenied) {
        throw MediaPermissionException(
          ex.message ?? 'Audio permission is required.',
          ex.code,
        );
      }
      throw MediaScanException(
        ex.message ?? 'Failed to scan local audio files.',
        ex.code,
      );
    }
  }

  Future<Uint8List?> readArtwork(
    String contentUri, {
    String? artworkUri,
  }) async {
    try {
      return await _methodChannel.invokeMethod<Uint8List>(
        MediaStoreChannelContract.readArtwork,
        {
          'contentUri': contentUri,
          if (artworkUri != null && artworkUri.trim().isNotEmpty)
            'artworkUri': artworkUri,
        },
      );
    } on PlatformException {
      return null;
    }
  }

  Future<bool> isUriReadable(String contentUri) async {
    try {
      final result = await _methodChannel.invokeMethod<bool>(
        MediaStoreChannelContract.isUriReadable,
        {'contentUri': contentUri},
      );
      return result ?? false;
    } on PlatformException {
      return false;
    }
  }

  Stream<ScanProgressEvent> watchScanProgress() {
    return _progressChannel.receiveBroadcastStream().map((event) {
      if (event is Map<Object?, Object?>) {
        final count = event['scannedCount'];
        final scanning = event['isScanning'];
        return ScanProgressEvent(
          scannedCount: count is int ? count : 0,
          isScanning: scanning is bool ? scanning : false,
        );
      }
      return const ScanProgressEvent(scannedCount: 0, isScanning: false);
    });
  }
}
