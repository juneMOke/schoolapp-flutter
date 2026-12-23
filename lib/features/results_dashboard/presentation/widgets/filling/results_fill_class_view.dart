import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_class_filling_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_fill_look.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_bits.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_courses.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une seule classe (R8) : la classe en grand, ses sœurs du niveau, puis ses
/// cours et ses élèves à compléter.
class ResultsFillClassView extends StatelessWidget {
  final ResultsLevelFill level;
  final ResultsClassFill classe;
  final ResultsFillStage stage;
  final VoidCallback onBack;
  final ValueChanged<String> onSibling;

  /// `null` : sans droit de saisir, ou de relancer.
  final VoidCallback? onEnter;
  final VoidCallback? onRemind;
  final VoidCallback onRetry;

  const ResultsFillClassView({
    super.key,
    required this.level,
    required this.classe,
    required this.stage,
    required this.onBack,
    required this.onSibling,
    required this.onRetry,
    this.onEnter,
    this.onRemind,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _hero(context),
      const SizedBox(height: AppDimensions.rdTilePad),
      BlocBuilder<ResultsClassFillingCubit, ResultsClassFillingState>(
        buildWhen: (p, c) => p.value != c.value || p.failure != c.failure,
        builder: (context, state) {
          if (state.failure case final failure?) {
            return ResultsDashboardErrorState(
              failure: failure,
              onRetry: onRetry,
            );
          }
          final value = state.value;
          if (value == null) {
            return const ResultsBoardCard(
              child: EteeloBarRowsSkeleton(rows: 5),
            );
          }
          return _detail(context, value);
        },
      ),
    ],
  );

  Widget _hero(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final look = ResultsFillLook.of(l10n, classe.state);
    final counts = classe.counts;
    final siblings = [...level.lines]..sort((a, b) => a.name.compareTo(b.name));
    return ResultsBoardCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: ResultsBoardCard.innerRadius,
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: look.color,
                width: AppDimensions.rdClassEdge,
              ),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.rdPanelPad,
              AppSpacing.sm,
              AppDimensions.rdPanelPad,
              AppDimensions.rdPanelPad,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide =
                    constraints.maxWidth >= AppBreakpoints.resultsFillRowMin;
                final actions = [
                  if (onRemind != null)
                    ResultsBoardButton(
                      icon: Icons.notifications_none_rounded,
                      label: l10n.rdRemind,
                      onPressed: onRemind,
                    ),
                  if (onEnter != null)
                    ResultsBoardButton(
                      icon: Icons.edit_outlined,
                      label: l10n.rdEnterMarks,
                      primary: true,
                      onPressed: onEnter,
                    ),
                ];
                final identity = Row(
                  children: [
                    ResultsFillRing(
                      percent: counts.percent,
                      color: look.color,
                      size: AppDimensions.rdRingClass,
                      stroke: AppDimensions.rdRingClassStroke,
                      caption: l10n.rdEntered,
                      style: AppTypography.rdRingFigure.copyWith(
                        fontSize: AppTypography.bulletinsBandTitle.fontSize,
                        color: AppColors.bleuProfond,
                      ),
                    ),
                    SizedBox(
                      width: wide ? AppSpacing.sectionGap : AppSpacing.lg,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.rdClassLabel(classe.name),
                            style: AppTypography.rdHeroTitle.copyWith(
                              fontSize: AppTypography.headlineLarge.fontSize,
                              color: AppColors.bleuProfond,
                            ),
                          ),
                          Text(
                            l10n.rdClassLine(
                              level.label,
                              l10n.rdClassSize(classe.students, classe.courses),
                              stage.label ?? stage.code ?? '—',
                            ),
                            style: AppTypography.resultsBannerText.copyWith(
                              color: AppColors.textMutedAa,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          ResultsFillPill(state: classe.state),
                        ],
                      ),
                    ),
                  ],
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextButton.icon(
                      onPressed: onBack,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size(
                          0,
                          pointerTarget(context, AppDimensions.rdFilterHeight),
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        foregroundColor: AppColors.bleuArdoise,
                        textStyle: AppTypography.resultsBannerControl,
                      ),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        size: AppDimensions.rdStateIcon,
                      ),
                      label: Text(l10n.rdBackToLevel(level.label)),
                    ),
                    if (wide)
                      Row(
                        children: [
                          Expanded(child: identity),
                          for (final a in actions) ...[
                            const SizedBox(width: AppSpacing.sm),
                            a,
                          ],
                        ],
                      )
                    else ...[
                      identity,
                      if (actions.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.md),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: actions,
                        ),
                      ],
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    _figures(l10n, counts, wide),
                    const Divider(
                      height: AppDimensions.rdPanelPad + AppSpacing.sm,
                      thickness: 1,
                      color: AppColors.border,
                    ),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          l10n.rdSameLevel,
                          style: AppTypography.resultsBannerText.copyWith(
                            color: AppColors.textMutedAa,
                          ),
                        ),
                        for (final s in siblings)
                          _Sibling(
                            classe: s,
                            selected: s.classroomId == classe.classroomId,
                            onTap: () => onSibling(s.classroomId),
                          ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _figures(AppLocalizations l10n, ResultsFillCounts c, bool wide) {
    final items = [
      ResultsFillFigure(
        value: c.missing,
        label: l10n.rdFigMissing,
        ink: AppColors.rdLateInk,
      ),
      ResultsFillFigure(
        value: c.emptyCourses,
        label: l10n.rdFigEmptyCoursesShort,
        ink: AppColors.rdLateInk,
      ),
      ResultsFillFigure(
        value: c.partialCourses,
        label: l10n.rdFigPartialCourses,
        ink: AppColors.rdAlmostInk,
      ),
      ResultsFillFigure(
        value: c.incompleteStudents,
        label: l10n.rdFigStudents,
        ink: AppColors.rdAlmostInk,
      ),
    ];
    Widget row(int from, int to) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = from; i < to; i++) ...[
            if (i > from) const SizedBox(width: AppDimensions.rdFriseGap),
            Expanded(child: items[i]),
          ],
        ],
      ),
    );
    return wide
        ? row(0, 4)
        : Column(
            children: [
              row(0, 2),
              const SizedBox(height: AppDimensions.rdFriseGap),
              row(2, 4),
            ],
          );
  }

  Widget _detail(BuildContext context, ResultsClassFilling value) {
    final l10n = AppLocalizations.of(context)!;
    final todo = value.byCourse.where((c) => !c.isComplete).length;
    final courses = ResultsBoardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultsBoardHead(
            icon: Icons.menu_book_outlined,
            title: l10n.rdByCourse,
            subtitle: l10n.rdByCourseTodo(todo),
            ink: AppColors.bleuArdoise,
            soft: AppColors.rdNeutralSoft,
            line: AppColors.rdTileAverage,
          ),
          if (value.byCourse.isEmpty)
            ResultsFillNote(text: l10n.rdNothingExpected)
          else
            ResultsFillCourses(
              key: ValueKey(value.classe.classroomId),
              courses: value.byCourse,
              showComplete: true,
            ),
        ],
      ),
    );
    final students = ResultsBoardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ResultsBoardHead(
            icon: Icons.groups_outlined,
            title: l10n.rdByStudent,
            subtitle: l10n.rdByStudentTodo(value.byStudent.length),
            ink: AppColors.terreCuite,
            soft: AppColors.rtbBronzeFrom,
            line: AppColors.rtbBronzeTo,
          ),
          if (value.byStudent.isEmpty)
            ResultsFillNote(
              text: value.byCourse.isEmpty
                  ? l10n.rdNothingExpected
                  : l10n.rdEveryoneHasMarks,
            )
          else
            ResultsFillStudents(students: value.byStudent),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) =>
          constraints.maxWidth >= AppBreakpoints.resultsPanelsSideBySideMin
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 11, child: courses),
                const SizedBox(width: AppSpacing.lg),
                Expanded(flex: 10, child: students),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                courses,
                const SizedBox(height: AppDimensions.rdTilePad),
                students,
              ],
            ),
    );
  }
}

/// Une classe sœur : « ● 5e B 100 % ».
class _Sibling extends StatelessWidget {
  final ResultsClassFill classe;
  final bool selected;
  final VoidCallback onTap;

  const _Sibling({
    required this.classe,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final look = ResultsFillLook.of(
      AppLocalizations.of(context)!,
      classe.state,
    );
    final percent = classe.counts.percent;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.bleuProfond : AppColors.surfaceRaised,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.bleuProfond : AppColors.border,
          ),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: selected ? null : onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: pointerTarget(context, AppSpacing.xxl),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ResultsFillDot(
                    color: look.color,
                    text: classe.name,
                    style: AppTypography.labelMedium.copyWith(
                      color: selected
                          ? AppColors.kubaBannerOn
                          : AppColors.bleuProfond,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.tight),
                  Text(
                    percent == null ? '—' : '$percent %',
                    style: AppTypography.bodySmall.copyWith(
                      color: selected
                          ? AppColors.kubaBannerOnMuted
                          : AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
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
