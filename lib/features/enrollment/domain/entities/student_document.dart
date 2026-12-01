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

/// Où en est une pièce : en attente d'envoi, envoyée, ou refusée.
enum StudentDocumentState { pending, synced, refused }

/// Une pièce jointe du dossier d'un élève — métadonnées ; les octets sont
/// dans le magasin chiffré de l'appareil (ou au serveur).
class StudentDocument extends Equatable {
  final String id;
  final String studentId;
  final StudentDocumentKind kind;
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
    required this.kind,
    this.fileName,
    required this.mimeType,
    required this.sizeBytes,
    required this.capturedAt,
    this.state = StudentDocumentState.pending,
    this.refusalCode,
  });

  bool get isPdf => mimeType == 'application/pdf';

  @override
  List<Object?> get props => [id, kind, state, refusalCode, sizeBytes];
}
