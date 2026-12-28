import 'package:equatable/equatable.dart';

sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

final class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

final class MediaScanFailure extends Failure {
  const MediaScanFailure(super.message);
}

final class MediaUnavailableFailure extends Failure {
  const MediaUnavailableFailure(super.message);
}

final class PlaybackFailure extends Failure {
  const PlaybackFailure(super.message);
}

final class DatabaseFailure extends Failure {
  const DatabaseFailure(super.message);
}

final class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
