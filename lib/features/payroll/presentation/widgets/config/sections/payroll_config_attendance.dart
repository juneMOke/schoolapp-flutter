import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_working_days.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_diff.dart';
import 'package:school_app_flutter/features/payroll/domain/services/settings/payroll_settings_impact.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_dashboard_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_labels.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_inputs.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_section_card.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/config/payroll_config_simulation.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Temps & absences : les jours ouvrés des six prochains mois, ce que vaut une
/// journée, et si l'absence se retient. La base du calcul ne se choisit pas
/// (contrat §11) : c'est toujours le brut sur les jours ouvrés du mois.
class PayrollConfigAttendance extends StatelessWidget {
  final PayrollConfigForm form;

  /// Le mois en cours, `YYYY-MM`.
  final String month;

  const PayrollConfigAttendance({
    super.key,
    required this.form,
    required this.month,
  });

  static const _months = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final draft = form.draft;
    final currency = draft.base.firstCurrency;
    final gross = PayrollConfigSimulation.defaultGross(currency);
    return PayrollConfigSectionCard(
      section: PayrollSettingsSection.attendance,
      form: form,
      children: [
        PayrollConfigHint(l10n.payrollCfgAttendanceNote),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (var i = 0; i < _months; i++)
              _MonthDays(month: PayrollMonth.add(month, i), current: i == 0),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: AppRadius.brLg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs / 2,
            children: [
              PayrollConfigHint(
                l10n.payrollCfgDayTitle(PayrollLabels.month(context, month)),
              ),
              Text(
                l10n.payrollCfgDayFormula(PayrollWorkingDays.of(month)),
                style: AppTypography.titleMedium.copyWith(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              PayrollConfigHint(
                l10n.payrollCfgDayExample(
                  PayrollLabels.money(
                    PayrollSettingsSimulation.dayValue(gross, month),
                    currency,
                  ),
                  PayrollLabels.money(gross, currency),
                ),
              ),
            ],
          ),
        ),
        PayrollConfigSwitch(
          form: form,
          field: 'absenceDeductionEnabled',
          hint: l10n.payrollCfgAbsenceHint,
          value: draft.edited.absenceDeductionEnabled,
          onChanged: (value) =>
              draft.edit((s) => s.copyWith(absenceDeductionEnabled: value)),
        ),
      ],
    );
  }
}

class _MonthDays extends StatelessWidget {
  final String month;
  final bool current;

  const _MonthDays({required this.month, required this.current});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MergeSemantics(
      child: Container(
        constraints: const BoxConstraints(
          minWidth: AppDimensions.payrollCfgMonth,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: current ? AppColors.terreCuiteSoft : AppColors.surfaceRaised,
          borderRadius: AppRadius.brLg,
          border: Border.all(
            color: current ? AppColors.terreCuite : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              PayrollDashboardLabels.monthShort(l10n, month),
              style: AppTypography.labelMedium.copyWith(
                color: current
                    ? AppColors.terreCuiteDark
                    : AppColors.textMutedAa,
              ),
            ),
            Text(
              l10n.payrollCfgDaysValue(PayrollWorkingDays.of(month)),
              style: AppTypography.titleMedium.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
