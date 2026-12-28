import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/classes/domain/dashboard/class_dash_figures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/helpers/class_dash_texts.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_chip.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_split_bar.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le haut de la fenêtre d'une classe : cycle et titulaire, quatre chiffres,
/// la part des filles et des garçons.
class ClassDashClassSummary extends StatelessWidget {
  final ClassDashRow row;

  const ClassDashClassSummary({super.key, required this.row});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final load = row.load;
    final teacher = ClassDashTexts.teacher(row.classroom.teacher, l10n);
    final share = AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600);
    final boxes = [
      _Box(
        l10n.clsDashActivesShort,
        load.total,
        AppColors.financeInk,
        AppColors.clsDashRail,
      ),
      _Box(
        l10n.clsDashGirls,
        load.girls,
        AppColors.clsDashGirls,
        AppColors.clsDashGirlsSoft,
      ),
      _Box(
        l10n.clsDashBoys,
        load.boys,
        AppColors.clsDashBoys,
        AppColors.clsDashBoysSoft,
      ),
      _Box(
        l10n.clsDashInactives,
        row.inactive,
        AppColors.warningInk,
        AppColors.clsDashHumanitesSoft,
      ),
    ];
    // Quatre de front ; deux par deux quand le texte grossit au téléphone.
    final twoByTwo =
        classDashNarrow(context) &&
        MediaQuery.textScalerOf(context).scale(1) > 1.1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ClassDashCycleChip(row: row),
            Text.rich(
              TextSpan(
                style: AppTypography.finance.copyWith(
                  color: AppColors.financeBodyInk,
                ),
                children: [
                  TextSpan(text: l10n.clsDashTeacherLabel),
                  TextSpan(
                    text: teacher ?? l10n.clsDashNoTeacher,
                    style: teacher == null
                        ? const TextStyle(fontStyle: FontStyle.italic)
                        : const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.financeInk,
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (twoByTwo) ...[
          _rowOf(boxes.sublist(0, 2)),
          _rowOf(boxes.sublist(2)),
        ] else
          _rowOf(boxes),
        if (load.total > 0) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.clsDashOfGirls(
                    ClassDashFigures.percent(load.girls, load.total),
                  ),
                  style: share.copyWith(color: AppColors.clsDashGirls),
                ),
              ),
              Flexible(
                child: Text(
                  l10n.clsDashOfBoys(
                    ClassDashFigures.percent(load.boys, load.total),
                  ),
                  style: share.copyWith(color: AppColors.clsDashBoys),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          ClassDashSplitBar(load: load, height: AppSpacing.md),
        ],
      ],
    );
  }

  Widget _rowOf(List<Widget> boxes) => Row(
    spacing: AppSpacing.tight,
    children: [for (final b in boxes) Expanded(child: b)],
  );
}

class _Box extends StatelessWidget {
  final String label;
  final int value;
  final Color ink;
  final Color fill;

  const _Box(this.label, this.value, this.ink, this.fill);

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.clsDashRowPadV,
        vertical: AppDimensions.clsDashRowPadV,
      ),
      decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brMd),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label.toUpperCase(),
              style: AppTypography.labelCaps.copyWith(
                color: AppColors.textMutedAa,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          EtCountUp(
            value: value,
            format: formatCount,
            style: AppTypography.headlineMedium.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}
