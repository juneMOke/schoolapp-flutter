import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_snack_bar.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_approval_choice.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_cash_forecast.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_salaries_plan.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_approval.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_host.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_problem.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_recap.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_send_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_shell.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_stepper.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_tiles.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/salaries/salaries_amounts_step.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/salaries/salaries_calc.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/salaries/salaries_calc_step.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/salaries/salaries_period_step.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/widgets/detail/payment_cash_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Paiement de salaires » : période et agents, calcul, montants, envoi. Rien
/// ne s'enregistre avant la dernière étape, sauf les éléments variables, qui
/// sont le livre du mois.
class SalariesWizard extends StatefulWidget {
  final PayrollPaymentsCubit cubit;

  /// Le mois demandé, ou le brouillon repris.
  final String? month;
  final String? paymentId;

  const SalariesWizard({
    super.key,
    required this.cubit,
    this.month,
    this.paymentId,
  });

  @override
  State<SalariesWizard> createState() => _SalariesWizardState();
}

class _SalariesWizardState extends PaymentWizardState<SalariesWizard> {
  PayrollSalariesChoices? _choices;
  bool _dirty = false;

  @override
  PayrollPaymentsCubit get cubit => widget.cubit;

  bool get _resumed => _choices?.draftId != null;

  @override
  void initState() {
    super.initState();
    final id = widget.paymentId;
    final draft = id == null ? null : cubit.state.book.payment(id);
    if (draft != null && draft.month != null) {
      _choices = PayrollSalariesChoices.of(draft);
      return;
    }
    // Le mois demandé s'il se paie, sinon le plus récent qui se paie.
    final months = _months(cubit.state);
    final wanted =
        months.where((m) => m.month == widget.month && m.canPay).firstOrNull ??
        months.where((m) => m.canPay).firstOrNull;
    if (wanted == null) return;
    _choices = _fresh(
      wanted.month,
      wanted.due.entries.firstWhere((entry) => entry.value > 0).key,
    );
  }

  List<PayrollPayableMonth> _months(PayrollPaymentsState state) =>
      PayrollSalariesPlan.months(
        state.ledger,
        currentMonth: state.currentMonth,
        wanted: _choices?.month ?? widget.month,
        except: _choices?.draftId,
      );

  PayrollSalariesChoices _fresh(String month, String currency) {
    final settings = cubit.state.settings;
    return PayrollSalariesChoices(
      month: month,
      currency: currency,
      sharePercent: settings.defaultSharePercent,
      roundingStepInCents: settings.roundingStepOf(currency),
    );
  }

  void _change(PayrollSalariesChoices choices) => setState(() {
    _choices = choices;
    _dirty = true;
    problem = null;
  });

  /// Le mode changé en déclarant « déjà payés » vaut aussi pour le paiement.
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
          // Le réseau ouvre ou ferme la déclaration.
          context.watch<NetworkStatusCubit>();
          final choices = _choices;
          final plan = choices == null
              ? null
              : PayrollSalariesPlan.of(state.ledger, choices);
          return _shell(context, state, plan);
        },
      );

  PayrollCashForecast _forecast(
    PayrollPaymentsState state,
    PayrollSalariesPlan plan,
  ) => PayrollCashForecast.of(
    state.ledger,
    currency: plan.choices.currency,
    needs: plan.needs,
    balanceInCents: state.cash[plan.choices.currency],
    except: plan.choices.draftId,
  );

  Widget _shell(
    BuildContext context,
    PayrollPaymentsState state,
    PayrollSalariesPlan? plan,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final forecast = plan == null ? null : _forecast(state, plan);
    final after = forecast?.afterInCents;
    String money(int cents) =>
        PayrollPaymentLabels.money(cents, plan!.choices.currency);
    return WizardShell(
      title: l10n.payrollWizardSalariesTitle,
      intro: l10n.payrollWizardSalariesIntro,
      leaveTitle: l10n.payrollWizardLeaveTitle,
      dirty: _dirty,
      busy: busy,
      step: step,
      steps: <WizardStep>[
        (
          label: l10n.payrollWizardStepPeriod,
          short: l10n.payrollWizardStepPeriodShort,
        ),
        (label: l10n.payrollWizardStepCalc, short: l10n.payrollWizardStepCalc),
        (
          label: l10n.payrollWizardStepAmounts,
          short: l10n.payrollWizardStepAmountsShort,
        ),
        (
          label: l10n.payrollWizardStepSend,
          short: l10n.payrollWizardStepSendShort,
        ),
      ],
      tiles: plan == null ? const [] : _tiles(context, l10n, plan, money),
      summary: plan == null
          ? ''
          : [
              l10n.payrollWizardFoot(
                l10n.payrollPaymentsAgentsCount(plan.paid.length),
                money(plan.amountInCents),
              ),
              if (after != null) l10n.payrollWizardFootCash(money(after)),
            ].join(' · '),
      onBack: step == 0 ? null : () => goTo(step - 1),
      actions: _actions(l10n, state, plan),
      body: WizardProblem(
        problem: problem,
        child: plan == null
            ? SalariesPeriodStep(
                months: _months(state),
                plan: null,
                snapshot: state.snapshot,
                fixed: false,
                onMonth: (_, _) {},
                onChanged: _change,
              )
            : _step(context, l10n, state, plan, forecast!),
      ),
    );
  }

  List<WizardTile> _tiles(
    BuildContext context,
    AppLocalizations l10n,
    PayrollSalariesPlan plan,
    String Function(int) money,
  ) => [
    (
      icon: Icons.groups_outlined,
      label: l10n.payrollPaymentsTileAgents,
      value: '${plan.paid.length}',
      detail: plan.choices.selection == null
          ? l10n.payrollWizardTileAll
          : l10n.payrollWizardTileSelection,
      highlight: false,
      key: false,
    ),
    (
      icon: Icons.receipt_long_outlined,
      label: l10n.payrollWizardTileNet,
      value: money(plan.dueInCents),
      detail: PayrollPaymentLabels.month(context, plan.choices.month),
      highlight: false,
      key: false,
    ),
    (
      icon: Icons.payments_outlined,
      label: l10n.payrollPaymentsTileToPayOne,
      value: money(plan.amountInCents),
      detail: plan.choices.sharePercent == 100
          ? l10n.payrollWizardTileFull
          : l10n.payrollWizardTileShare(plan.choices.sharePercent),
      highlight: true,
      key: true,
    ),
    (
      icon: Icons.schedule_rounded,
      label: l10n.payrollPaymentsTileLeft,
      value: money(plan.leftInCents),
      detail: plan.leftInCents == 0
          ? l10n.payrollWizardTileNone
          : l10n.payrollWizardTileUnpaid,
      highlight: false,
      key: true,
    ),
  ];

  Widget _step(
    BuildContext context,
    AppLocalizations l10n,
    PayrollPaymentsState state,
    PayrollSalariesPlan plan,
    PayrollCashForecast forecast,
  ) {
    final locked = state.ledger.isLocked(plan.choices.month);
    final calc = SalariesCalc(context, cubit);
    return switch (step) {
      0 => SalariesPeriodStep(
        months: _months(state),
        plan: plan,
        snapshot: state.snapshot,
        fixed: _resumed,
        onMonth: (month, currency) => _change(_fresh(month, currency)),
        onChanged: _change,
      ),
      1 => SalariesCalcStep(
        plan: plan,
        snapshot: state.snapshot,
        locked: locked,
        onEdit: locked || !rights.canWrite
            ? null
            : (row) => unawaited(calc.editVariables(row.line)),
        onDetail: (row) => unawaited(calc.showDetail(row.line)),
      ),
      2 => SalariesAmountsStep(
        plan: plan,
        snapshot: state.snapshot,
        onChanged: _change,
      ),
      _ => _send(context, l10n, state, plan, forecast, locked: locked),
    };
  }

  Widget _send(
    BuildContext context,
    AppLocalizations l10n,
    PayrollPaymentsState state,
    PayrollSalariesPlan plan,
    PayrollCashForecast forecast, {
    required bool locked,
  }) {
    final available = forecast.availableInCents;
    final step = plan.choices.roundingStepInCents;
    final month = PayrollPaymentLabels.month(context, plan.choices.month);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        PaymentCashCard(
          forecast: forecast,
          action: available == null || !forecast.isShort
              ? null
              : KubaButton(
                  label: l10n.payrollWizardFit,
                  icon: Icons.tune_rounded,
                  tone: KubaButtonTone.outline,
                  onPressed: () => _fit(l10n, state, plan, available),
                ),
        ),
        WizardApproval(
          choice: _aligned(plan),
          rules: _rules(state, plan),
          today: state.today,
          nameOf: state.nameOf,
          onChanged: _approve,
        ),
        WizardRecap(
          note: locked ? null : l10n.payrollWizardRecapLock(month),
          facts: [
            (
              l10n.payrollWizardRecapMonth,
              PayrollPaymentLabels.monthTitle(context, plan.choices.month),
            ),
            (l10n.payrollPaymentsTileAgents, '${plan.paid.length}'),
            (
              l10n.payrollWizardRecapShare,
              '${l10n.payrollPaymentsSharePart(plan.choices.sharePercent)} · '
                  '${step == 1 ? l10n.payrollWizardRoundingNone : PayrollPaymentLabels.money(step, plan.choices.currency)}',
            ),
            (
              l10n.payrollWizardRecapAdjusted,
              plan.adjustedCount == 0
                  ? l10n.payrollWizardTileNone
                  : '${plan.adjustedCount}',
            ),
          ],
        ),
      ],
    );
  }

  void _fit(
    AppLocalizations l10n,
    PayrollPaymentsState state,
    PayrollSalariesPlan plan,
    int available,
  ) {
    final fitted = PayrollSalariesPlan.fitted(
      state.ledger,
      plan.choices,
      available,
    );
    if (fitted == null) {
      setState(() => problem = l10n.payrollWizardFitNone);
      return;
    }
    _change(fitted.choices);
    AppSnackBar.showInfo(
      context,
      l10n.payrollWizardFitted(fitted.choices.sharePercent),
    );
  }

  /// Les versements « déjà faits » suivent les montants du paiement.
  PayrollApprovalChoice _aligned(PayrollSalariesPlan plan) => approval.copyWith(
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
    PayrollSalariesPlan plan,
  ) {
    final currency = plan.choices.currency;
    final settings = state.settings;
    final draftId = plan.choices.draftId;
    final draft = draftId == null ? null : state.book.payment(draftId);
    final used = state.ledger.declaredInCents(currency, except: draftId);
    final limit = settings.declarationLimitOf(currency);
    final gate = paymentContext.gate(
      PayrollPaymentAction.declare,
      draft,
      month: plan.choices.month,
    );
    return WizardApprovalRules(
      settings: settings,
      currency: currency,
      canAsk: rights.canWrite,
      canDeclare: rights.canDeclare && settings.declarationEnabled,
      declareNeedsNetwork: gate == PayrollActionGate.offline,
      usedInCents: used,
      limitInCents: limit,
      blocker: _aligned(plan).blocker(
        settings,
        amountInCents: plan.amountInCents,
        usedInCents: used,
        limitInCents: limit,
        existingProofs:
            draft?.proofs.where((proof) => !proof.isRefused).length ?? 0,
      ),
    );
  }

  List<WizardAction> _actions(
    AppLocalizations l10n,
    PayrollPaymentsState state,
    PayrollSalariesPlan? plan,
  ) {
    if (step < 3) {
      final ready =
          plan != null &&
          (step == 0 ? plan.dueInCents > 0 : plan.amountInCents > 0);
      return [
        (
          label: [
            l10n.payrollWizardStepCalc,
            l10n.payrollWizardStepAmounts,
            l10n.payrollWizardStepSend,
          ][step],
          icon: Icons.arrow_forward_rounded,
          tone: KubaButtonTone.gold,
          onPressed: ready ? () => goTo(step + 1) : null,
        ),
      ];
    }
    return WizardSendActions.of(
      l10n,
      rules: _rules(state, plan!),
      approval: approval,
      empty: plan.paid.isEmpty,
      onDraft: () => unawaited(send(() => sender.saveDraft(plan.draft))),
      onSubmit: () => unawaited(send(() => sender.submit(plan.draft))),
      onDeclare: () =>
          unawaited(send(() => sender.declare(plan.draft, _aligned(plan)))),
    );
  }
}
