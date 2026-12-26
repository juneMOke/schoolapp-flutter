import 'package:school_app_flutter/features/expense/presentation/bloc/expense_moved.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_receipts.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_register_host.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Trancher, viser, signaler : la décision part, attend l'accusé du serveur,
/// et s'annonce sur lui (contrat v2 §3).
class ExpenseDecisions {
  final BuildContext context;
  final ExpenseRegisterHost host;
  final bool Function() online;
  final ExpenseMoved? onMoved;
  final String? actorName;

  /// La pastille de synchro se réveille.
  final VoidCallback onWritten;

  const ExpenseDecisions(
    this.context, {
    required this.host,
    required this.online,
    required this.onMoved,
    required this.actorName,
    required this.onWritten,
  });

  /// Pose une décision et attend l'accusé du serveur. `null` : elle n'est pas
  /// partie, faute de réseau ou d'écriture.
  Future<ExpenseReceipt?> decide(
    Expense expense,
    ExpenseGesture gesture,
    String note,
  ) async {
    if (!online()) return null;
    final latest = host.snapshot.expenses.firstWhere(
      (e) => e.id == expense.id,
      orElse: () => expense,
    );
    final written = await host.applyGesture(
      latest,
      gesture,
      note: note,
      actorName: actorName,
    );
    if (written.isLeft()) return null;
    if (context.mounted) onWritten();
    final di = GetIt.instance;
    final receipt = di.isRegistered<ExpenseGestureReceipts>()
        ? await di<ExpenseGestureReceipts>().ofLatest(expense.id)
        : ExpenseReceipt.accepted;
    return receipt;
  }

  /// Une décision s'annonce sur la réponse du serveur, pas sur l'écriture
  /// locale. Sans réponse à temps, elle est « en cours d'envoi » — jamais
  /// « refusée ».
  void announce(
    Expense expense,
    ExpenseGesture gesture,
    ExpenseReceipt? receipt, {
    bool stamped = false,
  }) {
    final l10n = AppLocalizations.of(context)!;
    if (receipt != null) {
      host.conclude(expense.id, gesture, receipt).ignore();
      onMoved?.call(
        expense.id,
        done: receipt == ExpenseReceipt.accepted && !stamped ? gesture : null,
      );
    }
    switch (receipt) {
      case null:
        AppSnackBar.showError(
          context,
          online() ? l10n.expenseGestureRefused : l10n.depRegNeedsNetwork,
        );
      case ExpenseReceipt.accepted:
        if (stamped) return;
        AppSnackBar.showSuccess(
          context,
          expenseGestureToast(
            l10n,
            gesture,
            (expense.number ?? expense.title),
            declaration: expense.isDeclaration,
          ),
        );
      case ExpenseReceipt.sending:
        AppSnackBar.showInfo(
          context,
          l10n.depAckSending((expense.number ?? expense.title)),
        );
      case ExpenseReceipt.refused:
        AppSnackBar.showError(
          context,
          l10n.depAckRefused((expense.number ?? expense.title)),
        );
    }
  }
}
