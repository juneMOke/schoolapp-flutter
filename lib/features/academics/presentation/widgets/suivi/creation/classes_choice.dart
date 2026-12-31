import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_date_input.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/creation_steps.dart';
import 'package:school_app_flutter/features/schedule/presentation/helpers/schedule_weekday_labels.dart';
import 'package:school_app_flutter/features/schedule/presentation/timetable/timetable_dates.dart';
import 'package:school_app_flutter/features/schedule/domain/entities/weekday.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les prochains jours d'un cours.
typedef CourseDays = Future<List<DateTime>> Function(CourseTracking course);

/// Les classes qui passent l'épreuve, et le jour de chacune.
class ClassesChoice extends StatelessWidget {
  final EvaluationPlan plan;
  final CourseDays days;

  /// Montre ce qui manque : l'enseignant a voulu continuer.
  final bool showIssues;

  const ClassesChoice({
    super.key,
    required this.plan,
    required this.days,
    required this.showIssues,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      for (final course in plan.courses)
        _ClassCard(
          key: ValueKey(course.coursId),
          plan: plan,
          course: course,
          days: days,
          showIssues: showIssues,
        ),
    ],
  );
}

/// Une seule classe reçoit l'épreuve, et son jour : la carte choisie s'ouvre.
class ClassPick extends StatelessWidget {
  final List<CourseTracking> courses;
  final CourseTracking selected;
  final EvaluationPlan plan;
  final CourseDays days;
  final bool showIssues;
  final ValueChanged<CourseTracking> onSelected;

  const ClassPick({
    super.key,
    required this.courses,
    required this.selected,
    required this.plan,
    required this.days,
    required this.showIssues,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.md,
    children: [
      for (final course in courses)
        _ClassCard(
          key: ValueKey(course.coursId),
          plan: plan,
          course: course,
          days: days,
          showIssues: showIssues,
          onPick: courses.length == 1 ? null : () => onSelected(course),
          picks: true,
        ),
    ],
  );
}

class _ClassCard extends StatefulWidget {
  final EvaluationPlan plan;
  final CourseTracking course;
  final CourseDays days;
  final bool showIssues;

  /// Le choix d'UNE classe ([picks]) ; [onPick] nul : il n'y en a qu'une.
  final VoidCallback? onPick;
  final bool picks;

  const _ClassCard({
    super.key,
    required this.plan,
    required this.course,
    required this.days,
    required this.showIssues,
    this.onPick,
    this.picks = false,
  });

  @override
  State<_ClassCard> createState() => _ClassCardState();
}

class _ClassCardState extends State<_ClassCard> {
  List<DateTime> _days = const [];

  EvaluationPlan get _plan => widget.plan;
  CourseTracking get _course => widget.course;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final days = await widget.days(_course);
    if (mounted) setState(() => _days = days);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chosen = _plan.isChosen(_course);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: chosen ? AppColors.crsStat : AppColors.surfaceRaised,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _head(l10n, chosen),
          if (chosen)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: _when(context, l10n),
            ),
        ],
      ),
    );
  }

  Widget _head(AppLocalizations l10n, bool chosen) {
    final alone = widget.picks
        ? widget.onPick == null
        : _plan.courses.length == 1;
    final onTap = alone ? null : widget.onPick ?? () => _plan.toggle(_course);
    return MergeSemantics(
      child: Semantics(
        checked: alone ? null : chosen,
        inMutuallyExclusiveGroup: widget.picks && !alone,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.brLg,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              spacing: AppSpacing.md,
              children: [
                if (!alone) _check(chosen),
                CoursClassTile(
                  className: _course.className,
                  toneIndex: _course.toneIndex,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_course.className, style: AppTypography.titleSmall),
                      Text(
                        l10n.crsNwReviewStudents(_course.students),
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _check(bool on) => Container(
    width: AppDimensions.crsCheck,
    height: AppDimensions.crsCheck,
    decoration: BoxDecoration(
      color: on ? AppColors.vertSavane : AppColors.surfaceRaised,
      borderRadius: AppRadius.brSm,
      border: Border.all(
        color: on ? AppColors.vertSavane : AppColors.borderStrong,
      ),
    ),
    child: on
        ? const Icon(
            Icons.check_rounded,
            size: AppDimensions.agendaActionIcon,
            color: AppColors.textOnDark,
          )
        : null,
  );

  Widget _when(BuildContext context, AppLocalizations l10n) {
    final date = _plan.dateOf(_course);
    final issue = _plan.issueOf(_course);
    final proposed = _days.contains(date);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.sm,
      children: [
        if (_days.isNotEmpty) ...[
          Text(
            l10n.crsNwNextDays(
              ClassroomIdentity.fromName(_course.className).tag,
            ),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final day in _days)
                EteeloFilterChip(
                  label: _short(context, l10n, day),
                  selected: day == date,
                  color: AppColors.bleuArdoise,
                  soft: AppColors.bleuArdoiseSoft,
                  ink: AppColors.bleuArdoise,
                  onTap: () => _plan.setDate(_course, day),
                ),
            ],
          ),
        ],
        ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppDimensions.crsDateField,
          ),
          child: EteeloDateInput(
            label: _days.isEmpty ? l10n.crsNwPickDate : l10n.crsNwOtherDate,
            placeholder: l10n.evalCreateFieldDateHint,
            value: proposed ? null : date,
            firstDate: DateTime(_plan.today.year - 1),
            lastDate: DateTime(_plan.today.year + 1, 12, 31),
            initialPickerDate: _plan.today,
            onChanged: (day) => _plan.setDate(_course, day),
          ),
        ),
        // Une date choisie qui ne va pas se dit tout de suite.
        if (issue != null && (widget.showIssues || date != null))
          CreationIssue(switch (issue) {
            ClassIssue.dateMissing => l10n.crsNwDateMissing,
            ClassIssue.dayFull => l10n.crsNwDayFull,
            ClassIssue.examTaken => l10n.crsNwExamTaken,
            ClassIssue.examNone => l10n.crsNwExamNone,
          }),
      ],
    );
  }

  /// « jeu. 11 juin ».
  static String _short(
    BuildContext context,
    AppLocalizations l10n,
    DateTime day,
  ) {
    final name = ScheduleWeekdayLabels.short(
      l10n,
      Weekday.values[day.weekday - DateTime.monday],
    ).toLowerCase();
    return '$name${name.endsWith('.') ? '' : '.'} '
        '${TimetableDates.day(context, day)}';
  }
}
