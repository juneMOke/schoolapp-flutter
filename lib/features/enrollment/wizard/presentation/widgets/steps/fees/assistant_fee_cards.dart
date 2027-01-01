import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/forms/wizard_fields_grid.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/enrollment_fee_summary.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les montants, devise par devise, jamais additionnés ni convertis.
String formatMoneys(List<Money> amounts) =>
    amounts.map(MoneyFormat.compact).join(' + ');

/// Les deux cartes (à payer à l'inscription, total de l'année) et le détail
/// ligne à ligne, chaque ligne avec sa part de l'année dans sa devise.
class AssistantFeeCards extends StatelessWidget {
  final EnrollmentFeeSummary summary;
  final AssistantState state;

  const AssistantFeeCards({
    super.key,
    required this.summary,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final group = state.structure
        .where((g) => g.group.id == state.form.target.levelGroupId)
        .firstOrNull;
    final level = group?.levels
        .where((l) => l.id == state.form.target.levelId)
        .firstOrNull;
    final maxByCurrency = <String, int>{};
    for (final line in summary.lines) {
      final m = maxByCurrency[line.currency] ?? 0;
      if (line.amountInCents > m) {
        maxByCurrency[line.currency] = line.amountInCents;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WizardFieldsGrid(
          maxColumns: 2,
          fields: [
            WizardGridField(
              _Kpi(
                label: l10n.asstFeesDueAtEnrollment,
                amounts: summary.dueAtEnrollment.isEmpty
                    ? [Money(0, summary.yearTotal.first.currency)]
                    : summary.dueAtEnrollment,
                hint: l10n.asstFeesDueHint,
                tint: AppColors.orDoux,
              ),
            ),
            WizardGridField(
              _Kpi(
                label: l10n.asstFeesYearTotal(level?.name ?? ''),
                amounts: summary.yearTotal,
                hint: l10n.asstFeesSchedule(
                  (group?.group.name ?? '').toLowerCase(),
                  state.academicYearName ?? '',
                ),
                tint: AppColors.bleuArdoise,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.brMd,
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              for (final (i, line) in summary.lines.indexed)
                EteeloEntrance(
                  index: i + 2,
                  child: _Line(
                    label: line.label,
                    amount: MoneyFormat.compact(
                      Money(line.amountInCents, line.currency),
                    ),
                    share: (maxByCurrency[line.currency] ?? 0) == 0
                        ? 0
                        : line.amountInCents / maxByCurrency[line.currency]!,
                    enrollmentFee: EnrollmentFeeSummary.isEnrollmentFee(
                      line.feeCode,
                    ),
                    last: i == summary.lines.length - 1,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  final String label;

  /// Un montant par devise : il monte vers sa valeur quand il est seul ;
  /// plusieurs devises se lisent posées, jamais additionnées.
  final List<Money> amounts;
  final String hint;
  final Color tint;

  const _Kpi({
    required this.label,
    required this.amounts,
    required this.hint,
    required this.tint,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.lg),
    decoration: BoxDecoration(
      color: tint.withValues(alpha: 0.10),
      borderRadius: AppRadius.brMd,
      border: Border.all(color: tint.withValues(alpha: 0.4)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.labelMedium.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        _KpiValue(amounts: amounts),
        Text(
          hint,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    ),
  );
}

class _Line extends StatelessWidget {
  final String label;
  final String amount;
  final double share;
  final bool enrollmentFee;
  final bool last;

  const _Line({
    required this.label,
    required this.amount,
    required this.share,
    required this.enrollmentFee,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: enrollmentFee ? AppColors.orDoux.withValues(alpha: 0.10) : null,
        border: last
            ? null
            : const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.bodyMedium.copyWith(
                color: AppColors.textPrimary,
                fontWeight: enrollmentFee ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          if (!compact) ...[
            SizedBox(
              width: AppDimensions.asstFeeBarWidth,
              child: ResultsGauge(
                percent: share * 100,
                height: AppDimensions.asstFeeBarHeight,
                track: AppColors.surfaceAlt,
                color: enrollmentFee
                    ? AppColors.asstStepFees
                    : AppColors.bleuArdoise,
              ),
            ),
            const SizedBox(width: AppSpacing.lg),
          ],
          // Colonne de largeur plancher : les barres restent alignées.
          ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: compact ? 0 : AppDimensions.asstFeeAmountMin,
            ),
            child: Text(
              amount,
              textAlign: TextAlign.end,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiValue extends StatelessWidget {
  final List<Money> amounts;

  const _KpiValue({required this.amounts});

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.headlineLarge.copyWith(
      fontFamily: AppTypography.labelLarge.fontFamily,
      color: AppColors.bleuProfond,
      fontWeight: FontWeight.w800,
    );
    if (amounts.length != 1) return Text(formatMoneys(amounts), style: style);
    final money = amounts.single;
    return ResultsCount(
      value: money.amountInCents.toDouble(),
      // Un montant rond compte par unités : pas de centimes qui défilent.
      format: (v) => MoneyFormat.compact(
        Money(
          money.amountInCents % 100 == 0 ? (v / 100).round() * 100 : v.round(),
          money.currency,
        ),
      ),
      style: style,
    );
  }
}
