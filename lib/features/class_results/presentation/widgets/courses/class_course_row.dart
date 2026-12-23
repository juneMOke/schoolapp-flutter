import 'package:school_app_flutter/features/class_results/presentation/widgets/courses/class_course_students.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_cells.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_disclosure.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_threshold_bar.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un cours : l'enseignant, la moyenne de la classe avec le trait du niveau,
/// l'écart, et combien d'élèves sont sous le seuil.
class ClassCourseRow extends StatelessWidget {
  final ClassResultsCourse course;
  final ClassResults results;
  final bool open;
  final VoidCallback onToggle;
  final ValueChanged<String> onStudent;

  const ClassCourseRow({
    super.key,
    required this.course,
    required this.results,
    required this.open,
    required this.onToggle,
    required this.onStudent,
  });

  int get _seuil => results.entete.seuil;

  @override
  Widget build(BuildContext context) {
    final tone = resultsRateTone(course.moyenneClasse, _seuil);
    const radius = AppRadius.brMd;
    return DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: open ? AppColors.rdOpenBorder : AppColors.rdRowLine,
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        // Le filet coloré suit l'arrondi de la carte.
        child: ColoredBox(
          color: tone,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: AppDimensions.rdCourseEdge,
            ),
            child: Material(
              color: open ? AppColors.rdHeadOpen : AppColors.surfaceRaised,
              borderRadius: radius,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    button: true,
                    expanded: open,
                    child: InkWell(onTap: onToggle, child: _line(context)),
                  ),
                  EteeloDisclosure(
                    open: open,
                    child: ClassCourseStudents(
                      course: course,
                      results: results,
                      onStudent: onStudent,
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

  Widget _line(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final l10n = AppLocalizations.of(context)!;
      final scale = MediaQuery.textScalerOf(context).scale(1);
      final wide =
          constraints.maxWidth >= AppBreakpoints.classCourseRowMin * scale;
      final tone = resultsRateTone(course.moyenneClasse, _seuil);
      final muted = AppTypography.rdMicro.copyWith(
        color: AppColors.textMutedAa,
      );
      final name = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            course.libelle,
            maxLines: wide ? 1 : 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.titleSmall.copyWith(
              color: AppColors.bleuProfond,
              fontWeight: FontWeight.w600,
              letterSpacing: 0,
            ),
          ),
          Text(
            course.enseignant ?? l10n.rcvNoTeacher,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: muted,
          ),
        ],
      );
      final average = Text(
        course.moyenneClasse == null
            ? '—'
            : '${ClassRankingCells.whole(course.moyenneClasse, _seuil)}%',
        style: AppTypography.rdFriseValue.copyWith(
          fontSize: AppTypography.titleMedium.fontSize! + 1,
          color: course.moyenneClasse == null ? AppColors.textMutedAa : tone,
        ),
      );
      final gap = _gap(l10n, wide);
      final bar = ClassThresholdBar(
        value: course.moyenneClasse,
        marker: course.moyenneNiveau,
        color: tone,
        bold: true,
        fade: true,
        height: AppDimensions.rcvCourseBar,
      );
      final chevron = AnimatedRotation(
        turns: open ? 0.5 : 0,
        duration: resultsMotion(context)
            ? AppMotion.chevronTurn
            : Duration.zero,
        child: const Icon(
          Icons.expand_more_rounded,
          size: AppDimensions.rdMedallionIcon,
          color: AppColors.textMutedAa,
        ),
      );
      if (!wide) {
        return Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppDimensions.rdFriseGap,
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: name),
                  const SizedBox(width: AppSpacing.sm),
                  average,
                  const SizedBox(width: AppSpacing.xs),
                  chevron,
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(child: bar),
                  if (gap != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    gap,
                  ],
                ],
              ),
            ],
          ),
        );
      }
      final share = Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            l10n.rcvUnderHalf(course.sousLaMoitie, _seuil),
            maxLines: 1,
            style: AppTypography.labelMedium.copyWith(
              letterSpacing: 0,
              color: course.sousLaMoitie > 0
                  ? AppColors.rdLateInk
                  : AppColors.textMutedAa,
            ),
          ),
          if (course.tauxReussite != null)
            Text(
              l10n.rcvPassRate(ResultsFormat.whole(course.tauxReussite)),
              maxLines: 1,
              style: muted,
            ),
        ],
      );
      final compact =
          constraints.maxWidth < AppBreakpoints.classRankingFullMin * scale;
      return ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppDimensions.rcvCourseRow,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: AppSpacing.lg,
            end: AppSpacing.lg,
            top: AppSpacing.tight,
            bottom: AppSpacing.tight,
          ),
          child: Row(
            children: [
              SizedBox(
                width: compact
                    ? AppDimensions.rcvCourseName * 0.8 * scale
                    : AppDimensions.rcvCourseName * scale,
                child: name,
              ),
              Expanded(child: bar),
              SizedBox(
                width: AppDimensions.rcvCourseScore * scale,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [average, ?gap],
                ),
              ),
              SizedBox(
                width: AppDimensions.rcvCourseShare * scale,
                child: share,
              ),
              const SizedBox(width: AppSpacing.lg),
              chevron,
            ],
          ),
        ),
      );
    },
  );

  Widget? _gap(AppLocalizations l10n, bool wide) {
    final delta = course.ecartNiveau;
    if (delta == null) return null;
    final points = ResultsFormat.deltaPoints(delta);
    final text = points >= 0 ? '+$points' : '$points';
    return Text(
      wide ? l10n.rcvVsLevel(text) : l10n.rcvVsLevelShort(text),
      maxLines: 1,
      style: AppTypography.rdMicro.copyWith(
        fontWeight: FontWeight.w600,
        color: points < 0 ? AppColors.rdLateInk : AppColors.rdReadyInk,
      ),
    );
  }
}
