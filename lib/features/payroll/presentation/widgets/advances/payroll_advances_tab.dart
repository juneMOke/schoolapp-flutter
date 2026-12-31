import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_cubit.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/payroll_state.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advance_circuit_block.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advance_decisions.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advances_hero.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advances_list.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_advances_register.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/advances/payroll_debt_document_button.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dialogs/payroll_advance_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dialogs/payroll_reason_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/ledger/payroll_ledger_actions.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_loan_dialog.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/v2/payroll_filter_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Avances & prêts, une fois la tablette lue : le bandeau, le circuit de
/// dépense, puis le registre filtré. Le filtre vit dans le cubit (et
/// l'adresse) ; la recherche, ici.
class PayrollAdvancesTab extends StatefulWidget {
  final PayrollState state;
  final double width;

  const PayrollAdvancesTab({
    super.key,
    required this.state,
    required this.width,
  });

  @override
  State<PayrollAdvancesTab> createState() => _PayrollAdvancesTabState();
}

class _PayrollAdvancesTabState extends State<PayrollAdvancesTab> {
  final _circuit = GlobalKey();
  String _text = '';

  PayrollState get _state => widget.state;

  @override
  Widget build(BuildContext context) {
    final register = PayrollAdvancesRegister.of(_state.snapshot);
    final canWrite = PermissionGate.allows(
      context,
      kPayrollWriteAccess.requires,
    );
    // Une demande est une dépense : le serveur exige `hr.pay.read` et le
    // droit d'écrire une dépense — la même règle que Dépenses ▸ Nouvelle
    // demande. L'octroi direct d'avant le type (T11) reste sous `hr.pay.write`.
    final canRequest =
        _state.snapshot.settings.grantsAdvances &&
            _state.snapshot.staffAdvanceTypeId != null
        ? PermissionGate.allows(
            context,
            const [Perm.hrPayRead, Perm.expenseWrite],
            // Les deux : `hr.pay.read` seul montrait un dépôt refusé en 403.
            requiresAll: true,
          )
        : canWrite;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        PayrollAdvancesHero(
          width: widget.width,
          state: _state,
          onCreate: canRequest ? _grant : null,
          onCircuit: _toCircuit,
        ),
        if (register.circuit.isNotEmpty)
          PayrollAdvanceCircuitBlock(key: _circuit, register: register),
        if (register.isEmpty)
          _nothing(canRequest)
        else ...[
          _filters(register),
          _list(register, canWrite: canWrite),
        ],
      ],
    );
  }

  Widget _nothing(bool canRequest) {
    final l10n = AppLocalizations.of(context)!;
    return EteeloEmptyResult(
      label: l10n.payrollLoansEmpty,
      description: l10n.payrollLoansEmptyHint,
      medallionIcon: Icons.volunteer_activism_outlined,
      fullWidthCard: true,
      primaryAction: canRequest
          ? EteeloButton.primary(
              label: l10n.payrollLoansFile,
              icon: Icons.add,
              size: EteeloButtonSize.regular,
              onPressed: _grant,
              fullWidth: false,
            )
          : null,
    );
  }

  Widget _filters(PayrollAdvancesRegister register) {
    final l10n = AppLocalizations.of(context)!;
    return PayrollFilterBar<PayrollAdvanceFilter>(
      filterLabel: l10n.payrollLoansFilter,
      selected: _state.advanceFilter,
      onSelected: context.read<PayrollCubit>().setAdvanceFilter,
      text: _text,
      onText: (text) => setState(() => _text = text),
      options: [
        for (final (filter, label, dot) in [
          (
            PayrollAdvanceFilter.ongoing,
            l10n.payrollAdvancesFilterOngoing,
            AppColors.gestureWarn,
          ),
          (
            PayrollAdvanceFilter.settled,
            l10n.payrollAdvancesFilterSettled,
            AppColors.gestureOk,
          ),
          (
            PayrollAdvanceFilter.refused,
            l10n.payrollAdvancesFilterRefused,
            AppColors.error,
          ),
          (PayrollAdvanceFilter.all, l10n.payrollAdvancesFilterAll, null),
        ])
          (
            value: filter,
            label: label,
            dot: dot,
            count: register.count(filter),
          ),
      ],
    );
  }

  Widget _list(PayrollAdvancesRegister register, {required bool canWrite}) {
    final filter = _state.advanceFilter;
    final view = _state.view;
    final shown = register.visible(filter, _text);
    if (shown.isEmpty || view == null) return _noMatch(filter);
    return PayrollAdvancesList(
      entries: shown,
      snapshot: _state.snapshot,
      view: view,
      question: (filter, _text),
      onOpen: (advance) => _open(register, advance),
      onCancel: canWrite ? _cancel : null,
    );
  }

  Widget _noMatch(PayrollAdvanceFilter filter) {
    final l10n = AppLocalizations.of(context)!;
    final searching = _text.trim().isNotEmpty;
    return EteeloEmptyResult(
      label: l10n.payrollLoansFilterEmpty,
      description: searching
          ? l10n.payrollLoansFilterEmptySearch(_text.trim())
          : switch (filter) {
              PayrollAdvanceFilter.ongoing =>
                l10n.payrollLoansFilterEmptyOngoing,
              PayrollAdvanceFilter.settled =>
                l10n.payrollLoansFilterEmptySettled,
              PayrollAdvanceFilter.refused =>
                l10n.payrollLoansFilterEmptyRefused,
              PayrollAdvanceFilter.all => null,
            },
      medallionIcon: Icons.search_rounded,
      fullWidthCard: true,
      primaryAction: searching || filter != PayrollAdvanceFilter.all
          ? EteeloButton.secondary(
              label: l10n.payrollShowAll,
              onPressed: () {
                setState(() => _text = '');
                context.read<PayrollCubit>().setAdvanceFilter(
                  PayrollAdvanceFilter.all,
                );
              },
              fullWidth: false,
            )
          : null,
    );
  }

  /// Une demande de dépense dès que le type `STAFF_ADVANCE` est semé (B5) ;
  /// avant, l'avance s'accorde en direct (T11).
  Future<void> _grant() async {
    final cubit = context.read<PayrollCubit>();
    final l10n = AppLocalizations.of(context)!;
    final asRequest = _state.snapshot.staffAdvanceTypeId != null;
    final draft = await PayrollAdvanceDialog.show(
      context,
      PayrollAdvanceDialog(
        snapshot: _state.snapshot,
        today: _state.today,
        asRequest: asRequest,
      ),
    );
    if (draft == null || !mounted) return;
    if (asRequest) {
      await cubit.perform(
        (commands) => commands.requestAdvance(
          cubit.state.snapshot,
          draft,
          title: l10n.payrollAdvanceExpenseTitle,
          today: DateTime.parse(_state.today),
          amount: MoneyFormat.format(draft.amount),
          recordedByName: PayrollAdvanceDecisions.sessionAgentName(context),
        ),
      );
      return;
    }
    await cubit.perform(
      (commands) => commands.grantAdvance(
        cubit.state.snapshot,
        draft,
        name: PayrollLedgerActions(context).nameOf(draft.staffMemberId),
        amount: MoneyFormat.format(draft.amount),
      ),
    );
  }

  Future<void> _cancel(SalaryAdvance advance) async {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<PayrollCubit>();
    final reason = await PayrollReasonDialog.show(
      context,
      title: l10n.payrollAdvanceCancel,
      confirmLabel: l10n.payrollAdvanceCancel,
      destructive: true,
    );
    if (reason == null || !mounted) return;
    await cubit.perform(
      (commands) =>
          commands.cancelAdvance(cubit.state.snapshot, advance, reason),
    );
  }

  void _toCircuit() {
    final target = _circuit.currentContext;
    if (target != null) unawaited(Scrollable.ensureVisible(target));
  }

  void _open(PayrollAdvancesRegister register, SalaryAdvance advance) {
    final name =
        _state.snapshot.member(advance.staffMemberId)?.fullName ??
        advance.staffMemberId;
    final expenseId = advance.expenseId;
    unawaited(
      PayrollLoanDialog.show(
        context,
        PayrollLoanDialog(
          name: name,
          advance: advance,
          history: _state.history,
          showManage: false,
          document: expenseId == null || !advance.isLive
              ? null
              : PayrollDebtDocumentButton(
                  cubit: context.read<PayrollCubit>(),
                  expenseId: expenseId,
                  name: name,
                  number: register.numberOf(expenseId),
                ),
        ),
      ),
    );
  }
}
