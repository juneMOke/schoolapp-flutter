import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/popins/chapter_lesson_row.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les classes qui suivent [chapter].
List<ProgrammeClass> _classesOf(
  TeacherCourse course,
  ProgrammeChapter chapter,
) => [
  for (final c in course.programme.classes)
    if (chapter.of(c.id) != null) c,
];

/// Où en est chaque classe ; deux par ligne quand la place le permet.
class _ClassStates extends StatelessWidget {
  final TeacherCourse course;
  final List<ProgrammeClass> classes;
  final Widget Function(ProgrammeClass c) state;

  const _ClassStates({
    required this.course,
    required this.classes,
    required this.state,
  });

  @override
  Widget build(BuildContext context) => KubaPopinCard(
    child: LayoutBuilder(
      builder: (context, box) {
        final pair =
            classes.length > 1 &&
            box.maxWidth >=
                MediaQuery.textScalerOf(
                  context,
                ).scale(AppDimensions.mcrPopinPairMin);
        final width = pair
            ? ((box.maxWidth - AppSpacing.md) / 2).floorToDouble()
            : box.maxWidth;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final c in classes)
              SizedBox(
                width: width,
                child: Row(
                  spacing: AppSpacing.md,
                  children: [
                    CoursClassTile(
                      className: c.name,
                      toneIndex: course.toneOf(c),
                      size: AppDimensions.mcrClassTile,
                    ),
                    Expanded(child: state(c)),
                  ],
                ),
              ),
          ],
        );
      },
    ),
  );
}

class ChapterClassesCard extends StatelessWidget {
  final TeacherCourse course;
  final ProgrammeChapter chapter;

  const ChapterClassesCard({
    super.key,
    required this.course,
    required this.chapter,
  });

  @override
  Widget build(BuildContext context) => _ClassStates(
    course: course,
    classes: _classesOf(course, chapter),
    state: (c) => ChapterStateCell(chapter: chapter, classroomId: c.id),
  );
}

/// Les leçons du chapitre : « MM1.1, cours à venir », les classes, et l'œil.
class ChapterLessonsCard extends StatelessWidget {
  final TeacherCourse course;
  final ProgrammeChapter chapter;
  final ValueChanged<int> onLesson;

  const ChapterLessonsCard({
    super.key,
    required this.course,
    required this.chapter,
    required this.onLesson,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return KubaPopinCard(
      child: LayoutBuilder(
        builder: (context, box) {
          final wide =
              box.maxWidth >=
              MediaQuery.textScalerOf(
                context,
              ).scale(AppDimensions.mcrPopinPairMin);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              for (final (i, lesson) in chapter.lessons.indexed)
                _row(l10n, i, lesson, wide),
            ],
          );
        },
      ),
    );
  }

  Widget _row(AppLocalizations l10n, int i, ProgrammeLesson lesson, bool wide) {
    final tags = Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final c in _classesOf(course, chapter))
          LessonClassTag(c, lesson.of(c.id).progress),
      ],
    );
    return Row(
      spacing: AppSpacing.md,
      children: [
        ChapterNumber(i + 1),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(
                lesson.title,
                style: AppTypography.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                [
                  ?lesson.code,
                  course.readyLessons.contains(lesson.id)
                      ? l10n.mcrLessonReady
                      : l10n.mcrLessonComing,
                ].join(', '),
                style: AppTypography.bodySmall.copyWith(
                  color: AppColors.textMutedAa,
                ),
              ),
              if (!wide) tags,
            ],
          ),
        ),
        if (wide) tags,
        EteeloRowEyeButton(
          tooltip: l10n.opgPreview(lesson.title),
          onPressed: () => onLesson(i),
        ),
      ],
    );
  }
}

/// Une leçon : où en est chaque classe, et si son contenu est rédigé.
class ChapterLessonView extends StatelessWidget {
  final TeacherCourse course;
  final ProgrammeChapter chapter;
  final ProgrammeLesson lesson;
  final VoidCallback onBack;

  const ChapterLessonView({
    super.key,
    required this.course,
    required this.chapter,
    required this.lesson,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ready = course.readyLessons.contains(lesson.id);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: onBack,
            icon: const Icon(
              Icons.arrow_back_rounded,
              size: AppDimensions.agendaActionIcon,
            ),
            label: Text(l10n.mcrBackToChapter(chapter.title)),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.bleuArdoise,
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
            ),
          ),
        ),
        _ClassStates(
          course: course,
          classes: _classesOf(course, chapter),
          state: (c) => _state(l10n, lesson.of(c.id)),
        ),
        KubaPopinCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.sm,
            children: [
              EteeloTonePill(
                icon: ready ? Icons.book_outlined : Icons.schedule_rounded,
                label: ready
                    ? l10n.mcrLessonReadyPill
                    : l10n.mcrLessonComingPill,
                ink: AppColors.bleuArdoise,
                soft: AppColors.bleuArdoiseSoft,
              ),
              if (lesson.goal case final goal?)
                Text(goal, style: AppTypography.bodyMedium),
              Text(
                ready ? l10n.mcrLessonWritten : l10n.mcrLessonNotWritten,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _state(AppLocalizations l10n, LessonState state) {
    final (icon, ink, text) = switch (state.progress) {
      LessonProgress.done => (
        Icons.check_circle_rounded,
        AppColors.vertSavane,
        l10n.mcrLessonDone,
      ),
      LessonProgress.ongoing => (
        Icons.timelapse_rounded,
        AppColors.warningInk,
        l10n.opgOngoing,
      ),
      LessonProgress.untreated => (
        Icons.block_rounded,
        AppColors.warningInk,
        [l10n.mcrLessonAside, ?state.reason].join(' : '),
      ),
      LessonProgress.coming => (
        Icons.radio_button_unchecked_rounded,
        AppColors.textSecondary,
        l10n.opgComing,
      ),
    };
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Icon(icon, size: AppDimensions.agendaActionIcon, color: ink),
        Expanded(
          child: Text(
            text,
            style: AppTypography.bodyMedium.copyWith(color: ink),
          ),
        ),
      ],
    );
  }
}
