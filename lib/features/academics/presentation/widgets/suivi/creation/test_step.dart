import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/academics/domain/entities/suivi/course_tracking.dart';
import 'package:school_app_flutter/features/academics/presentation/bloc/suivi/creation/evaluation_plan.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/sujet/sujet_duree_picker.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/classes_choice.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/creation_steps.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/creation/type_choice.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Étape 1 : le type, les classes et leur jour, le barème et la période.
class TestStep extends StatelessWidget {
  final EvaluationPlan plan;
  final CourseDays days;
  final bool showIssues;

  const TestStep({
    super.key,
    required this.plan,
    required this.days,
    required this.showIssues,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final several = plan.courses.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        _card(CreationCardTitle(l10n.crsNwTypeAsk), [TypeChoice(plan: plan)]),
        _card(
          CreationCardTitle(
            several ? l10n.crsNwClassesAsk : l10n.crsNwWhenAsk,
            hint: several ? l10n.crsNwClassesHint : null,
          ),
          [ClassesChoice(plan: plan, days: days, showIssues: showIssues)],
        ),
        _card(CreationCardTitle(l10n.crsNwScaleTitle), [
          _numbers(l10n),
          _Field(label: l10n.crsNwPeriod, child: _periods(l10n)),
          if (showIssues && plan.period == null)
            CreationIssue(l10n.crsNwPeriodMissing),
          _Field(
            label: l10n.sujetDureeLabel,
            child: SujetDureePicker(
              value: plan.sujet.dureeMinutes,
              onChanged: plan.sujet.setDuree,
            ),
          ),
        ]),
      ],
    );
  }

  static Widget _card(Widget title, List<Widget> children) => KubaPopinCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [title, ...children],
    ),
  );

  Widget _numbers(AppLocalizations l10n) => Wrap(
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.md,
    children: [
      for (final (label, controller, valid) in [
        (l10n.crsNwOutOf, plan.max, plan.maxPoints > 0),
        (l10n.crsNwWeight, plan.poids, plan.weight > 0),
      ])
        SizedBox(
          width: AppDimensions.crsNumberField,
          child: EteeloTextInput(
            label: label,
            controller: controller,
            keyboardType: EteeloTextInputType.number,
            errorText: valid ? null : l10n.crsNwNumberError,
          ),
        ),
    ],
  );

  Widget _periods(AppLocalizations l10n) {
    final periods = plan.periods;
    final semesters = plan.course.semesters.length;
    return LayoutBuilder(
      builder: (context, box) {
        final perRow = box.maxWidth >= AppBreakpoints.classCourseRowMin
            ? periods.length.clamp(1, 4)
            : 2;
        final width = (box.maxWidth - AppSpacing.sm * (perRow - 1)) / perRow;
        return Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final p in periods)
              SizedBox(
                width: width.floorToDouble(),
                child: _PeriodChoice(
                  label: p.isExam && semesters > 1
                      ? SuiviLabels.semester(l10n, plan.course, p.ordre)
                      : SuiviLabels.period(l10n, p),
                  state: p.closed
                      ? l10n.crsNwClosed
                      : _isCurrent(p)
                      ? l10n.crsNwCurrent
                      : l10n.crsNwUpcoming,
                  selected: p == plan.period,
                  onTap: p.closed ? null : () => plan.setPeriod(p),
                ),
              ),
          ],
        );
      },
    );
  }

  bool _isCurrent(CoursePeriod p) {
    final current = plan.course.currentOn(plan.today);
    if (current == null) return false;
    return p.isExam
        ? plan.course.semesterOf(current.id, exam: current.isExam)?.id == p.id
        : p == current;
  }
}

class _Field extends StatelessWidget {
  final String label;
  final Widget child;

  const _Field({required this.label, required this.child});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpacing.sm,
    children: [
      Text(
        label,
        style: AppTypography.labelLarge.copyWith(fontWeight: FontWeight.w600),
      ),
      child,
    ],
  );
}

class _PeriodChoice extends StatelessWidget {
  final String label;
  final String state;
  final bool selected;
  final VoidCallback? onTap;

  const _PeriodChoice({
    required this.label,
    required this.state,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final closed = onTap == null;
    final ink = selected
        ? AppColors.textOnDark
        : closed
        ? AppColors.textMutedAa
        : AppColors.textPrimary;
    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      selected: selected,
      enabled: !closed,
      label: '$label. $state',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected
            ? AppColors.bleuArdoise
            : closed
            ? AppColors.surfaceAlt
            : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(
            color: selected ? AppColors.bleuArdoise : AppColors.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: AppTypography.labelLarge.copyWith(color: ink),
                  ),
                  Text(
                    state,
                    style: AppTypography.bodySmall.copyWith(color: ink),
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
