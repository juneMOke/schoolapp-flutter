import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_format.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_results_places.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_results_rank_badge.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_results_sparkline.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_results_student_name.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne du classement : se surligne au survol, son chevron glisse.
class ClassResultsTableRow extends StatelessWidget {
  final ClassResultsStudent student;
  final List<ClassResultsColumn> columns;
  final int seuil;
  final bool withEvolution;
  final Object? replayKey;
  final VoidCallback onTap;

  const ClassResultsTableRow({
    super.key,
    required this.student,
    required this.columns,
    required this.seuil,
    required this.withEvolution,
    required this.onTap,
    this.replayKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final motion = resultsMotion(context);
    final scoreStyle = AppTextStyles.body.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return ResultsHover(
      builder: (context, hovered) => Material(
        color: hovered ? AppColors.rtbHoverWash : AppColors.surfaceRaised,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.rclRowMinHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingM,
                vertical: AppDimensions.spacingS,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: AppDimensions.rclPlaceColumn,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ClassResultsRankBadge(place: student.place),
                    ),
                  ),
                  Expanded(
                    child: ClassResultsStudentName(identity: student.identite),
                  ),
                  for (final c in columns)
                    SizedBox(
                      width: AppDimensions.rclScoreColumn,
                      child: Text(
                        ClassResultsFormat.percent(
                          l10n,
                          student.colonnes[c.cle],
                        ),
                        textAlign: TextAlign.end,
                        style: scoreStyle.copyWith(
                          color: ClassResultsFormat.scoreInk(
                            student.colonnes[c.cle],
                            seuil,
                          ),
                        ),
                      ),
                    ),
                  SizedBox(
                    width: AppDimensions.rclAverageColumn,
                    child: _Average(student: student, seuil: seuil),
                  ),
                  if (withEvolution)
                    SizedBox(
                      width: AppDimensions.rclEvolutionColumn,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: AppDimensions.spacingM,
                        ),
                        child: Row(
                          children: [
                            ClassResultsSparkline(
                              values: student.parcours,
                              seuil: seuil,
                              replayKey: replayKey,
                            ),
                            const SizedBox(width: AppDimensions.spacingS),
                            Flexible(
                              child: ClassResultsPlaces(
                                evolution: student.evolution,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  AnimatedSlide(
                    duration: motion ? AppMotion.fast : Duration.zero,
                    offset: Offset(hovered ? 0.15 : 0, 0),
                    child: const Icon(
                      Icons.chevron_right,
                      color: AppColors.textMuted,
                      size: AppDimensions.rtbChevronSize,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// La moyenne en gras, sa barre et sa mention ; « Non classé » sinon.
class _Average extends StatelessWidget {
  final ClassResultsStudent student;
  final int seuil;

  const _Average({required this.student, required this.seuil});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (student.nonClasse || student.pourcentage == null) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingS,
            vertical: AppDimensions.spacingXS / 2,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppDimensions.rtbChipRadius),
          ),
          child: Text(
            l10n.rclUnranked,
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
        ),
      );
    }
    final pct = student.pourcentage!;
    final tone = ResultsFormat.tone(pct, seuil);
    final mention = student.mention;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          ClassResultsFormat.percent(l10n, pct),
          style: AppTextStyles.sectionTitle.copyWith(
            fontWeight: FontWeight.w700,
            color: pct < seuil ? AppColors.error : AppColors.bleuProfond,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        SizedBox(
          width: AppDimensions.rclAverageBarWidth,
          child: ResultsGauge(
            percent: pct,
            color: tone,
            height: AppDimensions.rclAverageBar,
          ),
        ),
        if (mention != null)
          Text(
            ClassResultsFormat.mention(l10n, mention),
            style: AppTextStyles.caption.copyWith(
              color: ClassResultsFormat.mentionInk(mention),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
  }
}
