import 'package:school_app_flutter/core/offline/outbox_author.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';

/// Ce que l'outbox range d'une pièce jointe — jamais ses octets, qui
/// attendent scellés dans leur magasin.
class ExpenseAttachmentPayload {
  /// L'uuid de la pièce : la clé d'idempotence de l'envoi.
  final String id;
  final String expenseId;
  final ExpenseAttachmentKind kind;
  final String contentType;
  final int sizeBytes;
  final String authorId;

  const ExpenseAttachmentPayload({
    required this.id,
    required this.expenseId,
    required this.kind,
    required this.contentType,
    required this.sizeBytes,
    required this.authorId,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'expenseId': expenseId,
    'kind': kind.wireValue,
    'contentType': contentType,
    'sizeBytes': sizeBytes,
    kOutboxAuthorIdKey: authorId,
  };

  /// Relecture stricte : une nature inconnue lève, elle ne part pas au
  /// hasard.
  factory ExpenseAttachmentPayload.fromJson(Map<String, dynamic> j) =>
      ExpenseAttachmentPayload(
        id: j['id'] as String,
        expenseId: j['expenseId'] as String,
        kind: ExpenseAttachmentKind.fromWire(j['kind'])!,
        contentType: j['contentType'] as String,
        sizeBytes: j['sizeBytes'] as int,
        authorId: j[kOutboxAuthorIdKey] as String,
      );

  ExpenseAttachment toEntity() => ExpenseAttachment(
    id: id,
    kind: kind,
    contentType: contentType,
    sizeBytes: sizeBytes,
  );
}
