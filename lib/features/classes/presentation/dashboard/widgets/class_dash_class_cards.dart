import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_table.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_cycle_style.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_chip.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_split_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sous 760 : une classe par carte dans un même cadre, puis le total.
class ClassDashClassCards extends StatelessWidget {
  final ClassDashTable table;
  final ValueChanged<ClassDashRow> onClass;

  const ClassDashClassCards({
    super.key,
    required this.table,
    required this.onClass,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final strong = AppTypography.finance.copyWith(
      fontWeight: FontWeight.w700,
      color: AppColors.financeInk,
    );
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: ClipRRect(
        borderRadius: AppRadius.brLg,
        child: Material(
          color: AppColors.surfaceRaised,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final row in table.visible)
                _ClassCard(row: row, onTap: () => onClass(row)),
              Container(
                color: AppColors.clsDashStat,
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Expanded(
                      child: Text(
                        l10n.clsDashTotal(table.rows.length),
                        style: strong,
                      ),
                    ),
                    Text(
                      l10n.clsDashStudentCount(
                        ClassDashFigures.loadOf(table.rows).total,
                      ),
                      style: strong,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  final ClassDashRow row;
  final VoidCallback onTap;

  const _ClassCard({required this.row, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      hint: l10n.clsDashSeeClass(row.classroom.name),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          foregroundDecoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(
                color: ClassDashCycleStyle.of(row.family).tone,
                width: AppDimensions.clsDashRowEdge,
              ),
              bottom: const BorderSide(color: AppColors.finCollectSwitch),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.tight,
            children: [
              Row(
                spacing: AppSpacing.sm,
                children: [
                  Expanded(
                    child: Text(
                      row.classroom.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.titleSmall.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.financeInk,
                      ),
                    ),
                  ),
                  Text(
                    formatCount(row.load.total),
                    style: AppTypography.titleMedium.copyWith(
                      color: AppColors.financeInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  ClassDashCycleChip(row: row, short: true),
                  Text(
                    ClassDashTexts.counts(row.load, row.inactive, l10n),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                    ),
                  ),
                ],
              ),
              ClassDashSplitBar(
                load: row.load,
                height: AppDimensions.clsDashRowBar,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
