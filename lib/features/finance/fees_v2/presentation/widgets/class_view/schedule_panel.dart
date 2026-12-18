import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/schedule_month_block.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Échéancier de l'année » (R8) : les échéances de la classe par mois,
/// avec le cumul par devise ; filtre Toutes / Échues / À venir. Toucher une
/// échéance retrouve son frais (M3) ; survoler un frais pâlit les autres (M2).
class SchedulePanel extends StatelessWidget {
  final FeeScheduleData data;
  final List<ClassFee> fees;
  final ScheduleFilter filter;
  final DateTime today;
  final String? hoveredFee;
  final ValueChanged<ScheduleFilter> onFilter;
  final void Function(String feeItemId, int rank) onFind;

  const SchedulePanel({
    super.key,
    required this.data,
    required this.fees,
    required this.filter,
    required this.today,
    required this.hoveredFee,
    required this.onFilter,
    required this.onFind,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final next = FeeScheduleRules.next(fees, today);
    bool keep(ScheduleEntry e) => switch (filter) {
      ScheduleFilter.all => true,
      ScheduleFilter.due => FeeScheduleRules.isDue(e.installment, today),
      ScheduleFilter.upcoming => !FeeScheduleRules.isDue(e.installment, today),
    };
    final months = [
      for (final m in FeeScheduleRules.months(fees))
        if (m.entries.any(keep)) m,
    ];
    return ResultsPanel(
      icon: Icons.calendar_month_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: l10n.finFeesScheduleTitle,
      subtitle: l10n.finFeesScheduleSubtitle,
      action: ResultsSegmented<ScheduleFilter>(
        value: filter,
        onChanged: onFilter,
        options: [
          (ScheduleFilter.all, l10n.finFeesFilterAll),
          (ScheduleFilter.due, l10n.finFeesFilterDue),
          (ScheduleFilter.upcoming, l10n.finFeesFilterUpcoming),
        ],
      ),
      child: months.isEmpty
          ? Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                l10n.finFeesScheduleEmpty,
                textAlign: TextAlign.center,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          : LayoutBuilder(
              // La largeur d'une carte : le panneau moins la frise.
              builder: (context, c) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (i, m) in months.indexed)
                    ScheduleMonthBlock(
                      stacked:
                          c.maxWidth -
                              AppDimensions.finFeesRailWidth -
                              AppSpacing.sm <
                          AppDimensions.finFeesInstallmentStackMax,
                      key: ValueKey(m.month),
                      data: data,
                      month: m,
                      entries: [...m.entries.where(keep)],
                      last: i == months.length - 1,
                      today: today,
                      next: next,
                      hoveredFee: hoveredFee,
                      onFind: onFind,
                    ),
                ],
              ),
            ),
    );
  }
}
