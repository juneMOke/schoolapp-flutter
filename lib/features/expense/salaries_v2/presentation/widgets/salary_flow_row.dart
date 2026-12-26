import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/list/expense_row_actions_v2.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une sortie du journal (R7) : à qui, pourquoi, par où, sa preuve.
class SalaryFlowRow extends StatelessWidget {
  final SalaryFlow flow;
  final StaffMember? member;
  final VoidCallback onOpen;

  const SalaryFlowRow({
    super.key,
    required this.flow,
    required this.member,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final advance = flow.kind == SalaryFlowKind.advance;
    final d = flow.disbursement;
    final mode = SalaryModePill(
      mode: flow.mode,
      label: SalaryLabels.channel(
        l10n,
        flow.mode,
        operator: d?.operator,
        bankName: d?.bankName,
      ),
    );
    final proof = Text(
      SalaryLabels.proof(l10n, flow),
      style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
    );
    final who = Row(
      children: [
        SalaryAvatar(member: member, id: flow.staffMemberId),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                member?.fullName ?? flow.staffMemberId,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.financeInk,
                ),
              ),
              Text(
                SalaryLabels.flowTitle(context, l10n, flow),
                style: AppTypography.bodySmall.copyWith(
                  color: advance
                      ? AppColors.feeStatusPartialInk
                      : AppColors.textMutedAa,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final amount = Text(
      MoneyFormat.format(flow.amount),
      style: AppTypography.titleSmall.copyWith(
        color: AppColors.financeInk,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final syncInk = RecordSyncPill.colorOf(flow.syncState);
    final sync = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: syncInk.withValues(alpha: 0.08),
        borderRadius: AppRadius.brPill,
        border: Border.all(color: syncInk.withValues(alpha: 0.25)),
      ),
      child: RecordSyncPill(state: flow.syncState),
    );
    final eye = ExpenseRowButton(
      icon: Icons.visibility_outlined,
      color: AppColors.bleuArdoise,
      fill: AppColors.depFilterOn,
      tooltip: l10n.depSalOpenFlow,
      onPressed: onOpen,
    );
    return Material(
      color: AppColors.surfaceRaised,
      child: InkWell(
        onTap: onOpen,
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.depFlowPadH,
                vertical: AppSpacing.sm,
              ),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: AppColors.border)),
              ),
              child: LayoutBuilder(
                builder: (context, box) =>
                    box.maxWidth < AppBreakpoints.detailCompactMax
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(child: who),
                              const SizedBox(width: AppSpacing.sm),
                              amount,
                            ],
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Wrap(
                                  spacing: AppSpacing.sm,
                                  runSpacing: AppSpacing.xs,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [mode, proof, sync],
                                ),
                              ),
                              eye,
                            ],
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(flex: 3, child: who),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: mode,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(flex: 2, child: proof),
                          const SizedBox(width: AppSpacing.md),
                          amount,
                          const SizedBox(width: AppSpacing.md),
                          sync,
                          const SizedBox(width: AppSpacing.sm),
                          eye,
                        ],
                      ),
              ),
            ),
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: AppDimensions.depRowEdge,
              child: ColoredBox(
                color: advance ? AppColors.orDoux : AppColors.bleuArdoise,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
