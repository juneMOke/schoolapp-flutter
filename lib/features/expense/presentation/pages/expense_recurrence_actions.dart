import 'package:flutter/widgets.dart';
import 'package:dartz/dartz.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_recurrence_repository.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_series.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_register_host.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_recurrence_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sauter une échéance, arrêter une série : confirmés, car aucun ne s'annule
/// d'ici. Préparer est un dépôt, le formulaire s'en charge.
class ExpenseRecurrenceActions {
  final BuildContext context;
  final ExpenseRegisterHost host;
  final String? agentName;
  final VoidCallback onWritten;

  const ExpenseRecurrenceActions(
    this.context, {
    required this.host,
    required this.agentName,
    required this.onWritten,
  });

  /// Son demandeur, ou la direction ; la route du serveur exige aussi
  /// `expense.write`, sans quoi l'arrêt resterait en file.
  static bool canStop(
    BuildContext context,
    ExpenseRecurrenceSeries series,
    String? accountId,
  ) =>
      GetIt.instance.isRegistered<ExpenseRecurrenceRepository>() &&
      PermissionGate.allowsAccess(context, kExpenseWriteAccess) &&
      (series.origin.isRequestedBy(accountId) ||
          PermissionGate.allowsAccess(context, kExpenseDecideAccess));

  Future<void> skip(ExpenseRecurrenceSeries series) async {
    final due = series.nextDueDate;
    if (due == null) return;
    final l10n = AppLocalizations.of(context)!;
    final day = ExpenseRecurrenceLabels.day(context, due);
    final sure = await showAppConfirmationDialog(
      context: context,
      title: l10n.depRecSkipTitle,
      message: l10n.depRecSkipBody(series.model.title, day),
      confirmLabel: l10n.depRecSkip,
      cancelLabel: l10n.expenseFormCancel,
    );
    if (!sure || !context.mounted) return;
    await _write(
      (repository) => repository.skip(
        series.origin,
        dueDate: due,
        note: l10n.depRecSkipNote(day),
        actorName: agentName,
      ),
      l10n.depRecSkipped(series.model.title),
    );
  }

  Future<void> stop(ExpenseRecurrenceSeries series) async {
    final l10n = AppLocalizations.of(context)!;
    final sure = await showAppConfirmationDialog(
      context: context,
      title: l10n.depRecStopTitle,
      message: l10n.depRecStopBody(series.model.title),
      confirmLabel: l10n.depRecStop,
      cancelLabel: l10n.expenseFormCancel,
      isDestructive: true,
    );
    if (!sure || !context.mounted) return;
    await _write(
      (repository) => repository.stop(
        series.origin,
        note: l10n.depRecStopNote,
        actorName: agentName,
      ),
      l10n.depRecStopped(series.model.title),
    );
  }

  Future<void> _write(
    Future<Either<Failure, Unit>> Function(ExpenseRecurrenceRepository) act,
    String done,
  ) async {
    final result = await act(GetIt.instance<ExpenseRecurrenceRepository>());
    await host.refresh();
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context)!;
    result.fold(
      (failure) => AppSnackBar.showError(
        context,
        failure is ConflictFailure
            ? l10n.depRecAlreadyStopped
            : l10n.expenseWriteFailed,
      ),
      (_) {
        onWritten();
        AppSnackBar.showSuccess(context, done);
      },
    );
  }
}
