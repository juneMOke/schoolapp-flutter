import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_advance_flow.dart';
import 'package:school_app_flutter/features/finance/presentation/widgets/common/fee_progress_parts.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une avance suivie jusqu'à son dernier franc (R9) : sa sortie, ce qui en a
/// été retenu, ce qui reste.
class SalaryAdvanceLine extends StatelessWidget {
  final SalaryAdvanceFlow flow;

  /// Le nom de l'agent en tête, dans la liste ; `null` sur sa propre fiche.
  final String? name;

  const SalaryAdvanceLine({super.key, required this.flow, this.name});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final advance = flow.advance;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    final reason = (advance.reasonDetail ?? '').trim().isEmpty
        ? PayrollLabels.reason(l10n, advance.reason)
        : advance.reasonDetail!.trim();
    final who = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (name != null)
          Text(
            name!,
            style: AppTypography.titleSmall.copyWith(
              color: AppColors.financeInk,
            ),
          ),
        Text(
          l10n.depSalAdvOut(
            reason,
            PayrollLabels.day(context, advance.grantedOn),
            PayrollLabels.mode(l10n, advance.mode),
          ),
          style: muted,
        ),
      ],
    );
    final track = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                flow.withheldMonths.isEmpty
                    ? l10n.depSalAdvNotYet
                    : l10n.depSalAdvWithheld(
                        [
                          for (final month in flow.withheldMonths)
                            PayrollLabels.monthShort(l10n, month),
                        ].join(', '),
                      ),
                style: muted,
              ),
            ),
            Text(
              l10n.depSalPercent((flow.progress * 100).floor()),
              style: muted,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        FeeProgressBar(
          progress: flow.progress,
          fill: advance.isSettled ? AppColors.feeStatusPaid : AppColors.orDoux,
        ),
      ],
    );
    final amount = Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          MoneyFormat.format(advance.amount),
          style: AppTypography.titleSmall.copyWith(
            color: AppColors.financeInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          advance.isSettled
              ? l10n.depSalAdvSettled
              : l10n.depSalLeft(
                  MoneyFormat.format(
                    Money(advance.remainingInCents, advance.amount.currency),
                  ),
                ),
          style: AppTypography.labelSmall.copyWith(
            color: advance.isSettled
                ? AppColors.feeStatusPaid
                : AppColors.textMutedAa,
          ),
        ),
        if (flow.carriedOver)
          Text(
            l10n.depSalAdvCarried,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.feeStatusPartialInk,
              fontWeight: FontWeight.w700,
            ),
          ),
      ],
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth < AppBreakpoints.detailCompactMax
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: who),
                    const SizedBox(width: AppSpacing.sm),
                    amount,
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                track,
              ],
            )
          : Row(
              children: [
                Expanded(flex: 3, child: who),
                const SizedBox(width: AppSpacing.md),
                Expanded(flex: 3, child: track),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: amount,
                  ),
                ),
              ],
            ),
    );
  }
}
