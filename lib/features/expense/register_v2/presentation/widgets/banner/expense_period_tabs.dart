import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_layout.dart';
import 'package:school_app_flutter/core/components/dashboard/dashboard_range_fields.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_day.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_segments.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cinq périodes, les deux dates de « Période » et les jours comptés.
/// Une période venue d'un renvoi (« toutes dates ») ne surligne rien (R1).
class ExpensePeriodTabs extends StatelessWidget {
  final ExpenseRegisterPeriod period;
  final ExpenseDateRange? range;
  final DateTime today;
  final DateTime? yearStart;

  /// Un renvoi est affiché : aucune période n'est surlignée.
  final bool overridden;
  final ValueChanged<ExpenseRegisterPeriod> onChanged;

  /// L'année et ses dates, dites autrement que « Cette année ».
  final String? yearLabel;
  final String? yearWindow;

  /// Posées sur un panneau blanc (Dépenses salariales) et non sur le bandeau.
  final bool light;

  const ExpensePeriodTabs({
    super.key,
    required this.period,
    required this.range,
    required this.today,
    required this.yearStart,
    required this.overridden,
    required this.onChanged,
    this.light = false,
    this.yearLabel,
    this.yearWindow,
  });

  void _select(ExpenseRegisterScope scope) {
    if (scope != ExpenseRegisterScope.custom) {
      onChanged(ExpenseRegisterPeriod(scope));
      return;
    }
    if (period.scope == scope && !overridden) return;
    // « Période » s'ouvre sur les trente derniers jours, à ajuster.
    final day = ExpenseDay.of(today);
    onChanged(
      ExpenseRegisterPeriod.custom(
        ExpenseDateRange(from: ExpenseDay.addDays(day, -29), to: day),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final custom = period.range;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ExpenseSegments<ExpenseRegisterScope>(
          semanticsLabel: l10n.depRegPeriodA11y,
          dark: !light,
          wraps: yearLabel != null && ExpenseLayout.isPhone(context),
          selected: overridden ? null : period.scope,
          onSelected: _select,
          options: {
            for (final scope in ExpenseRegisterScope.values)
              if (scope != ExpenseRegisterScope.all)
                scope: scope == ExpenseRegisterScope.year && yearLabel != null
                    ? yearLabel!
                    : ExpenseRegisterLabels.scope(l10n, scope),
          },
        ),
        if (custom != null && !overridden)
          DecoratedBox(
            decoration: const BoxDecoration(
              color: AppColors.blancCasse,
              borderRadius: AppRadius.brMd,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: DashboardRangeFields(
                window: DashboardWindow(from: custom.from, to: custom.to),
                yearStart: yearStart,
                onChanged: (w) => onChanged(
                  ExpenseRegisterPeriod.custom(
                    ExpenseDateRange(from: w.from, to: w.to),
                  ),
                ),
              ),
            ),
          ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.calendar_today_outlined,
              size: AppDimensions.depPeriodIcon,
              color: AppColors.orDoux,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                period.scope == ExpenseRegisterScope.year && yearWindow != null
                    ? yearWindow!
                    : ExpenseRegisterLabels.window(context, period, range),
                style: AppTypography.depControl.copyWith(
                  fontWeight: FontWeight.w400,
                  color: light
                      ? AppColors.textSecondary
                      : AppColors.kubaBannerOnMuted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
