import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_message.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_money.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_declaration_form_state.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_declaration_support.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_outcome.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_seed.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_detail_outcome.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_thread_composer.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/form/expense_voucher_capture.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_sheet_support.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/form/expense_form_v2_dialog.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet.dart';
export 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_detail_outcome.dart';

/// Ouvre la fiche comme le font les écrans, sans pièce jointe ni bon.
Future<ExpenseDetailOutcome?> showExpenseDetailDialog(
  BuildContext context, {
  required Expense expense,
  required ExpenseType? type,
  required ExpenseUsdReader reader,
  required List<ExpenseMessage>? thread,
  String? accountId,
  Future<ExpenseCommentResult> Function(String body)? onComment,
  bool startRefusing = false,
  bool allowShortcuts = true,
  ExpenseDeclarationSupport? declaration,
}) => ExpenseSheet.show(
  context,
  ExpenseSheet(
    expense: expense,
    type: type,
    reader: reader,
    thread: thread,
    accountId: accountId,
    onComment: onComment,
    startRefusing: startRefusing,
    allowShortcuts: allowShortcuts,
    declaration: declaration,
    support: ExpenseSheetSupport(
      online: true,
      attachments: (_) async => const [],
      openAttachment: (_, _) async => const Right(null),
      attach: (_, _, _) async => true,
      slip: (_) async => throw UnimplementedError(),
    ),
  ),
);

Future<ExpenseFormOutcome?> showExpenseFormDialog(
  BuildContext context, {
  required ExpenseFormSeed seed,
  required List<ExpenseType> types,
  required ExchangeRate? rate,
  required DateTime today,
  String? recordedByName,
  String? staffAdvanceTypeId,
  VoidCallback? onStaffAdvance,
  ExpenseVoucherCapture? captureVoucher,
  bool visaOnDeclare = false,
  ExpenseRedeclaration? redeclaration,
}) => ExpenseFormV2Dialog.show(
  context,
  ExpenseFormV2Dialog(
    seed: seed,
    types: types,
    rate: rate,
    today: today,
    recordedByName: recordedByName,
    staffAdvanceTypeId: staffAdvanceTypeId,
    onStaffAdvance: onStaffAdvance,
    captureVoucher: captureVoucher,
    visaOnDeclare: visaOnDeclare,
    redeclaration: redeclaration,
    cashBalance: (_) async => null,
  ),
);
