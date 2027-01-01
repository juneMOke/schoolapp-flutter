import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_voucher_image.dart';

/// Les pièces facultatives d'une dépense : devis au dépôt, facture au
/// paiement (contrat v2 §2.4).
abstract interface class ExpenseAttachmentRepository {
  /// Scelle la pièce puis la met en file. Ne touche ni à la dépense ni à ses
  /// gestes : manquée, elle se rejoint plus tard.
  Future<Either<Failure, ExpenseAttachment>> attach(
    String expenseId,
    ExpenseAttachmentKind kind,
    CapturedDocument document,
  );

  /// Ce que la dépense porte : la liste du serveur, et par-dessus ce que ce
  /// poste n'a pas encore envoyé.
  Future<List<ExpenseAttachment>> of(Expense expense);

  /// Les octets, lus sur le poste ou téléchargés ; `null` : introuvable.
  Future<Either<Failure, ExpenseVoucherImage?>> open(
    String expenseId,
    ExpenseAttachment attachment,
  );
}
