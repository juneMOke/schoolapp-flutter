import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_loan_schedule.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_debt_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_loan_ring.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'échéancier d'une avance ou d'un prêt : ce qui est rendu, ce qui reste, et
/// chaque mois. Rend `true` si l'on veut gérer les prêts.
class PayrollLoanDialog extends StatelessWidget {
  final String name;
  final SalaryAdvance advance;
  final List<PayrollMonthView> history;

  /// Faux depuis Avances & prêts, où l'on y est déjà.
  final bool showManage;

  /// « Reconnaissance de dette », quand elle s'imprime.
  final Widget? document;

  const PayrollLoanDialog({
    super.key,
    required this.name,
    required this.advance,
    required this.history,
    this.showManage = true,
    this.document,
  });

  static Future<bool> show(
    BuildContext context,
    PayrollLoanDialog dialog,
  ) async => await showKubaPopin<bool>(context, dialog) ?? false;

  static String kind(AppLocalizations l10n, SalaryAdvance advance) =>
      advance.installments > 1
      ? l10n.payrollAgentAdvanceLoan(advance.installments)
      : l10n.payrollAgentAdvanceSingle;

  static String reason(AppLocalizations l10n, SalaryAdvance advance) {
    final detail = advance.reasonDetail?.trim() ?? '';
    return detail.isEmpty ? PayrollLabels.reason(l10n, advance.reason) : detail;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final schedule = PayrollLoanSchedule.of(advance, history);
    return KubaPopin(
      width: AppDimensions.finCollectPopinWidth,
      overtitle: l10n.payrollLoanGranted(
        kind(l10n, advance),
        PayrollLabels.dated(context, advance.grantedOn),
      ),
      title: name,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          _summary(l10n),
          if (schedule.isNotEmpty) ...[
            Text(l10n.payrollLoanSchedule, style: AppTypography.titleSmall),
            KubaPopinCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, entry) in schedule.indexed) ...[
                    if (i > 0)
                      const Divider(
                        height: AppSpacing.lg,
                        color: AppColors.border,
                      ),
                    _installment(context, l10n, entry, i + 1),
                  ],
                ],
              ),
            ),
          ],
          ?document,
        ],
      ),
      actions: [
        KubaButton(
          tone: KubaButtonTone.outline,
          label: l10n.payrollClose,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        if (showManage)
          KubaButton(
            label: l10n.payrollLoanManage,
            icon: Icons.arrow_forward_rounded,
            onPressed: () => Navigator.of(context).pop(true),
          ),
      ],
    );
  }

  Widget _summary(AppLocalizations l10n) {
    final total = advance.amount.amountInCents;
    final left = advance.remainingInCents;
    final currency = advance.amount.currency;
    Widget figure(String label, int cents, Color color) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          PayrollLabels.money(cents, currency),
          style: AppTypography.titleMedium.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
    return KubaPopinCard(
      child: Row(
        spacing: AppSpacing.lg,
        children: [
          PayrollLoanRing(
            advance: advance,
            size: AppDimensions.payrollRingSize,
          ),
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
                      l10n.payrollAdvanceColAmount,
                      total,
                      AppColors.textPrimary,
                    ),
                    figure(
                      l10n.payrollLoanRepaid,
                      total - left,
                      AppColors.gestureOk,
                    ),
                    figure(
                      l10n.payrollLoanLeft,
                      left,
                      left > 0 ? AppColors.gestureWarn : AppColors.textPrimary,
                    ),
                  ],
                ),
                Text(
                  l10n.payrollLoanReason(
                    reason(l10n, advance),
                    PayrollLabels.mode(l10n, advance.mode).toLowerCase(),
                  ),
                  style: AppTypography.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _installment(
    BuildContext context,
    AppLocalizations l10n,
    PayrollInstallment entry,
    int rank,
  ) {
    final tag = switch (entry.state) {
      PayrollInstallmentState.taken => PayrollTag(
        l10n.payrollLoanTaken,
        Icons.check_rounded,
        AppColors.gestureOk,
        AppColors.gestureOkSoft,
      ),
      PayrollInstallmentState.notTaken => PayrollTag(
        l10n.payrollLoanNotTaken,
        Icons.close_rounded,
        AppColors.error,
        AppColors.gestureDangerSoft,
      ),
      PayrollInstallmentState.current => PayrollTag(
        l10n.payrollLoanCurrent,
        Icons.schedule_rounded,
        AppColors.gestureWarn,
        AppColors.gestureWarnSoft,
      ),
      PayrollInstallmentState.upcoming => PayrollTag(
        l10n.payrollLoanUpcoming,
        Icons.more_horiz_rounded,
        AppColors.gestureNeutral,
        AppColors.gestureNeutralSoft,
      ),
    };
    return Row(
      spacing: AppSpacing.sm,
      children: [
        CircleAvatar(
          radius: AppSpacing.md,
          backgroundColor: tag.soft,
          child: Text(
            '$rank',
            style: AppTypography.labelSmall.copyWith(color: tag.ink),
          ),
        ),
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              Text(
                PayrollDebtLabels.monthTitle(context, entry.month),
                style: AppTypography.labelLarge,
              ),
              tag.pill(),
            ],
          ),
        ),
        Text(
          '− ${PayrollLabels.money(entry.amountInCents, advance.amount.currency)}',
          style: AppTypography.labelLarge.copyWith(
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
