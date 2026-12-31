import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/evaluation_step.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/tracked_evaluation.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/copie/copie_state.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_state.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/cours_notation_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_choice.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'une évaluation ouverte : ce qu'elle est, son état, et ses
/// quatre étapes en onglets.
class EvaluationHero extends StatelessWidget {
  final CourseEvaluation item;
  final DateTime today;
  final EvaluationStep step;
  final int questions;
  final CopieState copie;

  /// La classe d'où vient le sujet ; nulle : il est né ici.
  final String? sourceClass;
  final VoidCallback onBack;
  final ValueChanged<EvaluationStep> onStep;
  final Widget? action;

  const EvaluationHero({
    super.key,
    required this.item,
    required this.today,
    required this.step,
    required this.questions,
    required this.copie,
    required this.onBack,
    required this.onStep,
    this.sourceClass,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (:course, :eval) = item;
    final days = eval.daysFrom(today);
    final date = SuiviLabels.date(context, eval.date);
    final duree = eval.dureeMinutes;
    final period = course.periods
        .where((p) => p.evaluations.any((e) => e.id == eval.id))
        .firstOrNull;
    return CoursHero(
      back: (
        l10n.crsEdBack(
          SuiviLabels.elides(course.branche),
          course.branche,
          ClassroomIdentity.inText(course.className),
        ),
        onBack,
      ),
      leading: EvaluationTypeTile(
        type: eval.type,
        size: AppDimensions.crsTileHero,
      ),
      eyebrow: l10n.crsEdEyebrow(
        typeEvaluationLabel(l10n, eval.type),
        course.branche,
        course.className,
      ),
      title: SuiviLabels.title(context, eval),
      meta: [
        EvaluationStagePills(eval: eval, today: today, timed: false),
        CoursHeroMeta(
          Icons.calendar_today_outlined,
          days > 0 ? l10n.crsEdDateSoon(date, l10n.crsEdInDays(days)) : date,
        ),
        if (duree != null)
          CoursHeroMeta(
            Icons.schedule_rounded,
            SuiviLabels.duration(l10n, duree),
          ),
        CoursHeroMeta(
          Icons.grid_view_rounded,
          l10n.crsEdScaleWeight(
            SuiviLabels.points(context, eval.maxPoints),
            eval.poids,
          ),
        ),
        if (period != null)
          CoursHeroMeta(
            Icons.layers_outlined,
            SuiviLabels.period(l10n, period),
          ),
        if (sourceClass case final classe?)
          CoursHeroMeta(
            Icons.copy_rounded,
            eval.variante
                ? l10n.crsEdVariant(classe)
                : l10n.crsEdSameSubject(classe),
          ),
      ],
      action: action,
      blocks: [_steps(context, l10n)],
    );
  }

  Widget _steps(BuildContext context, AppLocalizations l10n) {
    final wide =
        MediaQuery.sizeOf(context).width >=
        AppBreakpoints.agendaHeroActionRowMin;
    final tiles = [
      for (final s in EvaluationStep.values) Expanded(child: _tile(l10n, s)),
    ];
    Widget row(List<Widget> children) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: children,
      ),
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: l10n.crsEdSteps,
      child: wide
          ? row(tiles)
          : Column(
              spacing: AppSpacing.sm,
              children: [row(tiles.sublist(0, 2)), row(tiles.sublist(2))],
            ),
    );
  }

  Widget _tile(AppLocalizations l10n, EvaluationStep s) {
    final (:icon, :label, :detail, :done) = _facts(l10n, s);
    return CoursHeroChoice(
      selected: s == step,
      dashed: !done,
      onTap: () => onStep(s),
      semantics: [label, detail, if (done) l10n.crsEdStepDone].join('. '),
      builder: (context, ink, muted) => Row(
        spacing: AppSpacing.md,
        children: [
          Container(
            width: AppDimensions.crsStepDot,
            height: AppDimensions.crsStepDot,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ink.withValues(alpha: 0.12),
              borderRadius: AppRadius.brMd,
            ),
            child: Icon(
              done ? Icons.check_rounded : icon,
              size: AppDimensions.agendaActionIcon,
              color: ink,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: AppTypography.resultsBannerControl.copyWith(
                      color: ink,
                    ),
                  ),
                ),
                Text(
                  detail,
                  style: AppTypography.bodySmall.copyWith(color: muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ({IconData icon, String label, String detail, bool done}) _facts(
    AppLocalizations l10n,
    EvaluationStep s,
  ) {
    final eval = item.eval;
    final marks = eval.marks;
    final stage = eval.stageOn(today);
    final printed = copie.printCount;
    return switch (s) {
      EvaluationStep.sujet => (
        icon: Icons.edit_note_rounded,
        label: l10n.crsEvSubject,
        detail: questions == 0
            ? l10n.crsEdToWrite
            : l10n.crsEvQuestions(questions),
        done: questions > 0,
      ),
      EvaluationStep.copie => (
        icon: Icons.print_outlined,
        label: l10n.crsEdStepCopy,
        detail: printed > 0
            ? l10n.crsEdPrinted(printed)
            : copie.shareCount > 0
            ? l10n.crsEdShared
            : l10n.crsEdNotPrinted,
        done: copie.log.isNotEmpty,
      ),
      EvaluationStep.notes => (
        icon: Icons.edit_outlined,
        label: l10n.crsEdStepMarks,
        detail: marks.entered == 0 && eval.daysFrom(today) > 0
            ? l10n.crsEdAfterTest
            : l10n.crsEdCount(marks.entered, marks.expected),
        done: marks.isComplete,
      ),
      EvaluationStep.publication => (
        icon: Icons.send_outlined,
        label: l10n.crsEdStepPublish,
        detail: switch (stage) {
          EvaluationStage.published => l10n.crsEvStagePublished,
          EvaluationStage.toPublish => l10n.crsEdToPublish,
          EvaluationStage.draft => l10n.crsEdToAnnounce,
          _ => l10n.crsEvNotYet,
        },
        done: stage == EvaluationStage.published,
      ),
    };
  }
}
