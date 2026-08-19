import 'tape_model.dart';

enum CassetteDoorStatus {
  closed,
  opening,
  open,
  closing,
}

class CassetteDeckState {
  final CassetteDoorStatus doorStatus;
  final double doorAngle; // 0.0 (closed) to 1.0 (fully open ~60 deg)
  final TapeModel? currentTape;
  final bool isInserting;
  final bool isEjecting;
  final bool isSelectingFile;

  const CassetteDeckState({
    this.doorStatus = CassetteDoorStatus.closed,
    this.doorAngle = 0.0,
    this.currentTape,
    this.isInserting = false,
    this.isEjecting = false,
    this.isSelectingFile = false,
  });

  bool get isClosed => doorStatus == CassetteDoorStatus.closed;
  bool get isOpen => doorStatus == CassetteDoorStatus.open;
  bool get isDoorMoving => doorStatus == CassetteDoorStatus.opening || doorStatus == CassetteDoorStatus.closing;
  bool get hasTape => currentTape != null;

  CassetteDeckState copyWith({
    CassetteDoorStatus? doorStatus,
    double? doorAngle,
    TapeModel? currentTape,
    bool? isInserting,
    bool? isEjecting,
    bool? isSelectingFile,
    bool clearTape = false,
  }) {
    return CassetteDeckState(
      doorStatus: doorStatus ?? this.doorStatus,
      doorAngle: doorAngle ?? this.doorAngle,
      currentTape: clearTape ? null : (currentTape ?? this.currentTape),
      isInserting: isInserting ?? this.isInserting,
      isEjecting: isEjecting ?? this.isEjecting,
      isSelectingFile: isSelectingFile ?? this.isSelectingFile,
    );
  }
}
