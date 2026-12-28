import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:melora/features/player/domain/repositories/player_repository.dart';

class SleepTimerState extends Equatable {
  const SleepTimerState({
    this.isActive = false,
    this.selectedDuration = const Duration(minutes: 15),
    this.remaining = Duration.zero,
    this.stopAfterCurrentTrack = false,
  });

  final bool isActive;
  final Duration selectedDuration;
  final Duration remaining;
  final bool stopAfterCurrentTrack;

  double get progressFraction {
    if (!isActive || selectedDuration.inSeconds <= 0) return 0;
    return (remaining.inSeconds / selectedDuration.inSeconds).clamp(0.0, 1.0);
  }

  SleepTimerState copyWith({
    bool? isActive,
    Duration? selectedDuration,
    Duration? remaining,
    bool? stopAfterCurrentTrack,
  }) {
    return SleepTimerState(
      isActive: isActive ?? this.isActive,
      selectedDuration: selectedDuration ?? this.selectedDuration,
      remaining: remaining ?? this.remaining,
      stopAfterCurrentTrack:
          stopAfterCurrentTrack ?? this.stopAfterCurrentTrack,
    );
  }

  @override
  List<Object?> get props => [
        isActive,
        selectedDuration,
        remaining,
        stopAfterCurrentTrack,
      ];
}

class SleepTimerCubit extends Cubit<SleepTimerState> {
  SleepTimerCubit({required PlayerRepository playerRepository})
      : _playerRepository = playerRepository,
        super(const SleepTimerState());

  final PlayerRepository _playerRepository;
  Timer? _ticker;
  DateTime? _endsAt;

  void selectPreset(Duration duration) {
    emit(state.copyWith(selectedDuration: duration));
  }

  void toggleStopAfterCurrentTrack(bool enabled) {
    _playerRepository.setStopAfterCurrentTrack(enabled);
    emit(state.copyWith(stopAfterCurrentTrack: enabled));
  }

  void startTimer([Duration? overrideDuration]) {
    final target = overrideDuration ?? state.selectedDuration;
    if (target <= Duration.zero) return;

    _ticker?.cancel();
    _endsAt = DateTime.now().add(target);
    emit(
      state.copyWith(
        isActive: true,
        selectedDuration: target,
        remaining: target,
      ),
    );

    _ticker = Timer.periodic(const Duration(seconds: 1), (_) async {
      final endsAt = _endsAt;
      if (endsAt == null) return;
      final remaining = endsAt.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        _ticker?.cancel();
        _ticker = null;
        _endsAt = null;
        await _playerRepository.pause();
        emit(state.copyWith(isActive: false, remaining: Duration.zero));
      } else {
        emit(state.copyWith(remaining: remaining));
      }
    });
  }

  void cancelTimer() {
    _ticker?.cancel();
    _ticker = null;
    _endsAt = null;
    _playerRepository.setStopAfterCurrentTrack(false);
    emit(
      state.copyWith(
        isActive: false,
        remaining: Duration.zero,
        stopAfterCurrentTrack: false,
      ),
    );
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
