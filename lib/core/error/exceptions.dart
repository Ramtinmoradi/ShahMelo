sealed class AppException implements Exception {
  const AppException(this.message, [this.code]);

  final String message;
  final String? code;

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}

final class MediaPermissionException extends AppException {
  const MediaPermissionException(super.message, [super.code]);
}

final class MediaScanException extends AppException {
  const MediaScanException(super.message, [super.code]);
}

final class PlaybackException extends AppException {
  const PlaybackException(super.message, [super.code]);
}

final class DatabaseException extends AppException {
  const DatabaseException(super.message, [super.code]);
}
