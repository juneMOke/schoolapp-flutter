import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_cells.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dash_table.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_loans_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le détail d'un prêt ou d'une avance, et son échéancier servi (R14).
class PayrollLoanPopin extends StatelessWidget {
  final PayrollDashboardAdvance advance;

  /// Comment il a été versé, quand la tablette le sait.
  final PayoutMode? payout;
  final VoidCallback onManage;

  const PayrollLoanPopin({
    super.key,
    required this.advance,
    required this.payout,
    required this.onManage,
  });

  static Future<void> show(BuildContext context, PayrollLoanPopin popin) =>
      showKubaPopin<void>(context, popin);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final day = PayrollLabels.day(context, advance.grantedOn);
    return KubaPopin(
      width: AppDimensions.payrollTbPopin,
      overtitle: advance.isLoan
          ? l10n.payrollTbLoanHead(advance.installments, day)
          : l10n.payrollTbAdvanceHead(day),
      title: advance.fullName,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          _summary(context, l10n),
          if (advance.schedule.isNotEmpty) ...[
            Semantics(
              header: true,
              child: Text(
                l10n.payrollTbSchedule,
                style: AppTypography.titleSmall.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _schedule(context, l10n),
          ],
        ],
      ),
      actions: [
        KubaButton(
          label: l10n.payrollClose,
          tone: KubaButtonTone.outline,
          onPressed: () => Navigator.of(context).pop(),
        ),
        KubaButton(
          label: l10n.payrollTbManageLoans,
          icon: Icons.arrow_forward_rounded,
          onPressed: () {
            Navigator.of(context).pop();
            onManage();
          },
        ),
      ],
    );
  }

  Widget _summary(BuildContext context, AppLocalizations l10n) {
    final percent = PayrollLoansTable.percent(advance);
    final about = [
      if (PayrollLoansTable.reason(l10n, advance) case final reason?)
        l10n.payrollTbReason(reason),
      if (advance.reason == SalaryAdvanceReason.other) ?advance.reasonDetail,
      if (payout case final mode?)
        switch (mode) {
          PayoutMode.cash => l10n.payrollTbPaidCash,
          PayoutMode.mobileMoney => l10n.payrollTbPaidMobile,
          PayoutMode.bank => l10n.payrollTbPaidBank,
        },
    ].join(' · ');
    Widget figure(String label, int cents, Color ink) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: AppTypography.labelSmall.copyWith(
            color: AppColors.textMutedAa,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          PayrollLabels.money(cents, advance.currency),
          style: AppTypography.titleMedium.copyWith(
            color: ink,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.finFeesIconSoft,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Semantics(
            label: l10n.payrollTbRepaidA11y(percent),
            excludeSemantics: true,
            child: SizedBox.square(
              dimension: AppDimensions.payrollTbRing,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ResultsRing(
                    fraction: advance.repaidShare,
                    size: AppDimensions.payrollTbRing,
                    stroke: AppDimensions.payrollTbRingStroke,
                    color: AppColors.gestureWarn,
                    completeColor: AppColors.vertSavane,
                    replayKey: advance.advanceId,
                  ),
                  MediaQuery.withNoTextScaling(
                    child: Text(
                      '$percent %',
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.financeInk,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                Wrap(
                  spacing: AppSpacing.xl,
                  runSpacing: AppSpacing.sm,
                  children: [
                    figure(
                      l10n.payrollTbAmount,
                      advance.amountInCents,
                      AppColors.financeInk,
                    ),
                    figure(
                      l10n.payrollTbRepaidAmount,
                      advance.repaidInCents,
                      AppColors.gestureOk,
                    ),
                    figure(
                      l10n.payrollDashColRemaining,
                      advance.remainingInCents,
                      AppColors.gestureWarn,
                    ),
                  ],
                ),
                if (about.isNotEmpty)
                  Text(
                    about,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _schedule(BuildContext context, AppLocalizations l10n) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: AppColors.surfaceRaised,
      borderRadius: AppRadius.brLg,
      border: Border.all(color: AppColors.border),
    ),
    child: Column(
      children: [
        for (final (index, part) in advance.schedule.indexed)
          ResultsCascade(
            index: index,
            stagger: AppMotion.stagger,
            child: _installment(context, l10n, index, part),
          ),
      ],
    ),
  );

  Widget _installment(
    BuildContext context,
    AppLocalizations l10n,
    int index,
    PayrollDashboardInstallment part,
  ) {
    final (label, ink, soft) = switch (part.state) {
      PayrollInstallmentState.taken => (
        l10n.payrollTbTaken,
        AppColors.gestureOk,
        AppColors.gestureOkSoft,
      ),
      PayrollInstallmentState.current => (
        l10n.payrollTbColThisMonth,
        AppColors.presenceMarkLateInk,
        AppColors.gestureWarnSoft,
      ),
      PayrollInstallmentState.notTaken => (
        l10n.payrollTbNotTaken,
        AppColors.presenceMarkAbsentInk,
        AppColors.gestureDangerSoft,
      ),
      PayrollInstallmentState.upcoming => (
        l10n.payrollTbUpcoming,
        AppColors.textSecondary,
        AppColors.surfaceAlt,
      ),
    };
    final current = part.state == PayrollInstallmentState.current;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: current ? AppColors.gestureWarnSoft : null,
          border: index == 0
              ? null
              : const Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: soft, shape: BoxShape.circle),
              child: SizedBox.square(
                dimension: AppDimensions.payrollTbRank,
                child: Center(
                  child: MediaQuery.withNoTextScaling(
                    child: Text(
                      '${index + 1}',
                      style: AppTypography.labelSmall.copyWith(
                        color: ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(
                PayrollDashboardLabels.monthTitle(context, part.month),
                style: AppTypography.finance.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: PayrollDashPill(label: label, ink: ink, soft: soft),
              ),
            ),
            PayrollDashTable.figure(
              PayrollDashboardLabels.minus(
                part.amountInCents,
                advance.currency,
              ),
              strong: true,
            ),
          ],
        ),
      ),
    );
  }
}
