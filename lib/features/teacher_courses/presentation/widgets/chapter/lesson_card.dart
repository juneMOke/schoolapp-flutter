import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/helpers/teacher_course_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une leçon : ce qu'elle vise, où en est chaque classe, et ses gestes.
class LessonCard extends StatelessWidget {
  final OpenChapter open;
  final ProgrammeLesson lesson;

  /// Nul : le compte n'a pas le journal.
  final VoidCallback? onJournal;

  /// Nuls : le compte ne change rien.
  final VoidCallback? onSkip;
  final ValueChanged<List<ProgrammeClass>>? onPutBack;

  const LessonCard({
    super.key,
    required this.open,
    required this.lesson,
    required this.onJournal,
    required this.onSkip,
    required this.onPutBack,
  });

  List<ProgrammeClass> _where(bool Function(LessonProgress p) test) => [
    for (final c in open.classes)
      if (test(lesson.of(c.id).progress)) c,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rank = open.chapter.lessons.indexOf(lesson) + 1;
    final left = _where(
      (p) => p == LessonProgress.coming || p == LessonProgress.ongoing,
    );
    final aside = _where((p) => p == LessonProgress.untreated);
    final actions = [
      if (onPutBack case final put? when aside.isNotEmpty)
        KubaButton(
          label: l10n.crsChPutBack,
          icon: Icons.undo_rounded,
          tone: KubaButtonTone.outline,
          squared: true,
          onPressed: () => put(aside),
        ),
      if (onSkip != null && left.isNotEmpty)
        KubaButton(
          label: l10n.crsChSkip,
          icon: Icons.block_rounded,
          tone: KubaButtonTone.outline,
          squared: true,
          onPressed: onSkip,
        ),
    ];
    return Container(
      decoration: ResultsPanel.decoration(),
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: LayoutBuilder(
        builder: (context, box) {
          final inline =
              box.maxWidth >=
              AppBreakpoints.dialogCompactMax *
                  MediaQuery.textScalerOf(context).scale(1);
          final row = Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: actions,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.md,
                children: [
                  Expanded(child: _head(l10n, rank)),
                  if (inline && actions.isNotEmpty) row,
                ],
              ),
              for (final r in open.sheet.redo)
                if (r.lessonId == lesson.id) _redo(l10n, r),
              _classes(context, box.maxWidth),
              if (!inline && actions.isNotEmpty) row,
              if (onJournal != null && left.isNotEmpty)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: onJournal,
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: AppDimensions.agendaActionIcon,
                    ),
                    label: Text(l10n.crsChJournal),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.bleuArdoise,
                      textStyle: AppTypography.labelLarge,
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.sm,
                      ),
                      minimumSize: const Size(0, AppDimensions.minTouchTarget),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _head(AppLocalizations l10n, int rank) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpacing.xs,
    children: [
      Text(switch (lesson.code) {
        final code? => l10n.crsChLessonOfficial(rank, code),
        null => l10n.opgLessonNumber(rank),
      }, style: AppTypography.labelLarge.copyWith(color: AppColors.terreCuite)),
      Semantics(
        header: true,
        child: Text(
          lesson.title,
          style: AppTypography.rdHeroTitleCompact.copyWith(
            color: AppColors.bleuProfond,
          ),
        ),
      ),
      if (lesson.goal case final goal?)
        Text(
          goal,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
    ],
  );

  Widget _redo(AppLocalizations l10n, RedoRequest request) {
    final room = open.classes
        .where((c) => c.id == request.classroomId)
        .firstOrNull;
    if (room == null) return const SizedBox.shrink();
    final name = ProgrammeLabels.classes(l10n, [room]);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.xs,
      children: [
        EteeloNotice.warning(switch (request.message) {
          final m? when m.trim().isNotEmpty => l10n.crsChRedoMessage(name, m),
          _ => l10n.crsChRedo(name),
        }),
        if (onPutBack case final put?)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => put([room]),
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.crsChRedoOk),
            ),
          ),
      ],
    );
  }

  Widget _classes(BuildContext context, double width) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final classes = open.classes;
    final fit = width ~/ (AppDimensions.crsChClassCardMin * scale);
    final columns = fit.clamp(1, classes.length.clamp(1, 3));
    final each = (width - (columns - 1) * AppSpacing.sm) / columns;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final c in classes)
          SizedBox(width: each.floorToDouble(), child: _state(context, c)),
      ],
    );
  }

  Widget _state(BuildContext context, ProgrammeClass c) {
    final l10n = AppLocalizations.of(context)!;
    final state = lesson.of(c.id);
    final done = state.progress == LessonProgress.done;
    final amber =
        state.progress == LessonProgress.ongoing ||
        state.progress == LessonProgress.untreated;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: amber ? AppColors.crsNoticeTo : AppColors.crsStat,
        borderRadius: AppRadius.brLg,
      ),
      child: Row(
        spacing: AppSpacing.md,
        children: [
          CoursClassTile(className: c.name, toneIndex: open.course.toneOf(c)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TeacherCourseLabels.lesson(context, state),
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
                if (state.reason case final reason?
                    when state.progress == LessonProgress.untreated)
                  Text(
                    l10n.opgReason(reason),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.warningInk,
                    ),
                  ),
              ],
            ),
          ),
          if (done)
            const Icon(
              Icons.check_rounded,
              size: AppDimensions.agendaActionIcon,
              color: AppColors.vertSavane,
            ),
        ],
      ),
    );
  }
}
