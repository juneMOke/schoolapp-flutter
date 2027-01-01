import 'package:school_app_flutter/core/offline/author_ref_dto.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';

/// La classe d'un bulletin lue sur le fil ou en base ; `null` sans niveau.
ReportCardLevel? reportCardLevelOf(Object? id, Object? key, Object? name) =>
    id is String && id.isNotEmpty
    ? ReportCardLevel(
        schoolLevelId: id,
        levelKey: key is String ? key : '',
        levelName: name is String ? name : '',
      )
    : null;

/// Une pièce lue dans le flux `student.documents` (métadonnées seules).
class PulledStudentDocument {
  final StudentDocument document;

  /// Retirée au serveur (pierre tombale) : la copie locale s'efface.
  final bool removed;

  /// Le compte qui a déposé la pièce (Dossier v2, contrat §2.6).
  final AuthorRefDto? createdBy;

  const PulledStudentDocument({
    required this.document,
    required this.removed,
    this.createdBy,
  });

  static PulledStudentDocument? tryParse(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    final id = raw['id'];
    final studentId = raw['studentId'];
    final mime = raw['mimeType'];
    if (id is! String || studentId is! String || mime is! String) return null;
    return PulledStudentDocument(
      removed: raw['removedAt'] != null,
      createdBy: AuthorRefDto.tryParse(raw['createdBy']),
      document: StudentDocument(
        id: id,
        studentId: studentId,
        academicYearId: raw['academicYearId'] as String?,
        kind: StudentDocumentKind.fromWire(raw['kind'] as String?),
        level: reportCardLevelOf(
          raw['schoolLevelId'],
          raw['levelKey'],
          raw['levelName'],
        ),
        fileName: raw['originalName'] as String?,
        mimeType: mime,
        sizeBytes: (raw['sizeBytes'] as num?)?.toInt() ?? 0,
        capturedAt:
            DateTime.tryParse(raw['createdAt'] as String? ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        state: StudentDocumentState.synced,
      ),
    );
  }
}
