import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_approval_choice.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_arrears_plan.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_cash_forecast.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/arrears/arrears_agents_step.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_approval.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_host.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_problem.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_send_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_shell.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_tiles.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_cash_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Payer des arriérés » : qui et combien, puis l'envoi. Les mois couverts se
/// déduisent du montant, dans l'ordre réglé par l'école.
class ArrearsWizard extends StatefulWidget {
  final PayrollPaymentsCubit cubit;

  /// L'agent demandé (depuis son dossier), ou le brouillon repris.
  final String? staffMemberId;
  final String? paymentId;

  const ArrearsWizard({
    super.key,
    required this.cubit,
    this.staffMemberId,
    this.paymentId,
  });

  @override
  State<ArrearsWizard> createState() => _ArrearsWizardState();
}

class _ArrearsWizardState extends PaymentWizardState<ArrearsWizard> {
  PayrollArrearsChoices? _choices;
  bool _dirty = false;

  @override
  PayrollPaymentsCubit get cubit => widget.cubit;

  @override
  void initState() {
    super.initState();
    final id = widget.paymentId;
    final draft = id == null ? null : cubit.state.book.payment(id);
    if (draft != null) {
      _choices = PayrollArrearsChoices.of(draft);
      return;
    }
    final staff = widget.staffMemberId?.toLowerCase();
    final currencies = _currencies(cubit.state);
    // Un agent demandé ouvre la devise dans laquelle on lui doit.
    final currency = staff == null
        ? currencies.firstOrNull
        : currencies
                  .where(
                    (currency) => _planOf(
                      cubit.state,
                      PayrollArrearsChoices(currency: currency),
                    ).rows.any((r) => r.staffMemberId.toLowerCase() == staff),
                  )
                  .firstOrNull ??
              currencies.firstOrNull;
    if (currency == null) return;
    _choices = PayrollArrearsChoices(
      currency: currency,
      selection: staff == null ? null : {staff},
    );
  }

  List<String> _currencies(PayrollPaymentsState state) =>
      PayrollArrearsPlan.currencies(
        state.ledger,
        currentMonth: state.currentMonth,
        except: _choices?.draftId,
      );

  static PayrollArrearsPlan _planOf(
    PayrollPaymentsState state,
    PayrollArrearsChoices choices,
  ) => PayrollArrearsPlan.of(
    state.ledger,
    choices,
    currentMonth: state.currentMonth,
  );

  void _change(PayrollArrearsChoices choices) => setState(() {
    _choices = choices;
    _dirty = true;
    problem = null;
  });

  void _approve(PayrollApprovalChoice next) => setState(() {
    approval = next;
    _dirty = true;
    problem = null;
    final choices = _choices;
    if (choices == null || !next.alreadyPaid) return;
    _choices = choices.copyWith(
      modes: {
        ...choices.modes,
        for (final row in next.payouts.rows)
          row.staffMemberId.toLowerCase(): row.mode,
      },
    );
  });

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PayrollPaymentsCubit, PayrollPaymentsState>(
        bloc: cubit,
        builder: (context, state) {
          context.watch<NetworkStatusCubit>();
          final choices = _choices;
          return _shell(
            context,
            state,
            choices == null ? null : _planOf(state, choices),
          );
        },
      );

  Widget _shell(
    BuildContext context,
    PayrollPaymentsState state,
    PayrollArrearsPlan? plan,
  ) {
    final l10n = AppLocalizations.of(context)!;
    String money(int cents) =>
        PayrollPaymentLabels.money(cents, plan!.choices.currency);
    return WizardShell(
      title: l10n.payrollWizardArrearsTitle,
      intro: l10n.payrollWizardArrearsIntro,
      leaveTitle: l10n.payrollWizardLeaveTitle,
      dirty: _dirty,
      busy: busy,
      step: step,
      steps: [
        (
          label: l10n.payrollWizardArrearsStep,
          short: l10n.payrollWizardArrearsStepShort,
        ),
        (
          label: l10n.payrollWizardStepSend,
          short: l10n.payrollWizardStepSendShort,
        ),
      ],
      tiles: plan == null ? const [] : _tiles(l10n, plan, money),
      summary: plan == null
          ? ''
          : l10n.payrollWizardFoot(
              l10n.payrollPaymentsAgentsCount(plan.paid.length),
              money(plan.amountInCents),
            ),
      onBack: step == 0 ? null : () => goTo(0),
      actions: _actions(l10n, state, plan),
      body: WizardProblem(
        problem: problem,
        child: step == 0 || plan == null
            ? ArrearsAgentsStep(
                plan: plan,
                currencies: _currencies(state),
                snapshot: state.snapshot,
                onCurrency: _choices?.draftId != null
                    ? null
                    : (currency) =>
                          _change(PayrollArrearsChoices(currency: currency)),
                onChanged: _change,
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.lg,
                children: [
                  PaymentCashCard(
                    forecast: PayrollCashForecast.of(
                      state.ledger,
                      currency: plan.choices.currency,
                      needs: plan.needs,
                      balanceInCents: state.cash[plan.choices.currency],
                      except: plan.choices.draftId,
                    ),
                  ),
                  WizardApproval(
                    choice: _aligned(plan),
                    rules: _rules(state, plan),
                    today: state.today,
                    nameOf: state.nameOf,
                    onChanged: _approve,
                  ),
                ],
              ),
      ),
    );
  }

  List<WizardTile> _tiles(
    AppLocalizations l10n,
    PayrollArrearsPlan plan,
    String Function(int) money,
  ) => [
    (
      icon: Icons.schedule_rounded,
      label: l10n.payrollWizardDebt,
      value: money(plan.debtInCents),
      detail: l10n.payrollWizardDebtHint(plan.rows.length),
      highlight: false,
      key: false,
    ),
    (
      icon: Icons.groups_outlined,
      label: l10n.payrollWizardSelection,
      value: '${plan.selectedCount}',
      detail: l10n.payrollWizardSelectionHint(money(plan.selectedDueInCents)),
      highlight: false,
      key: false,
    ),
    (
      icon: Icons.payments_outlined,
      label: l10n.payrollPaymentsTileToPayOne,
      value: money(plan.amountInCents),
      detail: l10n.payrollWizardThisPayment,
      highlight: true,
      key: true,
    ),
    (
      icon: Icons.hourglass_bottom_rounded,
      label: l10n.payrollWizardWillRemain,
      value: money(plan.leftInCents),
      detail: l10n.payrollWizardAfter,
      highlight: false,
      key: true,
    ),
  ];

  PayrollApprovalChoice _aligned(PayrollArrearsPlan plan) => approval.copyWith(
    payouts: approval.payouts.aligned(cubit.state.snapshot, [
      for (final row in plan.paid)
        (
          staffMemberId: row.staffMemberId,
          amountInCents: row.amountInCents,
          mode: row.mode,
        ),
    ]),
  );

  WizardApprovalRules _rules(
    PayrollPaymentsState state,
    PayrollArrearsPlan plan,
  ) {
    final currency = plan.choices.currency;
    final settings = state.settings;
    final draftId = plan.choices.draftId;
    final used = state.ledger.declaredInCents(currency, except: draftId);
    final limit = settings.declarationLimitOf(currency);
    return WizardApprovalRules(
      settings: settings,
      currency: currency,
      canAsk: rights.canWrite,
      canDeclare: rights.canDeclare && settings.declarationEnabled,
      // Des arriérés ne portent que sur des mois verrouillés.
      declareNeedsNetwork: false,
      usedInCents: used,
      limitInCents: limit,
      blocker: _aligned(plan).blocker(
        settings,
        amountInCents: plan.amountInCents,
        usedInCents: used,
        limitInCents: limit,
        existingProofs: draftId == null
            ? 0
            : state.book
                      .payment(draftId)
                      ?.proofs
                      .where((proof) => !proof.isRefused)
                      .length ??
                  0,
      ),
    );
  }

  List<WizardAction> _actions(
    AppLocalizations l10n,
    PayrollPaymentsState state,
    PayrollArrearsPlan? plan,
  ) {
    final empty = plan == null || plan.paid.isEmpty;
    if (step == 0) {
      return [
        (
          label: l10n.payrollWizardStepSend,
          icon: Icons.arrow_forward_rounded,
          tone: KubaButtonTone.gold,
          onPressed: empty ? null : () => goTo(1),
        ),
      ];
    }
    return WizardSendActions.of(
      l10n,
      rules: _rules(state, plan!),
      approval: approval,
      empty: empty,
      onDraft: () => unawaited(send(() => sender.saveDraft(plan.draft))),
      onSubmit: () => unawaited(send(() => sender.submit(plan.draft))),
      onDeclare: () =>
          unawaited(send(() => sender.declare(plan.draft, _aligned(plan)))),
    );
  }
}
