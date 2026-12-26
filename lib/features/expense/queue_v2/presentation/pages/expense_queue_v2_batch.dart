import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_gesture_receipts.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_day.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/bloc/expense_queue_v2_cubit.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un lot de décisions : un geste par demande, puis un seul message, écrit
/// sur les réponses du serveur (contrat v2 §3).
class ExpenseQueueV2Batch {
  final BuildContext context;
  final ExpenseQueueV2Cubit cubit;
  final ExpenseGestureReceipts? receipts;
  final String? actorName;
  final VoidCallback onWritten;

  const ExpenseQueueV2Batch(
    this.context, {
    required this.cubit,
    required this.receipts,
    required this.actorName,
    required this.onWritten,
  });

  Future<void> run(ExpenseGesture gesture, String note) async {
    final l10n = AppLocalizations.of(context)!;
    final asked = cubit.state.selected;
    if (asked.isEmpty) return;
    final types = cubit.snapshot.typesById;
    final written = await cubit.applyBatch(
      asked,
      gesture,
      note: note,
      actorName: actorName,
    );
    if (written.isNotEmpty) onWritten();
    final answers = await Future.wait([
      for (final e in written)
        receipts?.ofLatest(e.id) ?? Future.value(ExpenseReceipt.accepted),
    ]);
    int count(ExpenseReceipt receipt) =>
        answers.where((a) => a == receipt).length;
    final failed =
        asked.length - written.length + count(ExpenseReceipt.refused);
    final sending = count(ExpenseReceipt.sending);
    final done = [
      for (final (i, e) in written.indexed)
        if (answers[i] == ExpenseReceipt.accepted) e,
    ];
    final leaving = cubit.concludeAll({
      for (final (i, e) in written.indexed) e.id: answers[i],
    }, gesture);
    if (failed > 0) {
      await leaving;
    } else {
      leaving.ignore();
    }
    if (!context.mounted) return;
    if (failed > 0) {
      AppSnackBar.showError(
        context,
        failed == asked.length
            ? l10n.expenseQueueBatchNone
            : sending > 0
            ? l10n.depValBatchMixed(done.length, sending, failed)
            : l10n.expenseQueueBatchPartial(done.length, failed),
      );
      return;
    }
    if (sending > 0) {
      AppSnackBar.showInfo(context, l10n.depValBatchSending(sending));
      return;
    }
    final amounts = ExpenseRegisterLabels.tallies(
      ExpenseQueueV2Day.tally(done, (e) => types[e.typeId]?.code),
    );
    AppSnackBar.showSuccess(
      context,
      gesture == ExpenseGesture.refuse
          ? l10n.depValBatchRefused(done.length, amounts)
          : l10n.depValBatchApproved(done.length, amounts),
    );
  }
}
