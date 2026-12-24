import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_unit_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_text.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_filling.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_class_filling_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_courses.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_fill_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_missing_head.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_missing_tabs.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/filling/results_remind_view.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_button.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Ce qui manque » (R9) : une fenêtre au centre, une feuille du bas au
/// téléphone. La relance (R10) prend la place du contenu, dans la même
/// fenêtre.
class ResultsMissingDialog extends StatefulWidget {
  final String classroomId;
  final String? cibleKey;

  /// Ce que la ligne savait déjà : l'en-tête s'affiche sans attendre.
  final ResultsClassFill classe;
  final String level;
  final ResultsFillStage stage;
  final VoidCallback? onEnter;
  final bool canRemind;

  /// Ouvre directement sur la relance (bouton « Relancer » d'une classe).
  final bool reminding;

  const ResultsMissingDialog({
    super.key,
    required this.classroomId,
    required this.cibleKey,
    required this.classe,
    required this.level,
    required this.stage,
    required this.onEnter,
    required this.canRemind,
    this.reminding = false,
  });

  /// Rend la relance envoyée, s'il y en a eu une.
  static Future<ResultsReminder?> show(
    BuildContext context, {
    required ResultsClassFillingCubit Function() cubit,
    required ResultsMissingDialog dialog,
  }) => etShowPopin<ResultsReminder>(
    context,
    (_) => BlocProvider<ResultsClassFillingCubit>(
      create: (_) =>
          cubit()..load(dialog.classroomId, cibleKey: dialog.cibleKey),
      child: ResultsUnitScope.carry(context, ResultsBoardText(child: dialog)),
    ),
    blurred: true,
    overShell: true,
  );

  @override
  State<ResultsMissingDialog> createState() => _ResultsMissingDialogState();
}

class _ResultsMissingDialogState extends State<ResultsMissingDialog> {
  bool _byStudent = false;
  late bool _reminding = widget.reminding;

  Future<void> _onReminder(
    BuildContext context,
    ResultsClassFillingState state,
  ) async {
    // La coche reste le temps d'être lue, puis la fenêtre se ferme (M7).
    await Future<void>.delayed(AppMotion.noticeHold);
    if (!context.mounted) return;
    await Navigator.of(context).maybePop(state.reminder);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final sheet = size.width < AppBreakpoints.detailCompactMax;
    const corner = Radius.circular(AppDimensions.rdDialogRadius);
    return BlocConsumer<ResultsClassFillingCubit, ResultsClassFillingState>(
      listenWhen: (p, c) =>
          p.remind != c.remind && c.remind == ResultsRemindStatus.sent,
      listener: _onReminder,
      builder: (context, state) => SafeArea(
        bottom: false,
        child: Align(
          alignment: sheet ? Alignment.bottomCenter : Alignment.center,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: sheet ? double.infinity : AppDimensions.rdDialogWidth,
              maxHeight: sheet
                  ? size.height - AppDimensions.rdDialogMargin
                  : (size.height - 2 * AppDimensions.rdDialogMargin).clamp(
                      0.0,
                      AppDimensions.rdDialogMaxHeight,
                    ),
            ),
            child: Material(
              color: AppColors.rdSheet,
              clipBehavior: Clip.antiAlias,
              borderRadius: sheet
                  ? const BorderRadius.vertical(top: corner)
                  : const BorderRadius.all(corner),
              child: _body(context, state, sheet),
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    ResultsClassFillingState state,
    bool sheet,
  ) {
    final value = state.value;
    final classe = value?.classe ?? widget.classe;
    final head = ResultsMissingHead(
      classe: classe,
      level: value?.level ?? widget.level,
      stage: value?.stage ?? widget.stage,
      sheet: sheet,
    );
    // Sur un écran très bas, l'en-tête défile avec le reste : sinon il ne
    // resterait rien à lire dessous.
    final low =
        MediaQuery.sizeOf(context).height <
        AppBreakpoints.bannerCompactMaxHeight;
    final inner = Padding(
      padding: EdgeInsets.all(sheet ? AppSpacing.md : AppSpacing.lg),
      child: _content(context, state),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!low) head,
        Flexible(
          child: SingleChildScrollView(
            child: low
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [head, inner],
                  )
                : inner,
          ),
        ),
        _footer(context, state),
      ],
    );
  }

  Widget _content(BuildContext context, ResultsClassFillingState state) {
    final l10n = AppLocalizations.of(context)!;
    if (state.failure case final failure?) {
      return ResultsDashboardErrorState(
        failure: failure,
        onRetry: () => context.read<ResultsClassFillingCubit>().load(
          widget.classroomId,
          cibleKey: widget.cibleKey,
        ),
      );
    }
    final value = state.value;
    if (value == null) return const EteeloBarRowsSkeleton(rows: 5);
    if (_reminding) return ResultsRemindView(state: state);
    final todo = [
      for (final c in value.byCourse)
        if (!c.isComplete) c,
    ];
    if (todo.isEmpty) {
      return ResultsFillNote(
        text: value.byCourse.isEmpty
            ? l10n.rdNothingExpected(ResultsUnitScope.of(context))
            : l10n.rdEveryoneHasMarks,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultsMissingTabs(
          byStudent: _byStudent,
          courses: todo.length,
          students: value.byStudent.length,
          onChanged: (v) => setState(() => _byStudent = v),
        ),
        const SizedBox(height: AppSpacing.md),
        EtStepSwitcher(
          stepKey: _byStudent,
          forward: _byStudent,
          child: _byStudent
              ? ResultsFillStudents(students: value.byStudent)
              : ResultsFillCourses(courses: todo),
        ),
      ],
    );
  }

  Widget _footer(BuildContext context, ResultsClassFillingState state) {
    final l10n = AppLocalizations.of(context)!;
    final value = state.value;
    final teachers = value == null
        ? 0
        : ResultsRemindView.recipients(value).length;
    final canRemind =
        widget.canRemind &&
        value != null &&
        value.byCourse.any((c) => !c.isComplete);
    if (state.remind == ResultsRemindStatus.sent) {
      return const SizedBox.shrink();
    }
    final sending = state.remind == ResultsRemindStatus.sending;
    final children = _reminding
        ? [
            TextButton.icon(
              onPressed: sending
                  ? null
                  : () {
                      context.read<ResultsClassFillingCubit>().clearRemind();
                      setState(() => _reminding = false);
                    },
              icon: const Icon(Icons.arrow_back_rounded, size: AppSpacing.lg),
              label: Text(l10n.rdRemindBack),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.bleuArdoise,
                minimumSize: const Size(0, AppDimensions.minTouchTarget),
              ),
            ),
            const Spacer(),
            if (teachers > 0)
              Flexible(
                flex: 0,
                child: ResultsBoardButton(
                  icon: Icons.send_outlined,
                  primary: true,
                  label: sending
                      ? l10n.rdRemindSending
                      : l10n.rdRemindSend(teachers),
                  onPressed: sending
                      ? null
                      : context.read<ResultsClassFillingCubit>().remind,
                ),
              ),
          ]
        : [
            if (canRemind)
              ResultsBoardButton(
                icon: Icons.notifications_none_rounded,
                label: l10n.rdRemind,
                onPressed: () => setState(() => _reminding = true),
              ),
            if (canRemind) const SizedBox(width: AppSpacing.sm),
            if (widget.onEnter != null)
              ResultsBoardButton(
                icon: Icons.edit_outlined,
                primary: true,
                label: l10n.rdEnterMarks,
                onPressed: () {
                  Navigator.of(context).pop();
                  widget.onEnter!();
                },
              ),
          ];
    if (children.isEmpty) return const SizedBox.shrink();
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surfaceRaised,
        border: Border(top: BorderSide(color: AppColors.rdNeutralCell)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.md + MediaQuery.paddingOf(context).bottom,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width:
                (MediaQuery.sizeOf(context).width <
                        AppBreakpoints.detailCompactMax
                    ? MediaQuery.sizeOf(context).width
                    : AppDimensions.rdDialogWidth) -
                2 * AppSpacing.lg,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: children,
            ),
          ),
        ),
      ),
    );
  }
}
