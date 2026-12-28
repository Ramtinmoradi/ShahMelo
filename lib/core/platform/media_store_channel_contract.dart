abstract final class MediaStoreChannelContract {
  static const String methodChannelName = 'shahmelo/media_store';
  static const String progressChannelName = 'shahmelo/media_store/scan_progress';

  static const String checkAudioPermission = 'checkAudioPermission';
  static const String requestAudioPermission = 'requestAudioPermission';
  static const String openAppSettings = 'openAppSettings';
  static const String scanLocalAudio = 'scanLocalAudio';
  static const String readArtwork = 'readArtwork';
  static const String isUriReadable = 'isUriReadable';

  static const String statusGranted = 'granted';
  static const String statusNotDetermined = 'not_determined';
  static const String statusDenied = 'denied';
  static const String statusPermanentlyDenied = 'permanently_denied';

  static const String errorPermissionDenied = 'PERMISSION_DENIED';
  static const String errorScanFailed = 'SCAN_FAILED';
}
