import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_dialog_frame.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le détail d'une sortie (I8) : nature, date, voie, preuve, lot.
class SalaryFlowDialog extends StatelessWidget {
  final SalaryFlow flow;
  final StaffMember? member;

  /// Les versements du même lot, celui-ci compris.
  final int batchSize;

  /// Vers la fiche de l'agent.
  final VoidCallback onAgent;

  const SalaryFlowDialog({
    super.key,
    required this.flow,
    required this.member,
    required this.batchSize,
    required this.onAgent,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final d = flow.disbursement;
    final cash = flow.mode == PayoutMode.cash;
    final reference = d?.reference?.trim() ?? '';
    final name = member?.fullName ?? flow.staffMemberId;
    final number = switch (flow.mode) {
      PayoutMode.mobileMoney => d?.payoutPhone,
      PayoutMode.bank => d?.bankAccount,
      PayoutMode.cash => null,
    };
    final rows = [
      (l10n.depSalFlowNature, SalaryLabels.flowTitle(context, l10n, flow)),
      (
        l10n.depSalFlowDate,
        MaterialLocalizations.of(context).formatFullDate(flow.day),
      ),
      (l10n.depSalFlowWho, name),
      (
        l10n.depSalFlowMode,
        [
          SalaryLabels.channel(
            l10n,
            flow.mode,
            operator: d?.operator,
            bankName: d?.bankName,
          ),
          if ((number ?? '').trim().isNotEmpty) number!.trim(),
        ].join(' · '),
      ),
      if (!cash && reference.isNotEmpty) (l10n.depSalFlowRef, reference),
      if (d?.batchId != null)
        (l10n.depSalFlowBatch, l10n.depSalFlowBatchOf(batchSize)),
      if (cash)
        (
          l10n.depSalFlowProof,
          d == null ? l10n.depSalProofAdvance : l10n.depSalProofSigned,
        ),
      (
        l10n.depSalFlowTill,
        cash ? l10n.depSalTillOut : l10n.depSalProofOutside,
      ),
    ];
    return SalaryDialogFrame(
      maxWidth: AppDimensions.depFlowDialogWidth,
      eyebrow: l10n.depSalOpenFlow,
      title: MoneyFormat.format(flow.amount),
      headerBottom: Text(
        name,
        style: AppTypography.bodyMedium.copyWith(
          color: AppColors.kubaBannerOnMuted,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      label,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMutedAa,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    flex: 3,
                    child: Text(
                      value,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.financeInk,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: RecordSyncPill(state: flow.syncState),
          ),
        ],
      ),
      actions: [
        EteeloButton.ghost(
          label: l10n.depSalOpenAgent,
          onPressed: onAgent,
          fullWidth: false,
        ),
        EteeloButton.secondary(
          label: l10n.depSalClose,
          onPressed: () => Navigator.of(context).pop(),
          fullWidth: false,
        ),
      ],
    );
  }
}
