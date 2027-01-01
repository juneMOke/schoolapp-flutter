import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_cycle_style.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_split_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les classes d'un cycle déplié, et ses deux liens.
class ClassDashCycleClasses extends StatelessWidget {
  final ClassDashCycle cycle;
  final VoidCallback onChart;
  final VoidCallback onFilter;
  final ValueChanged<ClassDashRow> onClass;

  const ClassDashCycleClasses({
    super.key,
    required this.cycle,
    required this.onChart,
    required this.onFilter,
    required this.onClass,
  });

  static const _gap = AppSpacing.sm;
  static const _maxColumns = 6;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.gridGap,
        0,
        AppSpacing.gridGap,
        AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          LayoutBuilder(builder: (context, box) => _grid(context, box)),
          Wrap(
            spacing: AppSpacing.gridGap,
            children: [
              _link(
                context,
                Icons.grid_view_outlined,
                l10n.clsDashSeeChart,
                onChart,
              ),
              _link(
                context,
                Icons.format_list_bulleted,
                l10n.clsDashFilterTable,
                onFilter,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _grid(BuildContext context, BoxConstraints box) {
    final min = MediaQuery.textScalerOf(
      context,
    ).scale(AppDimensions.clsDashClassCardMin);
    final fit = ((box.maxWidth + _gap) / (min + _gap)).floor();
    final columns = classDashNarrow(context) && fit < 3
        ? 1
        : fit.clamp(1, _maxColumns);
    final width = (box.maxWidth - _gap * (columns - 1)) / columns;
    return Wrap(
      spacing: _gap,
      runSpacing: _gap,
      children: etCascade([
        for (final row in cycle.rows)
          SizedBox(
            width: width.floorToDouble(),
            child: _ClassCard(row: row, onTap: () => onClass(row)),
          ),
      ], step: AppMotion.groupStagger),
    );
  }

  Widget _link(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) => TextButton.icon(
    onPressed: onTap,
    style: TextButton.styleFrom(
      foregroundColor: AppColors.bleuArdoise,
      padding: EdgeInsets.zero,
      minimumSize: Size(0, pointerTarget(context, AppSpacing.xxl)),
      textStyle: AppTypography.labelMedium.copyWith(
        fontWeight: FontWeight.w600,
      ),
    ),
    icon: Icon(icon, size: AppDimensions.clsDashIcon),
    label: Text(label),
  );
}

class _ClassCard extends StatelessWidget {
  final ClassDashRow row;
  final VoidCallback onTap;

  const _ClassCard({required this.row, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final counts = ClassDashTexts.counts(row.load, row.inactive, l10n);
    return EtPressable(
      onTap: onTap,
      borderRadius: AppRadius.brMd,
      semanticLabel:
          '${l10n.clsDashSeeClass(row.classroom.name)}, '
          '${l10n.clsDashStudentCount(row.load.total)}, $counts',
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: AppRadius.brMd,
          border: Border.all(color: AppColors.finCollectSwitch),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.xs,
          children: [
            Row(
              spacing: AppSpacing.xs,
              children: [
                Expanded(
                  child: Text(
                    row.classroom.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.finance.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.financeInk,
                    ),
                  ),
                ),
                Text(
                  formatCount(row.load.total),
                  style: AppTypography.titleMedium.copyWith(
                    color: ClassDashCycleStyle.of(row.family).ink,
                  ),
                ),
              ],
            ),
            ClassDashSplitBar(
              load: row.load,
              height: AppDimensions.clsDashClassBar,
            ),
            Text(
              counts,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textMutedAa,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
