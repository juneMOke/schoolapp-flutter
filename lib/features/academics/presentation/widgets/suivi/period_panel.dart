import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/mark_band.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/evaluations_state.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_notation_visuals.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluation_marks_view.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/evaluations_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une période du cours : sa synthèse, puis ses évaluations.
class PeriodPanel extends StatelessWidget {
  final CourseTracking course;
  final CoursePeriod period;
  final DateTime today;
  final ValueChanged<CourseEvaluation> onOpen;
  final ValueChanged<int> onPreview;
  final VoidCallback onStudentMarks;
  final VoidCallback? onCreate;

  const PeriodPanel({
    super.key,
    required this.course,
    required this.period,
    required this.today,
    required this.onOpen,
    required this.onPreview,
    required this.onStudentMarks,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final semester = course.semesterOf(period.id, exam: period.isExam);
    final empty = period.evaluations.isEmpty;
    return ResultsPanel(
      icon: period.isExam ? Icons.school_outlined : Icons.assignment_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: period.isExam && semester != null
          ? l10n.crsEvExamOf(SuiviLabels.semester(l10n, course, semester.ordre))
          : SuiviLabels.period(l10n, period),
      subtitle: period.isExam
          ? l10n.crsEvExamHint
          : SuiviLabels.months(context, period) ??
                (empty ? l10n.crsEvToPlan : null),
      action: empty || period.isExam || period.students.isEmpty
          ? null
          : KubaButton(
              label: l10n.crsEvStudentMarks,
              icon: Icons.people_outline_rounded,
              tone: KubaButtonTone.outline,
              squared: true,
              dense: true,
              onPressed: onStudentMarks,
            ),
      child: empty
          ? _Empty(
              text: period.isExam ? l10n.crsEvExamEmpty : l10n.crsEvPeriodEmpty,
              onCreate: period.closed ? null : onCreate,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                if (!period.isExam) _Summary(period: period, today: today),
                EvaluationsTable(
                  items: [
                    for (final e in period.evaluations)
                      (course: course, eval: e),
                  ],
                  today: today,
                  withCourse: false,
                  onOpen: onOpen,
                  onPreview: onPreview,
                ),
              ],
            ),
    );
  }
}

/// Moyenne de classe, élèves au-dessus de 50 %, saisie de la période.
class _Summary extends StatelessWidget {
  final CoursePeriod period;
  final DateTime today;

  const _Summary({required this.period, required this.today});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final average = period.average;
    final figure = AppTypography.titleLarge.copyWith(
      fontWeight: FontWeight.w700,
    );
    final caption = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    final stats = [
      _Stat(
        label: l10n.crsEvClassAverage,
        children: [
          Text(
            average == null ? '—' : formatPercent(average),
            style: figure.copyWith(
              color: average == null
                  ? AppColors.textMutedAa
                  : SuiviLabels.band(MarkBand.of(average)).ink,
            ),
          ),
          Text(
            average == null
                ? l10n.crsEvNotYet
                : period.isFinalOn(today)
                ? l10n.crsEvFinal
                : l10n.crsEvProvisional,
            style: caption,
          ),
        ],
      ),
      _Stat(
        label: l10n.crsEvAboveHalf,
        children: [
          Text(
            l10n.crsEvAboveHalfValue(period.above50, period.gradedStudents),
            style: figure,
          ),
          Text(l10n.crsEvGradedStudents, style: caption),
        ],
      ),
      _Stat(
        label: l10n.crsEvPeriodEntry,
        children: [
          MarksGauge(
            entered: period.enteredOn(today),
            expected: period.expectedOn(today),
          ),
        ],
      ),
    ];
    Widget row(List<Widget> items) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [for (final s in items) Expanded(child: s)],
      ),
    );
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= AppBreakpoints.dialogCompactMax
          ? row(stats)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [row(stats.sublist(0, 2)), stats.last],
            ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final List<Widget> children;

  const _Stat({required this.label, required this.children});

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.crsStat,
        borderRadius: AppRadius.brLg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          ...children,
        ],
      ),
    ),
  );
}

class _Empty extends StatelessWidget {
  final String text;
  final VoidCallback? onCreate;

  const _Empty({required this.text, required this.onCreate});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
    child: Column(
      spacing: AppSpacing.lg,
      children: [
        Text(
          text,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (onCreate != null)
          KubaButton(
            label: AppLocalizations.of(context)!.crsEvCreate,
            icon: Icons.add_rounded,
            tone: KubaButtonTone.outline,
            onPressed: onCreate,
          ),
      ],
    ),
  );
}
