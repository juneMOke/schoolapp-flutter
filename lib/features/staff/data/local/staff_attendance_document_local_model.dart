import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/staff/data/sync/staff_attendance_document_dto.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_attendance_document.dart';

/// Une ligne de `staff_attendance_documents`.
class StaffAttendanceDocumentLocalModel {
  final Map<String, Object?> row;

  const StaffAttendanceDocumentLocalModel(this.row);

  static const String table = 'staff_attendance_documents';

  static Map<String, Object?> columns(
    StaffAttendanceDocumentDto dto, {
    required String schoolId,
    required int nowMs,
    RecordSyncState state = RecordSyncState.synced,
  }) => {
    'id': dto.id,
    'school_id': schoolId,
    'attendance_id': dto.attendanceId,
    'staff_member_id': dto.staffMemberId,
    'work_date': dto.workDate,
    'file_name': dto.fileName,
    'mime_type': dto.mimeType,
    'size_bytes': dto.sizeBytes,
    'sha256': dto.sha256,
    'removal_pending': 0,
    'version': dto.version,
    'server_updated_at': dto.serverUpdatedAt,
    'sync_status': state.dbValue,
    'sync_error': null,
    'sync_error_code': null,
    'updated_at': nowMs,
  };

  /// Retirée au serveur par un autre poste, avec le motif : la copie d'ici
  /// attend d'être remise.
  static const String withdrawnCode = 'WITHDRAWN_ELSEWHERE';

  bool get isWithdrawn => row['sync_error_code'] == withdrawnCode;

  String get id => row['id'] as String? ?? '';
  String get mimeType => row['mime_type'] as String? ?? '';
  String? get fileName => row['file_name'] as String?;
  String get sha256 => row['sha256'] as String? ?? '';
  RecordSyncState get syncState =>
      RecordSyncState.fromDb(row['sync_status'] as String?);

  /// Le serveur l'a déjà eue.
  bool get isKnownToServer =>
      row['version'] != null || syncState == RecordSyncState.synced;

  StaffAttendanceDocument toEntity() => StaffAttendanceDocument(
    id: id,
    attendanceId: row['attendance_id'] as String? ?? '',
    fileName: fileName,
    mimeType: mimeType,
    sizeBytes: (row['size_bytes'] as num?)?.toInt() ?? 0,
    syncState: syncState,
    isWithdrawn: isWithdrawn,
  );
}
