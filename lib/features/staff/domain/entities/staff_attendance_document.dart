import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';

/// La pièce jointe d'une justification (un certificat), sans ses octets.
class StaffAttendanceDocument extends Equatable {
  final String id;
  final String attendanceId;

  /// Nom d'origine ; `null` pour une numérisation.
  final String? fileName;
  final String mimeType;
  final int sizeBytes;
  final RecordSyncState syncState;

  const StaffAttendanceDocument({
    required this.id,
    required this.attendanceId,
    required this.mimeType,
    required this.sizeBytes,
    required this.syncState,
    this.fileName,
  });

  @override
  List<Object?> get props => [
    id,
    attendanceId,
    fileName,
    mimeType,
    sizeBytes,
    syncState,
  ];
}
