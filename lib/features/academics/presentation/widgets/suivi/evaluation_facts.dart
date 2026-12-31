import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/type_evaluation.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_marks.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/mark_band.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_state.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Moyenne, étendue et répartition des élèves en trois couleurs.
class EvaluationResults extends StatelessWidget {
  final EvaluationMarks marks;
  final double maxPoints;

  const EvaluationResults({
    super.key,
    required this.marks,
    required this.maxPoints,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final average = marks.average;
    if (average == null) return const SizedBox.shrink();
    final small = AppTypography.bodyMedium.copyWith(
      color: AppColors.textSecondary,
    );
    final names = {
      MarkBand.low: l10n.crsEvBandLow,
      MarkBand.middle: l10n.crsEvBandMiddle,
      MarkBand.high: l10n.crsEvBandHigh,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Wrap(
          spacing: AppSpacing.xl,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '${SuiviLabels.points(context, average)} ',
                    style: AppTypography.headlineMedium.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextSpan(
                    text: l10n.crsEvAverageOutOf(
                      SuiviLabels.points(context, maxPoints),
                    ),
                  ),
                ],
              ),
              style: small,
            ),
            Text(
              l10n.crsEvRange(
                SuiviLabels.points(context, marks.lowest!),
                SuiviLabels.points(context, marks.highest!),
              ),
              style: small,
            ),
            if (!marks.isComplete)
              EteeloTonePill(
                icon: Icons.schedule_rounded,
                label: l10n.crsEvProvisional,
                ink: AppColors.warningInk,
                soft: AppColors.crsTodoSoft,
              ),
          ],
        ),
        ExcludeSemantics(
          child: ClipRRect(
            borderRadius: AppRadius.brPill,
            child: Row(
              spacing: AppSpacing.xs / 2,
              children: [
                for (final band in MarkBand.values)
                  if ((marks.bands[band] ?? 0) > 0)
                    Expanded(
                      flex: marks.bands[band]!,
                      child: ColoredBox(
                        color: SuiviLabels.band(band).bar,
                        child: const SizedBox(height: AppDimensions.crsBandBar),
                      ),
                    ),
              ],
            ),
          ),
        ),
        Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.xs,
          children: [
            for (final band in MarkBand.values)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: AppSpacing.tight,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: SuiviLabels.band(band).bar,
                      borderRadius: AppRadius.brSm,
                    ),
                    child: const SizedBox.square(
                      dimension: AppDimensions.crsBandBar - AppSpacing.xs / 2,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      l10n.crsEvBandCount(names[band]!, marks.bands[band] ?? 0),
                      style: AppTypography.bodySmall,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

/// « Épreuve » : barème, poids, période et chapitres au programme.
class EvaluationFacts extends StatelessWidget {
  final CourseEvaluation item;

  const EvaluationFacts({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (:course, :eval) = item;
    final period = course.periods
        .where((p) => p.evaluations.any((e) => e.id == eval.id))
        .firstOrNull;
    final semester = period == null
        ? null
        : course.semesterOf(period.id, exam: period.isExam);
    final chapters = [
      for (final c in course.detail.chapitresDisponibles)
        if (eval.chapitreIds.contains(c.id)) c.titre,
    ];
    final facts = [
      (
        l10n.crsEvFactScale,
        l10n.crsEvOutOf(SuiviLabels.points(context, eval.maxPoints)),
      ),
      (l10n.crsEvFactWeight, '${eval.poids}'),
      (
        l10n.crsEvFactPeriod,
        eval.type == TypeEvaluation.examen && semester != null
            ? SuiviLabels.semester(l10n, course, semester.ordre)
            : period == null
            ? '—'
            : SuiviLabels.period(l10n, period),
      ),
      (
        l10n.crsEvFactProgramme,
        chapters.isEmpty ? l10n.crsEvNoProgramme : chapters.join(', '),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        PopinCardTitle(icon: Icons.assignment_outlined, title: l10n.crsEvTest),
        FactGrid(facts: facts),
      ],
    );
  }
}

/// Libellés et valeurs : quatre par rangée, deux au téléphone.
class FactGrid extends StatelessWidget {
  final List<(String, String)> facts;

  const FactGrid({super.key, required this.facts});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final perRow = box.maxWidth >= AppBreakpoints.classCourseRowMin
          ? facts.length
          : 2;
      return Column(
        spacing: AppSpacing.md,
        children: [
          for (var i = 0; i < facts.length; i += perRow)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.md,
              children: [
                for (final (label, value) in facts.skip(i).take(perRow))
                  Expanded(
                    child: _Fact(label: label, value: value),
                  ),
              ],
            ),
        ],
      );
    },
  );
}

class _Fact extends StatelessWidget {
  final String label;
  final String value;

  const _Fact({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.bodySmall.copyWith(color: AppColors.textMutedAa),
        ),
        Text(value, style: AppTypography.titleSmall),
      ],
    ),
  );
}

/// Ce que les parents voient de cette évaluation, ligne par ligne.
class EvaluationVisibility extends StatelessWidget {
  final TrackedEvaluation eval;

  const EvaluationVisibility({super.key, required this.eval});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final seen = [
      if (!eval.isDraft) l10n.crsEvParentsAnnounced,
      if (eval.publications.sujet != null) l10n.crsEvParentsSubject,
      if (eval.publications.notes != null) l10n.crsEvParentsNotes,
      if (eval.publications.corrige != null) l10n.crsEvParentsAnswers,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        PopinCardTitle(icon: Icons.send_outlined, title: l10n.crsEvParentsSee),
        for (final (text, visible) in [
          if (seen.isEmpty) (l10n.crsEvParentsDraft, false),
          for (final line in seen) (line, true),
        ])
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              Icon(
                visible ? Icons.check_rounded : Icons.visibility_off_outlined,
                size: AppDimensions.agendaActionIcon,
                color: visible ? AppColors.vertSavane : AppColors.textMutedAa,
              ),
              Expanded(child: Text(text, style: AppTypography.bodyMedium)),
            ],
          ),
      ],
    );
  }
}
