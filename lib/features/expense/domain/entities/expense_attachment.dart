import 'package:equatable/equatable.dart';

/// Ce qu'une pièce jointe est (contrat v2 §2.4) : une seule vivante par
/// nature. Distincte de la photo du bon d'une déclaration.
enum ExpenseAttachmentKind {
  /// Un devis ou une facture jointe au dépôt de la demande.
  supporting('SUPPORTING'),

  /// La facture du fournisseur, jointe au paiement.
  invoice('INVOICE');

  const ExpenseAttachmentKind(this.wireValue);

  final String wireValue;

  static ExpenseAttachmentKind? fromWire(Object? raw) {
    for (final kind in values) {
      if (kind.wireValue == raw) return kind;
    }
    return null;
  }
}

/// La fiche d'une pièce jointe — jamais ses octets.
class ExpenseAttachment extends Equatable {
  final String id;
  final ExpenseAttachmentKind kind;
  final String contentType;
  final int? sizeBytes;
  final DateTime? uploadedAt;

  const ExpenseAttachment({
    required this.id,
    required this.kind,
    required this.contentType,
    this.sizeBytes,
    this.uploadedAt,
  });

  bool get isImage => contentType.startsWith('image/');

  @override
  List<Object?> get props => [id, kind, contentType, sizeBytes, uploadedAt];
}
