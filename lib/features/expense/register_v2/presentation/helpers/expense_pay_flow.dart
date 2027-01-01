import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_staff_advance.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_advance_guard.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_cash_balance.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_payment_request.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/payment/expense_pay_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre « Constater le paiement » avec tout ce qu'il lui faut : le solde de
/// la caisse si la session peut le lire, les paies ouvertes si c'est une
/// avance au personnel.
abstract final class ExpensePayFlow {
  static Future<ExpensePaymentRequest?> run(
    BuildContext context,
    Expense expense, {
    required ExpenseType? type,
    Future<CapturedDocument?> Function(BuildContext context)? captureInvoice,
    Future<bool> Function(ExpensePaymentRequest request)? onConfirm,
    DateTime Function() now = DateTime.now,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final balance = balanceOf(context, expense.currency);
    // Caviardée (sans `hr.pay.read`), l'avance se reconnaît à son type.
    final isAdvance =
        expense.staffAdvance != null ||
        type?.code == ExpenseStaffAdvance.typeCode;
    final months = isAdvance ? await _openMonths(now()) : const <String>[];
    if (!context.mounted) return null;
    final material = MaterialLocalizations.of(context);
    return ExpensePayDialog.show(
      context,
      ExpensePayDialog(
        expense: expense,
        typeLabel: type?.label ?? l10n.expenseTypeUnknown,
        cashBalance: balance,
        advanceMonths: months,
        monthLabel: (month) => PresenceLabels.month(material, month),
        captureInvoice: captureInvoice,
        onConfirm: onConfirm,
        cashOnly: type?.code == ExpenseTiles.bankDepositCode,
      ),
    );
  }

  /// Le solde de la caisse, si la session peut le lire et si on le sait.
  static Future<int?> balanceOf(BuildContext context, String currency) {
    final allowed = canAccessSubMenu(
      MenuConstants.treasuryDashboardId,
      PermissionGate.maybeBlocOf(context)?.state.permissions,
    );
    if (!allowed || !GetIt.instance.isRegistered<ExpenseCashBalance>()) {
      return Future.value();
    }
    return GetIt.instance<ExpenseCashBalance>().of(currency);
  }

  /// La paie en cours ne reçoit la retenue que tant qu'elle est en brouillon ;
  /// le mois suivant reste toujours possible.
  static Future<List<String>> _openMonths(DateTime today) async {
    String key(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}';
    final current = key(today);
    final guard = GetIt.instance.isRegistered<ExpenseAdvanceGuard>()
        ? GetIt.instance<ExpenseAdvanceGuard>()
        : null;
    return [
      if (await guard?.acceptsFirstMonth(current) ?? false) current,
      key(DateTime(today.year, today.month + 1)),
    ];
  }
}
