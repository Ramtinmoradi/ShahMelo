import 'package:equatable/equatable.dart';

class ScanProgress extends Equatable {
  const ScanProgress({
    required this.scannedCount,
    required this.isScanning,
  });

  final int scannedCount;
  final bool isScanning;

  @override
  List<Object?> get props => [scannedCount, isScanning];
}
