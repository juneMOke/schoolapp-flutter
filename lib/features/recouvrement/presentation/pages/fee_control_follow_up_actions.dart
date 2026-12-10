import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_reason_dialog.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/helpers/school_time.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/recouvrement/data/follow_up/recovery_follow_up_repository_impl.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/domain/repositories/recovery_follow_up_repository.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/fee_control_bloc.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/fee_control_selection_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/bloc/follow_up/recovery_follow_up_cubit.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/fiche/recovery_promise_dialog.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La question qu'une marque posée depuis le contrôle des frais **fige** :
/// les frais de la vue, et la règle que la vue dit — sinon celle de l'école.
///
/// - « a payé au moins… » : AT_LEAST, au plancher résolu ;
/// - « À jour » : EXIGIBLE_SETTLED ;
/// - « Rien payé » : SOME_PAYMENT — il sort de la liste dès un versement ;
/// - les autres vues ne disent pas de règle : celle de l'école, à défaut
///   FULLY_SETTLED.
RecoveryMarkQuestion feeControlMarkQuestion(
  FeeControlQuery query, {
  RecoveryRuleKind? schoolRule,
}) {
  final threshold = query.threshold;
  final fallback = switch (schoolRule) {
    RecoveryRuleKind.fullySettled ||
    RecoveryRuleKind.exigibleSettled ||
    RecoveryRuleKind.somePayment => schoolRule!,
    _ => RecoveryRuleKind.fullySettled,
  };
  final rule = switch (query.statusFilter) {
    FeeControlPaymentFilter.threshold when threshold != null =>
      RecoveryRuleKind.atLeast,
    FeeControlPaymentFilter.upToDate => RecoveryRuleKind.exigibleSettled,
    FeeControlPaymentFilter.none => RecoveryRuleKind.somePayment,
    _ => fallback,
  };
  return RecoveryMarkQuestion(
    feeCodes: query.feeCodes,
    rule: rule,
    threshold: rule == RecoveryRuleKind.atLeast ? threshold : null,
  );
}

/// Marque « à renvoyer » les élèves cochés, sous la question de la vue, et
/// **vide la sélection** : le geste est consommé.
Future<void> markSelection(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final selection = context.read<FeeControlSelectionCubit>();
  final followUp = context.read<RecoveryFollowUpCubit>();
  final query = context.read<FeeControlBloc>().state.lastQuery;
  final ids = selection.state.selected;
  if (ids.isEmpty || query == null) return;
  final count = ids.length;
  final done = await followUp.mark(
    ids,
    question: feeControlMarkQuestion(
      query,
      schoolRule: followUp.state.schoolRule,
    ),
  );
  if (!context.mounted) return;
  if (!done) return reportFollowUpFailure(context, followUp.state.failure);
  selection.clearSelection();
  AppSnackBar.showInfo(context, l10n.feeControlMarkedDone(count));
}

/// Marque l'élève, ou lève sa marque — avec un motif, demandé d'abord.
///
/// [followUp] et [query] : passés quand l'appel vient d'une modale, hors de
/// portée des blocs de la page.
Future<void> toggleStudentMark(
  BuildContext context,
  FeeControlRow row, {
  RecoveryFollowUpCubit? followUp,
  FeeControlQuery? query,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final cubit = followUp ?? context.read<RecoveryFollowUpCubit>();
  final name =
      '${row.summary.student.lastName} ${row.summary.student.firstName}';
  if (cubit.state.isMarked(row.studentId)) {
    final reason = await askLiftReason(context, 1);
    if (reason == null || !context.mounted) return;
    final done = await cubit.lift([row.studentId], reason: reason);
    if (!context.mounted) return;
    if (!done) return reportFollowUpFailure(context, cubit.state.failure);
    AppSnackBar.showInfo(context, l10n.feeControlSheetUnmarked(name));
    return;
  }
  final asked = query ?? context.read<FeeControlBloc>().state.lastQuery;
  if (asked == null) return;
  final done = await cubit.mark(
    [row.studentId],
    question: feeControlMarkQuestion(asked, schoolRule: cubit.state.schoolRule),
  );
  if (!context.mounted) return;
  if (!done) return reportFollowUpFailure(context, cubit.state.failure);
  AppSnackBar.showInfo(context, l10n.feeControlSheetMarked(name));
}

/// Lève toutes les marques qui comptent encore, d'un seul motif.
Future<void> liftAllMarks(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final cubit = context.read<RecoveryFollowUpCubit>();
  final ids = cubit.state.book.standingMarks;
  if (ids.isEmpty) return;
  final reason = await askLiftReason(context, ids.length);
  if (reason == null || !context.mounted) return;
  final done = await cubit.lift(ids, reason: reason);
  if (!context.mounted) return;
  if (!done) return reportFollowUpFailure(context, cubit.state.failure);
  AppSnackBar.showInfo(context, l10n.feeControlMarkedCleared);
}

/// Le motif d'une levée (1 à 200 caractères) ; `null` si abandonnée.
Future<String?> askLiftReason(BuildContext context, int count) {
  final l10n = AppLocalizations.of(context)!;
  return EteeloReasonDialog.show(
    context,
    EteeloReasonDialog(
      title: l10n.recoveryLiftTitle(count),
      hint: l10n.recoveryLiftHint,
      fieldLabel: l10n.recoveryLiftField,
      requiredError: l10n.recoveryLiftRequired,
      confirmLabel: l10n.recoveryLiftConfirm,
      cancelLabel: l10n.cancel,
      maxLength: RecoveryFollowUpRepositoryImpl.reasonMaxLength,
    ),
  );
}

/// Dit pourquoi un geste du suivi n'a pas été enregistré.
void reportFollowUpFailure(BuildContext context, Failure? failure) {
  final l10n = AppLocalizations.of(context)!;
  AppSnackBar.showError(context, switch (failure) {
    PromisedForInPastFailure() => l10n.recoveryFollowUpErrorPast,
    LiftReasonRequiredFailure() => l10n.recoveryFollowUpErrorReason,
    _ => l10n.recoveryFollowUpErrorStorage,
  });
}

/// Pose ou modifie la promesse de l'élève : la saisie, puis l'écriture.
Future<void> editPromise(
  BuildContext context,
  FeeControlRow row, {
  required RecoveryFollowUpCubit followUp,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final currencies = row.currencies;
  final draft = await RecoveryPromiseDialog.show(
    context,
    RecoveryPromiseDialog(
      current: followUp.state.promiseOf(row.studentId),
      currency: currencies.length == 1 ? currencies.single : null,
      today: SchoolTime.today(DateTime.now()),
    ),
  );
  if (draft == null || !context.mounted) return;
  final done = await followUp.promise(
    studentId: row.studentId,
    promisedFor: draft.promisedFor,
    amount: draft.amount,
    note: draft.note,
  );
  if (!context.mounted) return;
  if (!done) return reportFollowUpFailure(context, followUp.state.failure);
  AppSnackBar.showSuccess(context, l10n.recoveryPromiseSaved);
}

/// Annule la promesse de l'élève, avec un motif facultatif.
Future<void> cancelPromise(
  BuildContext context,
  FeeControlRow row, {
  required RecoveryFollowUpCubit followUp,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final reason = await EteeloReasonDialog.show(
    context,
    EteeloReasonDialog(
      title: l10n.recoveryPromiseCancel,
      fieldLabel: l10n.recoveryPromiseCancelField,
      requiredError: l10n.recoveryLiftRequired,
      confirmLabel: l10n.recoveryPromiseCancel,
      cancelLabel: l10n.cancel,
      isRequired: false,
      destructive: true,
      maxLength: RecoveryFollowUpRepositoryImpl.reasonMaxLength,
    ),
  );
  if (reason == null || !context.mounted) return;
  final done = await followUp.cancelPromise(
    studentId: row.studentId,
    reason: reason,
  );
  if (!context.mounted) return;
  if (!done) return reportFollowUpFailure(context, followUp.state.failure);
  AppSnackBar.showInfo(context, l10n.recoveryPromiseCancelled);
}
