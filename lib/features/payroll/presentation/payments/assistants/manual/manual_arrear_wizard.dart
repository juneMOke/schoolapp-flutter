import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_manual_arrear_form.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_local_write.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_agent_picker.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_approval.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_host.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_problem.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_recap.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_send.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_shell.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/common/wizard_tiles.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/assistants/manual/manual_nature_step.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/bloc/payroll_payments_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/payments/helpers/payroll_payment_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

/// « Créer un arriéré » : une dette qui ne vient pas d'une paie calculée ici.
/// Agents, nature et montant, approbation.
class ManualArrearWizard extends StatefulWidget {
  final PayrollPaymentsCubit cubit;

  /// L'agent déjà choisi (depuis son dossier) : on entre à l'étape 2.
  final String? staffMemberId;

  const ManualArrearWizard({
    super.key,
    required this.cubit,
    this.staffMemberId,
  });

  @override
  State<ManualArrearWizard> createState() => _ManualArrearWizardState();
}

class _ManualArrearWizardState extends PaymentWizardState<ManualArrearWizard> {
  late PayrollManualArrearForm _form;
  bool _dirty = false;

  @override
  PayrollPaymentsCubit get cubit => widget.cubit;

  @override
  void initState() {
    super.initState();
    final state = cubit.state;
    final member = state.snapshot.member(widget.staffMemberId ?? '');
    _form = PayrollManualArrearForm(
      nature:
          state.settings.manualArrearNatures.firstOrNull ??
          ManualArrearNature.other,
      month: PayrollMonth.previous(state.currentMonth),
      currency: CurrencyCode.usd,
      staff: {?member?.id},
    );
    if (member != null) step = 1;
  }

  void _change(PayrollManualArrearForm form) => setState(() {
    _form = form;
    _dirty = true;
    problem = null;
  });

  String _money(int cents) => PayrollPaymentLabels.money(cents, _form.currency);

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<PayrollPaymentsCubit, PayrollPaymentsState>(
        bloc: cubit,
        builder: _shell,
      );

  Widget _shell(BuildContext context, PayrollPaymentsState state) {
    final l10n = AppLocalizations.of(context)!;
    return WizardShell(
      title: l10n.payrollPaymentsNewArrear,
      intro: l10n.payrollWizardManualIntro,
      leaveTitle: l10n.payrollWizardLeaveArrearTitle,
      dirty: _dirty,
      busy: busy,
      step: step,
      steps: [
        (
          label: l10n.payrollPaymentsTileAgents,
          short: l10n.payrollPaymentsTileAgents,
        ),
        (
          label: l10n.payrollWizardManualStepNature,
          short: l10n.payrollWizardManualStepNatureShort,
        ),
        (
          label: l10n.payrollWizardManualStepApproval,
          short: l10n.payrollWizardManualStepApproval,
        ),
      ],
      tiles: _tiles(context, l10n),
      summary: l10n.payrollWizardManualFoot(
        l10n.payrollPaymentsAgentsCount(_form.staff.length),
        _money(_form.totalInCents),
      ),
      onBack: step == 0 ? null : () => goTo(step - 1),
      actions: _actions(l10n, state),
      body: WizardProblem(
        problem: problem,
        child: switch (step) {
          0 => _agents(l10n, state),
          1 => ManualNatureStep(
            form: _form,
            settings: state.settings,
            currentMonth: state.currentMonth,
            onChanged: _change,
          ),
          _ => _approval(context, l10n, state),
        },
      ),
    );
  }

  List<WizardTile> _tiles(BuildContext context, AppLocalizations l10n) => [
    (
      icon: Icons.groups_outlined,
      label: l10n.payrollPaymentsTileAgents,
      value: '${_form.staff.length}',
      detail: null,
      highlight: false,
      key: false,
    ),
    (
      icon: Icons.person_outline_rounded,
      label: l10n.payrollWizardPerAgentShort,
      value: _money(_form.amountInCents),
      detail: null,
      highlight: false,
      key: true,
    ),
    (
      icon: Icons.schedule_rounded,
      label: l10n.payrollWizardTotalCreated,
      value: _money(_form.totalInCents),
      detail: PayrollPaymentLabels.month(context, _form.month),
      highlight: true,
      key: true,
    ),
  ];

  Widget _agents(AppLocalizations l10n, PayrollPaymentsState state) {
    final view = PayrollLedger.monthView(state.snapshot, state.currentMonth);
    return ResultsPanel(
      icon: Icons.groups_outlined,
      tone: AppColors.vertSavane,
      toneSoft: AppColors.gestureOkSoft,
      title: l10n.payrollWizardManualWho,
      subtitle: l10n.payrollWizardManualWhoHint,
      child: WizardAgentPicker(
        selected: {for (final id in _form.staff) id.toLowerCase()},
        onChanged: (selected) => _change(
          _form.copyWith(
            staff: {
              for (final member in state.snapshot.members)
                if (selected.contains(member.id.toLowerCase())) member.id,
            },
          ),
        ),
        agents: [
          for (final member in state.snapshot.members)
            (
              id: member.id,
              member: member,
              contract: view.line(member.id)?.contractKind,
              trailing: null,
              note: null,
              enabled: true,
            ),
        ],
      ),
    );
  }

  WizardApprovalRules _rules(PayrollPaymentsState state) {
    final settings = state.settings;
    final used = state.ledger.declaredArrearsInCents(_form.currency);
    final limit = settings.manualArrearLimitOf(_form.currency);
    return WizardApprovalRules(
      settings: settings,
      currency: _form.currency,
      canAsk: rights.canWrite,
      canDeclare: rights.canDeclare && settings.declarationEnabled,
      declareNeedsNetwork: false,
      usedInCents: used,
      limitInCents: limit,
      // Les preuves de l'arriéré valent pour la déclaration.
      blocker: approval
          .copyWith(proofs: _form.proofs)
          .blocker(
            settings,
            amountInCents: _form.totalInCents,
            usedInCents: used,
            limitInCents: limit,
          ),
    );
  }

  Widget _approval(
    BuildContext context,
    AppLocalizations l10n,
    PayrollPaymentsState state,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.lg,
    children: [
      WizardApproval(
        choice: approval,
        rules: _rules(state),
        today: state.today,
        nameOf: state.nameOf,
        arrear: true,
        onChanged: (next) => setState(() {
          approval = next;
          _dirty = true;
          problem = null;
        }),
      ),
      WizardRecap(
        note: _form.staff.map(state.nameOf).join(', '),
        facts: [
          (
            l10n.payrollWizardRecapNature,
            ManualNatureStep.lookOf(l10n, _form.nature).$1,
          ),
          (
            l10n.payrollPaymentsPeriod,
            PayrollPaymentLabels.monthTitle(context, _form.month),
          ),
          (l10n.payrollPaymentsTileAgents, '${_form.staff.length}'),
          (l10n.payrollWizardRecapTotal, _money(_form.totalInCents)),
        ],
      ),
    ],
  );

  List<WizardAction> _actions(
    AppLocalizations l10n,
    PayrollPaymentsState state,
  ) {
    if (step < 2) {
      final blocker = _form.blocker(state.settings);
      final ready = step == 0
          ? blocker != PayrollPaymentRule.empty
          : blocker == null;
      return [
        (
          label: step == 0
              ? l10n.payrollWizardManualStepNature
              : l10n.payrollWizardManualStepApproval,
          icon: Icons.arrow_forward_rounded,
          tone: KubaButtonTone.gold,
          onPressed: ready ? () => goTo(step + 1) : null,
        ),
      ];
    }
    final rules = _rules(state);
    return [
      (
        label: approval.declared
            ? l10n.payrollWizardManualDeclare
            : l10n.payrollWizardManualSubmit,
        icon: approval.declared
            ? Icons.receipt_long_outlined
            : Icons.send_outlined,
        tone: approval.declared ? KubaButtonTone.primary : KubaButtonTone.gold,
        onPressed: approval.declared
            ? (rules.blocker == null ? () => unawaited(send(_save)) : null)
            : (rules.canAsk ? () => unawaited(send(_save)) : null),
      ),
    ];
  }

  Future<WizardResult> _save() async {
    final l10n = AppLocalizations.of(context)!;
    final settings = cubit.state.settings;
    final outcome = await cubit.perform(
      () => cubit.commands.sendArrear(
        paymentContext,
        _form.draft,
        declaration: approval.declared
            ? approval.input(settings, newBatchId: const Uuid().v4)
            : null,
      ),
    );
    if (!outcome.isWritten) {
      return WizardResult.failed(
        PayrollPaymentLabels.problem(l10n, outcome, cubit.state.nameOf) ??
            l10n.payrollPaymentsFailed,
      );
    }
    if (mounted) notifyPayrollLocalWrite(context);
    return WizardResult.done(
      null,
      approval.declared
          ? l10n.payrollWizardManualDoneDeclared
          : l10n.payrollWizardManualDoneSubmitted,
    );
  }
}
