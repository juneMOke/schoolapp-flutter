import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_voucher_image.dart';

/// Ce que la fiche demande à l'écran qui l'ouvre : ses pièces et son bon. La
/// fiche ne connaît ni les dépôts ni l'injection.
class ExpenseSheetSupport {
  final Future<List<ExpenseAttachment>> Function(Expense expense) attachments;

  final Future<Either<Failure, ExpenseVoucherImage?>> Function(
    Expense expense,
    ExpenseAttachment attachment,
  )
  openAttachment;

  /// Prend une pièce et la met en file ; `true` si elle l'est. `null` : la
  /// session ne peut pas joindre.
  final Future<bool> Function(
    BuildContext context,
    Expense expense,
    ExpenseAttachmentKind kind,
  )?
  attach;

  /// Le PDF du bon ; `null` hors ligne.
  final Future<Either<Failure, PrintableDocument>> Function(Expense expense)?
  slip;

  /// Décider demande le réseau.
  final bool online;

  const ExpenseSheetSupport({
    required this.attachments,
    required this.openAttachment,
    this.attach,
    this.slip,
    this.online = true,
  });
}
