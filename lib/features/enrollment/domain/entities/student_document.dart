import 'package:equatable/equatable.dart';

/// Type d'une pièce jointe du dossier (R10). L'acte de naissance est unique :
/// un nouveau remplace l'ancien.
enum StudentDocumentKind {
  birthCertificate('BIRTH_CERTIFICATE', single: true),
  reportCard('REPORT_CARD'),
  other('OTHER');

  final String wire;
  final bool single;
  const StudentDocumentKind(this.wire, {this.single = false});

  static StudentDocumentKind fromWire(String? value) =>
      values.firstWhere((k) => k.wire == value, orElse: () => other);
}

/// La classe d'un bulletin (pièces jointes v2) : un niveau de l'école, propre
/// à une année. [levelKey] fait la correspondance d'une année à l'autre :
/// code catalogue du niveau, sinon son code dans l'école (`P3`).
class ReportCardLevel extends Equatable {
  final String schoolLevelId;
  final String levelKey;
  final String levelName;

  const ReportCardLevel({
    required this.schoolLevelId,
    required this.levelKey,
    required this.levelName,
  });

  /// Bulletins vivants au plus, par classe (contrat back).
  static const int maxReportCards = 5;

  @override
  List<Object?> get props => [schoolLevelId, levelKey, levelName];
}

/// Où en est une pièce : en attente d'envoi, envoyée, ou refusée.
enum StudentDocumentState { pending, synced, refused }

/// Une pièce jointe du dossier d'un élève — métadonnées ; les octets sont
/// dans le magasin chiffré de l'appareil (ou au serveur).
class StudentDocument extends Equatable {
  final String id;
  final String studentId;

  /// L'année de la pièce : une année passée dit « Déjà au dossier ».
  final String? academicYearId;
  final StudentDocumentKind kind;

  /// La classe d'un bulletin ; `null` pour les autres pièces et pour les
  /// bulletins d'avant les pièces jointes v2.
  final ReportCardLevel? level;
  final String? fileName;
  final String mimeType;
  final int sizeBytes;

  /// Instant de la capture (UTC).
  final DateTime capturedAt;
  final StudentDocumentState state;

  /// Code du refus (`UNSUPPORTED_DOCUMENT_FORMAT`,
  /// `STUDENT_DOCUMENTS_QUOTA_EXCEEDED`…), si refusée.
  final String? refusalCode;

  const StudentDocument({
    required this.id,
    required this.studentId,
    this.academicYearId,
    required this.kind,
    this.level,
    this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.capturedAt,
    this.state = StudentDocumentState.pending,
    this.refusalCode,
  });

  bool get isPdf => mimeType == 'application/pdf';

  @override
  List<Object?> get props => [
    id,
    kind,
    state,
    refusalCode,
    sizeBytes,
    academicYearId,
    level,
  ];
}
