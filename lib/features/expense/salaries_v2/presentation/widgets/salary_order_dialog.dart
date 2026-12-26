import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_pill_button.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_signature_sheet_button.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_signature_sheet.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_mode_tabs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_confirm_overlay.dart';
import 'package:school_app_flutter/core/components/search/eteelo_search_field.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sliding_tabs.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_batch.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_order.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/bloc/salaries_cubit.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_batch_box.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_dialog_frame.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_order_agents.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_order_counters.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_order_header.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settlement.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_tone.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'ordre d'un mois (R4) : les compteurs, le versement en lot, les filtres
/// et les agents. Il suit le cubit : un versement s'y voit aussitôt.
class SalaryOrderDialog extends StatefulWidget {
  final String month;
  final bool canPay;
  final void Function(SalaryOrder order, SalaryAgent agent) onPay;
  final void Function(SalaryOrder order, SalaryAgent agent) onOpenAgent;
  final Future<SalaryBatchOutcome> Function(SalaryBatch batch, String reference)
  onPayBatch;

  /// Le tampon du lot est passé : la liste peut bouger.
  final VoidCallback onBatchShown;
  final VoidCallback onLedger;

  /// Le PDF de la feuille d'émargement ; `null` : la session n'y a pas droit.
  final SalarySheetLoader? onSheet;

  const SalaryOrderDialog({
    super.key,
    required this.month,
    required this.canPay,
    required this.onPay,
    required this.onOpenAgent,
    required this.onPayBatch,
    required this.onBatchShown,
    required this.onLedger,
    this.onSheet,
  });

  @override
  State<SalaryOrderDialog> createState() => _SalaryOrderDialogState();
}

class _SalaryOrderDialogState extends State<SalaryOrderDialog> {
  final _search = TextEditingController();

  /// `null` : l'ordre décide — « à régler » tant qu'il reste dû.
  bool? _toSettle;
  PayoutMode? _mode;
  PayrollSettlementStatus? _status;
  ({String label, String sub})? _stamp;
  List<SalaryAgent> _failed = const [];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<bool> _payBatch(SalaryBatch batch, String reference) async {
    final l10n = AppLocalizations.of(context)!;
    final outcome = await widget.onPayBatch(batch, reference);
    if (!mounted) return false;
    final sums = <String, int>{};
    for (final agent in outcome.paid) {
      sums[agent.currency] =
          (sums[agent.currency] ?? 0) +
          agent.settlement.plannedRemainingInCents;
    }
    final amount = SalaryLabels.amounts(sums);
    setState(() {
      _failed = outcome.failed;
      _stamp = outcome.paid.isEmpty
          ? null
          : (
              label: l10n.depSalStamp(amount),
              sub: l10n.depSalBatchDone(
                reference,
                outcome.paid.length,
                PayrollLabels.mode(l10n, batch.mode),
                amount,
              ),
            );
    });
    return outcome.paid.isNotEmpty;
  }

  List<SalaryAgent> _shown(SalaryOrder order, Set<String> lit) {
    final toSettle = _toSettle ?? order.isOpen;
    final wanted = SearchNormalizationHelper.normalize(_search.text);
    return [
      for (final agent in order.agents)
        // Celui qu'on vient de payer reste le temps de glisser dehors.
        if ((!toSettle ||
                agent.remainingInCents > 0 ||
                lit.contains(agent.id)) &&
            (_mode == null || agent.mode == _mode) &&
            (_status == null ||
                agent.status == _status ||
                lit.contains(agent.id)) &&
            (wanted.isEmpty ||
                SearchNormalizationHelper.normalize(
                  agent.name,
                ).contains(wanted)))
          agent,
    ];
  }

  bool _leaves(SalaryOrder order, SalaryAgent agent) =>
      ((_toSettle ?? order.isOpen) && agent.remainingInCents == 0) ||
      (_status != null && agent.status != _status);

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SalariesCubit, SalariesState>(
        builder: (context, state) {
          final order = state.view.order(widget.month);
          // L'ordre a disparu sous nos yeux : la paie a été renvoyée.
          if (order == null) return const SizedBox.shrink();
          return _dialog(
            context,
            order,
            state.lit,
            SalarySignatureSheet.of(order, state.snapshot.disbursements),
          );
        },
      );

  Widget _dialog(
    BuildContext context,
    SalaryOrder order,
    Set<String> lit,
    SalarySignatureSheet? sheet,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final canPay = widget.canPay && order.isOpen;
    final batchable =
        canPay &&
        SalaryBatch.modes.any((mode) => SalaryBatch.of(order, mode).count > 0);
    const gap = SizedBox(height: AppSpacing.md);
    return SalaryDialogFrame(
      maxWidth: AppDimensions.depOrderDialogWidth,
      eyebrow: l10n.depSalOrderEyebrow(
        order.reference,
        PayrollLabels.month(context, order.month),
      ),
      title: l10n.depSalOrderTitle,
      hint: SalaryOrderHeader.hintOf(context, order),
      glow: AppColors.terreCuite,
      headerBottom: SalaryOrderHeader(order: order),
      overlay: switch (_stamp) {
        (:final label, :final sub) => EtConfirmOverlay(
          label: label,
          sub: sub,
          onDone: () {
            if (!mounted) return;
            setState(() => _stamp = null);
            widget.onBatchShown();
          },
        ),
        null => null,
      },
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SalaryOrderCounters(
            order: order,
            selected: _status,
            onSelected: (status) => setState(() {
              _status = _status == status ? null : status;
              // Un compteur montre tous les siens, soldés compris.
              _toSettle = _status == null ? null : false;
            }),
          ),
          gap,
          if (batchable) SalaryBatchBox(order: order, onPay: _payBatch),
          if (sheet != null)
            if (widget.onSheet case final load?)
              SalarySignatureSheetBox(
                sheet: sheet,
                online: context.watch<NetworkStatusCubit>().state,
                reference: order.reference,
                load: load,
              ),
          if (_failed.isNotEmpty) ...[
            Semantics(
              liveRegion: true,
              child: PayrollTone.alert.notice(
                l10n.depSalBatchFailed(
                  _failed.length,
                  [for (final agent in _failed) agent.name].join(', '),
                ),
                icon: Icons.error_outline,
              ),
            ),
            gap,
          ],
          _filters(l10n, order),
          const SizedBox(height: AppSpacing.sm),
          EteeloSearchField(
            controller: _search,
            hint: l10n.depSalSearch,
            clearLabel: l10n.depSalClearFilters,
            radius: AppRadius.brMd,
            height: AppDimensions.depSearchHeight,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.sm),
          SalaryOrderAgents(
            order: order,
            agents: _shown(order, lit),
            lit: lit,
            leaves: (agent) => _leaves(order, agent),
            onPay: canPay ? (agent) => widget.onPay(order, agent) : null,
            onOpen: (agent) => widget.onOpenAgent(order, agent),
          ),
        ],
      ),
      leading: TextButton.icon(
        onPressed: widget.onLedger,
        style: TextButton.styleFrom(
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
          foregroundColor: AppColors.bleuArdoise,
        ),
        icon: const Icon(
          Icons.menu_book_outlined,
          size: AppDimensions.depRowActionIcon,
        ),
        label: Text(l10n.depSalLedger),
      ),
      actions: [
        if (order.isValidated)
          Text(
            order.isOpen
                ? _capitalized(
                    l10n.depSalLeft(SalaryLabels.amounts(order.remaining)),
                  )
                : l10n.depSalAllPaid,
            style: AppTypography.depControl.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: order.isOpen
                  ? AppColors.feeStatusPartialInk
                  : AppColors.feeStatusPaid,
            ),
          ),
        ExpensePillButton.dialog(
          label: l10n.depSalClose,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _filters(AppLocalizations l10n, SalaryOrder order) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      if (order.isValidated)
        ExpenseSlidingTabs<bool>(
          selected: _toSettle ?? order.isOpen,
          onSelected: (value) => setState(() {
            _toSettle = value;
            _status = null;
          }),
          tabs: [
            ExpenseSlidingTab(
              value: true,
              label: l10n.depSalFilterToSettle,
              count: order.agents.where((a) => a.remainingInCents > 0).length,
            ),
            ExpenseSlidingTab(
              value: false,
              label: l10n.depSalFilterAll,
              count: order.agents.length,
            ),
          ],
        ),
      SalaryModeTabs(
        selected: _mode,
        onSelected: (mode) => setState(() => _mode = mode),
      ),
    ],
  );
}

String _capitalized(String text) =>
    text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';
