import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_results_places.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_results_rank_badge.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_results_student_name.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un élève en carte, au téléphone (spec §4.7) : rang, nom, mention,
/// moyenne, puis les colonnes en pastilles. Rien ne déborde.
class ClassResultsCard extends StatelessWidget {
  final ClassResultsStudent student;
  final List<ClassResultsColumn> columns;
  final int seuil;
  final VoidCallback onTap;

  const ClassResultsCard({
    super.key,
    required this.student,
    required this.columns,
    required this.seuil,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mention = student.mention;
    final pct = student.pourcentage;
    final ranked = !student.nonClasse && pct != null;
    return ResultsHover(
      builder: (context, hovered) => Material(
        color: hovered ? AppColors.rtbHoverWash : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
          side: const BorderSide(color: AppColors.rtbCellBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.spacingM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    ClassResultsRankBadge(place: student.place),
                    const SizedBox(width: AppDimensions.spacingS),
                    Expanded(
                      child: ClassResultsStudentName(
                        identity: student.identite,
                        second: ranked
                            ? (mention != null
                                  ? ClassResultsFormat.mention(l10n, mention)
                                  : pct < seuil
                                  ? l10n.rclBelowThreshold
                                  : '')
                            : l10n.rclUnranked,
                        secondColor: mention == null
                            ? AppColors.textMuted
                            : ClassResultsFormat.mentionInk(mention),
                      ),
                    ),
                    const SizedBox(width: AppDimensions.spacingS),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          ranked ? ClassResultsFormat.percent(l10n, pct) : '—',
                          style: AppTextStyles.sectionTitle.copyWith(
                            fontWeight: FontWeight.w700,
                            color: ranked && pct < seuil
                                ? AppColors.error
                                : AppColors.bleuProfond,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        // « ^ 1 place » sous la moyenne, comme au tableau.
                        if (ranked &&
                            (student.evolution?.deltaPlaces ?? 0) != 0)
                          ClassResultsPlaces(evolution: student.evolution),
                      ],
                    ),
                  ],
                ),
                if (columns.isNotEmpty && ranked) ...[
                  const SizedBox(height: AppDimensions.spacingS),
                  Wrap(
                    spacing: AppDimensions.spacingXS,
                    runSpacing: AppDimensions.spacingXS,
                    children: [
                      for (final c in columns)
                        _Chip(
                          text:
                              '${ClassResultsFormat.columnShort(l10n, c)} '
                              '${ClassResultsFormat.percent(l10n, student.colonnes[c.cle])}',
                          below: (student.colonnes[c.cle] ?? 100) < seuil,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String text;
  final bool below;

  const _Chip({required this.text, required this.below});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.spacingS,
      vertical: AppDimensions.spacingXS / 2,
    ),
    decoration: BoxDecoration(
      color: below ? AppColors.rtbDownSoft : AppColors.surfaceAlt,
      borderRadius: BorderRadius.circular(AppDimensions.rclCardChipRadius),
    ),
    child: Text(
      text,
      style: AppTextStyles.caption.copyWith(
        color: below ? AppColors.rtbDownInk : AppColors.textSecondary,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
}
