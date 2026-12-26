import 'package:school_app_flutter/features/expense/data/sync/expense_error_codes.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_queue_sort.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ce que dit un état du circuit. Partagé par la pastille, le filtre de
/// statut et la chaîne de validation — trois lectures du même mot.
String expenseStatusLabel(AppLocalizations l10n, ExpenseStatus status) =>
    switch (status) {
      ExpenseStatus.pending => l10n.expenseStatusPending,
      ExpenseStatus.approved => l10n.expenseStatusApproved,
      ExpenseStatus.paid => l10n.expenseStatusPaid,
      ExpenseStatus.refused => l10n.expenseStatusRefused,
      ExpenseStatus.retracted => l10n.expenseStatusRetracted,
    };

/// Libellé d'une source de fonds.
String expenseFundingLabel(
  AppLocalizations l10n,
  ExpenseFundingSource source,
) => switch (source) {
  ExpenseFundingSource.cash => l10n.expenseFundingCash,
  ExpenseFundingSource.bank => l10n.expenseFundingBank,
  ExpenseFundingSource.mobileMoney => l10n.expenseFundingMobileMoney,
};

/// Ce que dit un acte du fil (F33). Un commentaire libre n'a pas d'acte : le
/// fil l'affiche sans ligne de constat, et il n'y a donc rien à nommer.
String expenseActLabel(AppLocalizations l10n, ExpenseAct act) => switch (act) {
  ExpenseAct.deposit => l10n.expenseActDeposit,
  ExpenseAct.reminder => l10n.expenseActReminder,
  ExpenseAct.approval => l10n.expenseActApproval,
  ExpenseAct.refusal => l10n.expenseActRefusal,
  ExpenseAct.payment => l10n.expenseActPayment,
  ExpenseAct.retraction => l10n.expenseActRetraction,
  ExpenseAct.reopening => l10n.expenseActReopening,
  ExpenseAct.correction => l10n.expenseActCorrection,
  ExpenseAct.edit => l10n.expenseActEdit,
  ExpenseAct.declaration => l10n.expenseActDeclaration,
  ExpenseAct.visa => l10n.expenseActVisa,
  ExpenseAct.flag => l10n.expenseActFlag,
};

/// Le motif d'un refus serveur, dit à l'économe (A4) — par son code machine
/// quand on le connaît, par la phrase générique sinon.
String expenseRejectionLabel(
  AppLocalizations l10n,
  String? code,
) => switch (code) {
  ExpenseErrorCodes.unknownExpenseType => l10n.expenseRejectedUnknownType,
  ExpenseErrorCodes.expenseDateInFuture => l10n.expenseRejectedDateInFuture,
  ExpenseErrorCodes.paymentDateInFuture => l10n.expenseRejectedPaidOnInFuture,
  ExpenseErrorCodes.decisionAlreadyTaken => l10n.expenseRejectedAlreadyDecided,
  ExpenseErrorCodes.selfApprovalForbidden => l10n.expenseRejectedSelfApproval,
  ExpenseErrorCodes.notRequestOwner => l10n.expenseRejectedNotOwner,
  ExpenseErrorCodes.reasonRequired => l10n.expenseRejectedReasonRequired,
  ExpenseErrorCodes.transitionOutOfOrder => l10n.expenseRejectedOutOfOrder,
  ExpenseErrorCodes.staffAdvanceForbidden =>
    l10n.expenseRejectedStaffAdvanceForbidden,
  ExpenseErrorCodes.staffAdvanceDetailsRequired =>
    l10n.expenseRejectedStaffAdvanceDetails,
  ExpenseErrorCodes.invalidStaffAdvance =>
    l10n.expenseRejectedStaffAdvanceInvalid,
  ExpenseErrorCodes.staffAdvanceLocked =>
    l10n.expenseRejectedStaffAdvanceLocked,
  ExpenseErrorCodes.staffAdvancePaid => l10n.expenseRejectedStaffAdvancePaid,
  ExpenseErrorCodes.advanceMonthLocked =>
    l10n.expenseRejectedAdvanceMonthLocked,
  ExpenseErrorCodes.advanceAlreadyDeducted =>
    l10n.expenseRejectedAdvanceDeducted,
  ExpenseErrorCodes.signatureRequired => l10n.expenseRejectedAdvanceSignature,
  ExpenseErrorCodes.invalidAdvance => l10n.expenseRejectedAdvanceProof,
  ExpenseErrorCodes.advanceCurrencyMismatch =>
    l10n.expenseRejectedAdvanceCurrency,
  ExpenseErrorCodes.staffNotOnPayroll => l10n.expenseRejectedAdvanceNoContract,
  ExpenseErrorCodes.recurrenceAlreadyPrepared => l10n.depRecRejectedPrepared,
  ExpenseErrorCodes.recurrenceUnknown ||
  ExpenseErrorCodes.recurrenceInvalidDueDate => l10n.depRecRejectedUnknown,
  ExpenseErrorCodes.recurrenceNotAllowed => l10n.depRecRejectedNotAllowed,
  'HTTP_403' => l10n.expenseRejectedForbidden,
  _ => l10n.expenseRejectedGeneric,
};

/// Les refus qui viennent d'un **geste du circuit**, et non d'une saisie.
///
/// La distinction n'est pas cosmétique : « Modifiez la dépense pour la
/// corriger » est un bon conseil sur un contenu refusé, et un contresens sur
/// une approbation refusée — il n'y a rien à corriger dans la dépense, le
/// geste n'a simplement pas eu lieu.
bool expenseRejectionIsGesture(String? code) =>
    ExpenseErrorCodes.gestureRefusals.contains(code);

/// Le mot du bouton qui pose un geste.
///
/// ⚠️ « Retirer » nomme la **reprise par son demandeur**, pas le retrait du
/// registre : celui-ci s'appelle « Supprimer » à l'écran (F25). Les
/// intervertir ferait croire qu'on efface une demande qu'on ne fait que
/// reprendre.
///
/// [declaration] : sur une déclaration, « annuler la décision » est
/// l'annulation de la déclaration elle-même (F43), et le dit.
String expenseGestureLabel(
  AppLocalizations l10n,
  ExpenseGesture gesture, {
  bool declaration = false,
}) => declaration && gesture == ExpenseGesture.reopen
    ? l10n.expenseGestureCancelDeclaration
    : switch (gesture) {
        ExpenseGesture.approve => l10n.expenseGestureApprove,
        ExpenseGesture.refuse => l10n.expenseGestureRefuse,
        ExpenseGesture.pay => l10n.expenseGesturePay,
        ExpenseGesture.retract => l10n.expenseGestureRetract,
        ExpenseGesture.resubmit => l10n.expenseGestureResubmit,
        ExpenseGesture.reopen => l10n.expenseGestureReopen,
        ExpenseGesture.remind => l10n.expenseGestureRemind,
        ExpenseGesture.comment => l10n.expenseGestureComment,
        ExpenseGesture.visa => l10n.expenseGestureVisa,
        ExpenseGesture.flag => l10n.expenseGestureFlag,
        ExpenseGesture.skipDue => l10n.depRecSkip,
        ExpenseGesture.stopRecurrence => l10n.depRecStop,
      };

/// L'accusé d'un geste posé, nommant la demande.
String expenseGestureToast(
  AppLocalizations l10n,
  ExpenseGesture gesture,
  String name, {
  bool declaration = false,
  String? slip,
}) => declaration && gesture == ExpenseGesture.reopen
    ? l10n.expenseToastDeclarationCancelled(name)
    : switch (gesture) {
        ExpenseGesture.approve => l10n.expenseToastApproved(name),
        ExpenseGesture.refuse => l10n.expenseToastRefused(name),
        ExpenseGesture.pay =>
          slip == null
              ? l10n.expenseToastPaid(name)
              : l10n.depToastPaidSlip(name, slip),
        ExpenseGesture.retract => l10n.expenseToastRetracted(name),
        ExpenseGesture.resubmit => l10n.expenseToastResubmitted(name),
        ExpenseGesture.reopen => l10n.expenseToastReopened(name),
        ExpenseGesture.remind => l10n.expenseToastReminded(name),
        ExpenseGesture.comment => l10n.expenseToastCommented(name),
        ExpenseGesture.visa => l10n.expenseToastVisaed(name),
        ExpenseGesture.flag => l10n.expenseToastFlagged(name),
        ExpenseGesture.skipDue => l10n.depRecSkipped(name),
        ExpenseGesture.stopRecurrence => l10n.depRecStopped(name),
      };

/// Les trois lectures de la file.
String expenseQueueSortLabel(AppLocalizations l10n, ExpenseQueueSort sort) =>
    switch (sort) {
      ExpenseQueueSort.age => l10n.expenseQueueSortAge,
      ExpenseQueueSort.amount => l10n.expenseQueueSortAmount,
      ExpenseQueueSort.requester => l10n.expenseQueueSortRequester,
    };
