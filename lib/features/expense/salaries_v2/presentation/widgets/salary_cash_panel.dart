import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_view.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_flow.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/helpers/salary_labels.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/widgets/salary_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La caisse du jour (R8) : salaires + avances en espèces = sortie de caisse.
/// Le remboursement d'une avance n'y entre jamais.
class SalaryCashPanel extends StatelessWidget {
  final SalariesView view;

  const SalaryCashPanel({super.key, required this.view});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String amount([SalaryFlowKind? kind]) =>
        SalaryLabels.amounts(SalaryFlow.totalsOf(view.cashToday(kind)));
    final boxes = [
      _box(
        l10n.depSalCashSalaries,
        amount(SalaryFlowKind.salary),
        l10n.depSalCashSalariesHint,
      ),
      _box(
        l10n.depSalCashAdvances,
        amount(SalaryFlowKind.advance),
        l10n.depSalCashAdvancesHint,
      ),
      _box(l10n.depSalCashOut, amount(), l10n.depSalCashOutHint, total: true),
    ];
    return SalaryPanel(
      icon: Icons.payments_outlined,
      ink: AppColors.terreCuite,
      soft: AppColors.terreCuiteSoft,
      title: l10n.depSalCashTitle(
        MaterialLocalizations.of(context).formatMediumDate(view.today),
      ),
      hint: l10n.depSalCashHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(
            builder: (context, box) {
              if (box.maxWidth < AppBreakpoints.detailCompactMax) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    boxes[0],
                    _sign('+'),
                    boxes[1],
                    _sign('='),
                    boxes[2],
                  ],
                );
              }
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: boxes[0]),
                    _sign('+'),
                    Expanded(child: boxes[1]),
                    _sign('='),
                    Expanded(child: boxes[2]),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          _repay(l10n),
        ],
      ),
    );
  }

  Widget _repay(AppLocalizations l10n) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(
      color: AppColors.feeStatusPartialSoft.withValues(alpha: 0.5),
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.orDoux.withValues(alpha: 0.35)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.info_outline,
          size: AppDimensions.depRowActionIcon,
          color: AppColors.feeStatusPartialInk,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '${l10n.depSalCashRepayLead} ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: l10n.depSalCashRepay),
              ],
            ),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _sign(String sign) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
    child: Center(
      child: Text(
        sign,
        style: AppTypography.titleLarge.copyWith(
          color: AppColors.textSecondary,
        ),
      ),
    ),
  );

  Widget _box(String label, String amount, String hint, {bool total = false}) =>
      Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: total ? null : AppColors.rtbGroupSurface,
          gradient: total
              ? const LinearGradient(
                  colors: [AppColors.bleuProfond, AppColors.bleuArdoise],
                )
              : null,
          borderRadius: AppRadius.brMd,
          border: total ? null : Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTypography.bodySmall.copyWith(
                color: total ? AppColors.orDoux : AppColors.textMutedAa,
              ),
            ),
            Text(
              amount,
              style: AppTypography.depTdbFigure.copyWith(
                color: total ? AppColors.kubaBannerOn : AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              hint,
              style: AppTypography.bodySmall.copyWith(
                color: total
                    ? AppColors.kubaBannerOnMuted
                    : AppColors.textMutedAa,
              ),
            ),
          ],
        ),
      );
}
