import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/charts/eteelo_split_bar.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_impact.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/dashboard/payroll_dashboard_equation.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Brut − retenues = net, puis ce que l'agent coûte à l'école.
class PayrollConfigSimulationResult extends StatelessWidget {
  final PayrollSettingsSimulation result;

  const PayrollConfigSimulationResult({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final line = result.line;
    final deductions = line.deductions;
    String money(int cents) => PayrollLabels.money(cents, line.currency);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _row(
          l10n.payrollCfgSimGrossTotal,
          money(line.grossInCents),
          strong: true,
        ),
        _taken(l10n, l10n.payrollCfgSimLegal, result.legalInCents),
        _taken(l10n, l10n.payrollCfgSimAbsence, deductions.absenceInCents),
        _taken(l10n, l10n.payrollCfgSimAdvance, line.advanceInCents),
        _taken(l10n, l10n.payrollCfgSimChildcare, deductions.childcareInCents),
        _taken(
          l10n,
          l10n.payrollCfgSimTotal,
          result.deductionsInCents,
          strong: true,
        ),
        const SizedBox(height: AppSpacing.md),
        _net(l10n),
        const SizedBox(height: AppSpacing.sm),
        _row(
          l10n.payrollCfgSimEmployer,
          money(result.employerCostInCents),
          last: true,
        ),
      ],
    );
  }

  Widget _taken(
    AppLocalizations l10n,
    String label,
    int cents, {
    bool strong = false,
  }) => _row(
    label,
    cents == 0
        ? l10n.payrollCfgValueNone
        : PayrollDashboardLabels.minus(cents, result.line.currency),
    strong: strong,
    color: cents == 0 ? AppColors.textMutedAa : AppColors.error,
  );

  Widget _row(
    String label,
    String value, {
    bool strong = false,
    bool last = false,
    Color color = AppColors.financeInk,
  }) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: last
          ? null
          : const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                color: strong ? AppColors.financeInk : AppColors.textSecondary,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
              ),
            ),
          ),
          Text(
            value,
            style: AppTypography.finance.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _net(AppLocalizations l10n) {
    final line = result.line;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        borderRadius: AppRadius.brLg,
        gradient: LinearGradient(
          colors: [AppColors.kubaBannerStart, AppColors.kubaBannerEnd],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          MergeSemantics(
            child: Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: Text(
                    l10n.payrollCfgSimNet,
                    style: AppTypography.labelLarge.copyWith(
                      color: AppColors.kubaBannerOn,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Flexible(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: PayrollBannerFigure(
                      cents: line.netInCents,
                      currency: line.currency,
                      size: AppTypography.headlineMedium.fontSize!,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ExcludeSemantics(
            child: EteeloSplitBar(
              showLegend: false,
              semanticsLabel: l10n.payrollCfgSimNet,
              segments: [
                EteeloSplitBarSegment(
                  label: l10n.payrollCfgSimNet,
                  valueLabel: '',
                  value: line.netInCents,
                  color: AppColors.hrPresRecapBarEnd,
                ),
                EteeloSplitBarSegment(
                  label: l10n.payrollCfgSimTotal,
                  valueLabel: '',
                  value: result.deductionsInCents,
                  color: AppColors.resultsBannerDanger,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
