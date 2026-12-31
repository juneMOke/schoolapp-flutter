import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_approval_choice.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_local_write.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payment_outcome.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

/// Ce qu'un assistant a donné : un paiement à ouvrir et ce qu'on en dit, ou
/// pourquoi rien n'est parti ([message] seul).
class WizardResult {
  final String? paymentId;
  final String message;

  /// Le paiement existe, mais son envoi a été refusé : il reste en brouillon.
  final bool warning;

  const WizardResult.done(this.paymentId, this.message) : warning = false;

  const WizardResult.keptDraft(this.paymentId, this.message) : warning = true;

  const WizardResult.failed(this.message) : paymentId = null, warning = true;

  /// L'assistant peut se fermer : quelque chose est écrit.
  bool get isWritten => !warning || paymentId != null;
}

/// La dernière étape d'un assistant de paiement : garder, soumettre, déclarer.
class WizardSend {
  final BuildContext context;
  final PayrollPaymentsCubit cubit;
  final PayrollPaymentContext Function() paymentContext;

  const WizardSend(this.context, this.cubit, this.paymentContext);

  AppLocalizations get _l10n => AppLocalizations.of(context)!;

  String _problem(PayrollPaymentOutcome outcome) =>
      PayrollPaymentLabels.problem(_l10n, outcome, cubit.state.nameOf) ??
      _l10n.payrollPaymentsFailed;

  Future<WizardResult> saveDraft(PayrollPaymentDraft draft) async {
    final done = _l10n.payrollWizardDoneDraft;
    final saved = await cubit.perform(
      () => cubit.commands.saveDraft(paymentContext(), draft),
    );
    if (!context.mounted) return WizardResult.done(saved.id, done);
    if (!saved.isWritten) return WizardResult.failed(_problem(saved));
    notifyPayrollLocalWrite(context);
    return WizardResult.done(saved.id, done);
  }

  /// Garde le brouillon, puis le soumet. Un refus le laisse en brouillon :
  /// la saisie n'est pas perdue.
  Future<WizardResult> submit(PayrollPaymentDraft draft) async {
    final done = _l10n.payrollPaymentsDoneSubmitted;
    final saved = await saveDraft(draft);
    final id = saved.paymentId;
    if (id == null || !context.mounted) return saved;
    final payment = cubit.state.book.payment(id);
    if (payment == null) return saved;
    final sent = await cubit.perform(
      () => cubit.commands.gesture(
        paymentContext(),
        payment,
        PayrollPaymentGestureKind.submit,
      ),
      paymentId: id,
    );
    if (!context.mounted || sent.isWritten) {
      if (context.mounted) notifyPayrollLocalWrite(context);
      return WizardResult.done(id, done);
    }
    return WizardResult.keptDraft(
      id,
      _l10n.payrollWizardKeptDraft(_problem(sent)),
    );
  }

  Future<WizardResult> declare(
    PayrollPaymentDraft draft,
    PayrollApprovalChoice choice,
  ) async {
    final l10n = _l10n;
    final known = {for (final p in cubit.state.book.payments) p.id};
    final sent = await cubit.perform(() {
      final result = cubit.commands.declare(
        paymentContext(),
        draft,
        choice.input(cubit.state.settings, newBatchId: const Uuid().v4),
      );
      // L'accusé peut s'attendre : l'envoi part tout de suite.
      notifyPayrollLocalWrite(context);
      return result;
    });
    // Le paiement que ce geste a créé, ou le brouillon déclaré.
    final id =
        draft.id ??
        cubit.state.book.payments
            .where((payment) => !known.contains(payment.id))
            .firstOrNull
            ?.id;
    if (!sent.isWritten) {
      final problem = context.mounted ? _problem(sent) : '';
      return id != null && draft.id == null
          ? WizardResult.keptDraft(id, problem)
          : WizardResult.failed(problem);
    }
    if (context.mounted) notifyPayrollLocalWrite(context);
    return WizardResult.done(
      id,
      sent.kind == PayrollOutcomeKind.sending
          ? l10n.payrollPaymentsSendingNotice
          : choice.alreadyPaid
          ? l10n.payrollWizardDoneDeclaredPaid
          : l10n.payrollWizardDoneDeclared,
    );
  }
}
