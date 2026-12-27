import 'package:school_app_flutter/core/helpers/json_fields.dart';
import 'package:school_app_flutter/core/offline/keyset_page.dart';
import 'package:school_app_flutter/core/offline/outbox_author.dart';

/// La pièce jointe d'une justification telle que le serveur la range.
class StaffAttendanceDocumentDto {
  final String id;
  final String attendanceId;
  final String staffMemberId;
  final String workDate;
  final String? fileName;
  final String mimeType;
  final int sizeBytes;
  final String sha256;

  /// Retirée ou remplacée : ses octets n'existent plus au serveur.
  final String? removedAt;

  /// La pièce qui l'a remplacée.
  final String? replacedById;
  final int? version;
  final String? serverUpdatedAt;

  const StaffAttendanceDocumentDto({
    required this.id,
    required this.attendanceId,
    required this.staffMemberId,
    required this.workDate,
    required this.mimeType,
    required this.sizeBytes,
    required this.sha256,
    this.fileName,
    this.removedAt,
    this.replacedById,
    this.version,
    this.serverUpdatedAt,
  });

  static StaffAttendanceDocumentDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    final attendanceId = raw.text('attendanceId');
    final staffMemberId = raw.text('staffMemberId');
    final workDate = raw.text('workDate');
    final mimeType = raw.text('mimeType');
    final sizeBytes = raw.integer('sizeBytes');
    final sha256 = raw.text('sha256')?.toLowerCase();
    if (id == null ||
        attendanceId == null ||
        staffMemberId == null ||
        workDate == null ||
        mimeType == null ||
        sizeBytes == null ||
        sha256 == null) {
      return null;
    }
    return StaffAttendanceDocumentDto(
      id: id,
      attendanceId: attendanceId,
      staffMemberId: staffMemberId,
      workDate: workDate,
      fileName: raw.text('fileName'),
      mimeType: mimeType,
      sizeBytes: sizeBytes,
      sha256: sha256,
      removedAt: raw.instant('removedAt'),
      replacedById: raw.text('replacedById'),
      version: raw.integer('version'),
      serverUpdatedAt: raw.instant('serverUpdatedAt'),
    );
  }

  /// L'accusé d'un dépôt.
  static StaffAttendanceDocumentDto parseAck(Object? json) {
    final body = json is Map && json['document'] is Map
        ? json['document']
        : json;
    return tryParse(body) ??
        (throw const FormatException('Accusé de pièce jointe illisible'));
  }
}

/// Page du flux `hr.staff-attendance-documents`.
class StaffAttendanceDocumentPageDto
    extends ParsedKeysetPage<StaffAttendanceDocumentDto> {
  StaffAttendanceDocumentPageDto._(
    ParsedKeysetPage<StaffAttendanceDocumentDto> parsed,
  ) : super(items: parsed.items, page: parsed.page, skipped: parsed.skipped);

  factory StaffAttendanceDocumentPageDto.fromJson(Map<String, dynamic> json) =>
      StaffAttendanceDocumentPageDto._(
        ParsedKeysetPage.fromJson(json, StaffAttendanceDocumentDto.tryParse),
      );
}

/// Le payload figé d'un geste sur une pièce : la joindre, ou la retirer
/// ([removal]). Le nom et le type du fichier sont relus sur la ligne.
class StaffAttendanceDocumentGestureDto {
  final String id;
  final String attendanceId;
  final String authorId;
  final bool removal;

  const StaffAttendanceDocumentGestureDto({
    required this.id,
    required this.attendanceId,
    required this.authorId,
    this.removal = false,
  });

  /// La partie `metadata` d'un dépôt.
  Map<String, dynamic> toMetadata() => {'id': id, kOutboxAuthorIdKey: authorId};

  Map<String, dynamic> toJson() => {
    ...toMetadata(),
    'attendanceId': attendanceId,
    'removal': removal,
  };

  static StaffAttendanceDocumentGestureDto? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final id = raw.text('id');
    final attendanceId = raw.text('attendanceId');
    final authorId = raw.text(kOutboxAuthorIdKey);
    if (id == null || attendanceId == null || authorId == null) return null;
    return StaffAttendanceDocumentGestureDto(
      id: id,
      attendanceId: attendanceId,
      authorId: authorId,
      removal: raw['removal'] == true,
    );
  }
}
