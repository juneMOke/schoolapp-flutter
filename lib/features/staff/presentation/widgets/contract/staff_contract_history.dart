import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/core/formatters/local_date_time_format.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/app_confirmation_dialog.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_period.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_contract_timeline.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_texts.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_contract_tone.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'historique du contrat, du plus récent au plus ancien : chaque période, et
/// celles que l'on a corrigées. Sans droit sur la paie, la frise de la fiche
/// suffit : statuts et dates, aucun montant.
class StaffContractHistory extends StatelessWidget {
  final StaffAgentState state;
  final String today;
  final ValueChanged<StaffContract>? onCancel;
  final ValueChanged<StaffContract>? onRetry;
  final ValueChanged<StaffContract>? onDiscard;

  const StaffContractHistory({
    super.key,
    required this.state,
    required this.today,
    this.onCancel,
    this.onRetry,
    this.onDiscard,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final periods = state.member?.contracts ?? const <StaffContractPeriod>[];
    final entries = state.contracts.isNotEmpty
        ? [for (final c in state.contracts) (period: c.asPeriod, contract: c)]
        : [for (final p in periods) (period: p, contract: null)];
    entries.sort(
      (a, b) => a.period.effectiveFrom.compareTo(b.period.effectiveFrom),
    );
    final currentId = StaffContractTimeline.currentAt(
      periods,
      today,
    )?.contractId;
    final rows = <Widget>[];
    // Le statut d'avant se lit parmi les périodes vivantes : une période
    // corrigée n'a jamais compté.
    StaffContractKind? before;
    var first = true;
    for (final (:period, :contract) in entries) {
      final dead =
          contract != null &&
          (contract.isCorrected ||
              contract.syncState == RecordSyncState.failed);
      rows.add(
        _Entry(
          title: _title(l10n, period, before, first: first && !dead),
          period: period,
          contract: contract,
          current: !dead && period.contractId == currentId,
          upcoming: !dead && period.effectiveFrom.compareTo(today) > 0,
          onCancel: dead ? null : onCancel,
          onRetry: onRetry,
          onDiscard: onDiscard,
        ),
      );
      if (!dead) {
        before = period.kind;
        first = false;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.hrAgentHistory, style: AppTypography.titleSmall),
        ),
        ...rows.reversed,
      ],
    );
  }

  String _title(
    AppLocalizations l10n,
    StaffContractPeriod period,
    StaffContractKind? before, {
    required bool first,
  }) {
    final contract = StaffContractTexts.title(l10n, period.kind);
    if (first) {
      final job = state.member?.jobTitle?.trim() ?? '';
      return job.isEmpty ? contract : l10n.hrAgentHistoryEntry(job, contract);
    }
    return before == period.kind
        ? l10n.hrAgentHistoryTerms(contract)
        : l10n.hrAgentHistoryChange(contract);
  }
}

class _Entry extends StatelessWidget {
  final String title;
  final StaffContractPeriod period;
  final StaffContract? contract;
  final bool current;
  final bool upcoming;
  final ValueChanged<StaffContract>? onCancel;
  final ValueChanged<StaffContract>? onRetry;
  final ValueChanged<StaffContract>? onDiscard;

  const _Entry({
    required this.title,
    required this.period,
    required this.contract,
    required this.current,
    required this.upcoming,
    required this.onCancel,
    required this.onRetry,
    required this.onDiscard,
  });

  Future<void> _confirmCancel(
    BuildContext context,
    StaffContract contract,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showAppConfirmationDialog(
      context: context,
      title: l10n.staffContractCancelConfirmTitle,
      message: l10n.staffContractCancelConfirmMessage,
      confirmLabel: l10n.hrAgentPeriodCancel,
      cancelLabel: l10n.staffContractCancelConfirmKeep,
      isDestructive: true,
    );
    if (confirmed && context.mounted) onCancel?.call(contract);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final contract = this.contract;
    final corrected = contract?.isCorrected ?? false;
    final failed = contract?.syncState == RecordSyncState.failed;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    final end = period.endsOn;
    final from = formatIsoDay(period.effectiveFrom);
    final amount = contract == null
        ? null
        : StaffContractTexts.amount(l10n, contract) ??
              StaffContractTexts.bonus(contract);
    final reason = contract?.correctionReason?.trim() ?? '';
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.tight),
            child: Icon(
              Icons.circle,
              size: 10,
              color: corrected || failed
                  ? AppColors.outlineQuiet
                  : StaffContractTone.of(period.kind).color,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      title,
                      style: AppTypography.titleSmall.copyWith(
                        decoration: corrected
                            ? TextDecoration.lineThrough
                            : null,
                        color: corrected
                            ? AppColors.textMutedAa
                            : AppColors.textPrimary,
                      ),
                    ),
                    if (current) Text(l10n.staffContractCurrent, style: muted),
                    if (upcoming)
                      Text(l10n.hrAgentPeriodUpcoming, style: muted),
                    if (corrected)
                      Text(l10n.hrAgentPeriodCorrected, style: muted),
                    if (contract != null &&
                        contract.syncState != RecordSyncState.synced)
                      RecordSyncPill(state: contract.syncState),
                  ],
                ),
                Text(
                  [
                    end == null
                        ? l10n.staffContractFrom(from)
                        : l10n.staffContractBetween(from, formatIsoDay(end)),
                    ?amount,
                  ].join(' · '),
                  style: muted,
                ),
                if (reason.isNotEmpty)
                  Text(l10n.hrAgentPeriodReason(reason), style: muted),
                if (contract?.syncError case final error?)
                  Text(
                    l10n.staffContractRejected(error),
                    style: muted.copyWith(color: AppColors.error),
                  ),
                if (contract != null) ..._gestures(context, l10n, contract),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _gestures(
    BuildContext context,
    AppLocalizations l10n,
    StaffContract contract,
  ) => [
    if (contract.syncState == RecordSyncState.failed && onRetry != null)
      EteeloButton.ghost(
        label: l10n.hrAgentRetry,
        icon: Icons.refresh,
        fullWidth: false,
        onPressed: () => onRetry!(contract),
      ),
    if (onDiscard != null &&
        (contract.syncState == RecordSyncState.failed ||
            contract.correctionRefused))
      EteeloButton.ghost(
        label: l10n.hrAgentRefusalDiscard,
        icon: Icons.close,
        fullWidth: false,
        onPressed: () => onDiscard!(contract),
      ),
    if (onCancel != null)
      EteeloButton.ghost(
        label: l10n.hrAgentPeriodCancel,
        icon: Icons.block_outlined,
        fullWidth: false,
        onPressed: () => _confirmCancel(context, contract),
      ),
  ];
}
