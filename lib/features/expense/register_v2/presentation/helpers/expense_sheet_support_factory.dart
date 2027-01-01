import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/network/online_guard.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_attachment_repository.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_slip_source.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_attachment_capture.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_sheet_support.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Assemble ce que la fiche demande, depuis l'injection et les droits de la
/// session. Un module non monté retire sa zone, il ne la casse pas.
abstract final class ExpenseSheetSupportFactory {
  static ExpenseSheetSupport of(
    BuildContext context, {
    required bool online,
    VoidCallback? onAttached,
  }) {
    final di = GetIt.instance;
    final files = di.isRegistered<ExpenseAttachmentRepository>()
        ? di<ExpenseAttachmentRepository>()
        : null;
    final slips = di.isRegistered<ExpenseSlipSource>()
        ? di<ExpenseSlipSource>()
        : null;
    final canAttach =
        ExpenseAttachments.captureFor(context, _supporting) != null;
    return ExpenseSheetSupport(
      online: online,
      attachments: (expense) async =>
          await files?.of(expense) ?? expense.attachments,
      openAttachment: (expense, attachment) async =>
          await files?.open(expense.id, attachment) ?? const Right(null),
      attach: !canAttach
          ? null
          : (context, expense, kind) async {
              final capture = ExpenseAttachments.captureFor(
                context,
                kind == ExpenseAttachmentKind.invoice ? _invoice : _supporting,
              );
              final document = await capture?.call(context);
              if (document == null || !context.mounted) return false;
              final attached = await ExpenseAttachments.attach(
                context,
                expenseId: expense.id,
                kind: kind,
                document: document,
              );
              if (attached) onAttached?.call();
              return attached;
            },
      slip: slips == null || !online
          ? null
          : (expense) => guardOnline(() => slips.slip(expense.id)),
    );
  }

  static String _invoice(AppLocalizations l10n) => l10n.depSheetFileInvoice;

  static String _supporting(AppLocalizations l10n) =>
      l10n.depSheetFileSupporting;
}
