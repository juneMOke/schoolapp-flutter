import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/features/my_schools/presentation/helpers/compare_columns.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La période des encaissements — eux seuls la suivent — et la règle des deux
/// monnaies, dite une fois pour tout l'écran.
class PeriodBar extends StatelessWidget {
  final CollectionPeriod period;
  final DateTime asOf;
  final ValueChanged<CollectionPeriod> onChanged;

  /// Le choix de province, pour l'équipe ETEELO.
  final Widget? province;

  const PeriodBar({
    super.key,
    required this.period,
    required this.asOf,
    required this.onChanged,
    this.province,
  });

  /// Province, périodes et note tiennent sur une ligne.
  static const double _oneLine = 1000;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    String month(int back) {
      final name = CompareGrid.month(asOf, l10n, back: back);
      return name[0].toUpperCase() + name.substring(1);
    }

    final periods = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.msPeriodLabel,
          style: AppTextStyles.body.copyWith(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        ResultsSegmented<CollectionPeriod>(
          value: period,
          proportional: true,
          options: [
            (CollectionPeriod.currentMonth, month(0)),
            (CollectionPeriod.previousMonth, month(1)),
            (CollectionPeriod.sinceStart, l10n.msPeriodSinceStart),
          ],
          onChanged: onChanged,
        ),
      ],
    );
    final note = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.info_outline_rounded,
          size: 15,
          color: AppColors.textMutedAa,
        ),
        const SizedBox(width: AppSpacing.tight),
        Flexible(
          child: Text(
            l10n.msNoConversion,
            style: AppTextStyles.body.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: AppColors.textMutedAa,
            ),
          ),
        ),
      ],
    );
    final province = this.province;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (province != null && constraints.maxWidth >= _oneLine * scale) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: AppSpacing.md,
            children: [
              Expanded(child: province),
              periods,
              note,
            ],
          );
        }
        final bar = Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.sm,
          children: [periods, note],
        );
        if (province == null) return bar;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [province, bar],
        );
      },
    );
  }
}
