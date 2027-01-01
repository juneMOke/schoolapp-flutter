import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/controls/eteelo_filter_chip.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/components/status/record_sync_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_outline_button.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/detail/chapters_table.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/detail/programme_class_cards.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/teacher_courses_cubit.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/helpers/teacher_course_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un cours ouvert : où en est chaque classe, puis ses chapitres par période.
class CourseView extends StatelessWidget {
  final TeacherCourse course;
  final String? branchId;
  final ChapterFlash? flash;

  /// Nul : le compte ne change pas les programmes.
  final VoidCallback? onAdd;
  final VoidCallback onBack;
  final ValueChanged<String?> onBranch;
  final ValueChanged<ProgrammeChapter> onChapter;

  const CourseView({
    super.key,
    required this.course,
    required this.branchId,
    required this.flash,
    required this.onAdd,
    required this.onBack,
    required this.onBranch,
    required this.onChapter,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = course.programme;
    final ready = course.readyCount;
    final filled = p.chapters.isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.lg,
      children: [
        CoursHero(
          back: (l10n.mcrTitle, onBack),
          leading: ProgrammeTile(
            color: AppColors.info,
            size: AppDimensions.crsTileHero,
            text: TeacherCourseLabels.level(course),
          ),
          eyebrow: TeacherCourseLabels.classes(l10n, course),
          title: p.summary.subject,
          meta: [
            if (filled) ...[
              CoursHeroMeta(
                Icons.layers_outlined,
                l10n.opgChapters(p.chapters.length),
              ),
              CoursHeroMeta(
                Icons.checklist_rounded,
                l10n.opgLessons(p.summary.lessons),
              ),
              if (ready > 0)
                CoursHeroMeta(Icons.book_outlined, l10n.mcrReady(ready)),
            ],
          ],
          action: filled && onAdd != null
              ? CoursHeroOutlineButton(
                  label: l10n.opgAddChapter,
                  icon: Icons.add_rounded,
                  onPressed: onAdd,
                )
              : null,
          blocks: [
            if (filled)
              ProgrammeClassCards(
                programme: p,
                toneOf: course.toneOf,
                onChapter: onChapter,
              ),
          ],
        ),
        if (p.lastChange case final change? when filled)
          EteeloNotice.tinted(
            icon: Icons.swap_vert_rounded,
            ink: AppColors.bleuArdoise,
            background: AppColors.bleuArdoiseSoft,
            message: [
              l10n.mcrOrderChangedOn(ProgrammeLabels.day(context, change.at)),
              if (change.message case final message?) '« $message »',
            ].join(' '),
          ),
        if (filled)
          _chapters(l10n)
        else
          EteeloEmptyResult(
            label: l10n.mcrEmptyProgrammeTitle,
            description: l10n.mcrEmptyProgrammeHint,
            medallionIcon: Icons.layers_outlined,
            fullWidthCard: true,
            primaryAction: onAdd == null
                ? null
                : KubaButton(
                    label: l10n.opgAddChapter,
                    icon: Icons.add_rounded,
                    onPressed: onAdd,
                  ),
          ),
      ],
    );
  }

  Widget _chapters(AppLocalizations l10n) {
    final p = course.programme;
    final used = {for (final c in p.chapters) c.branchId};
    final branches = [
      for (final b in p.branches)
        if (used.contains(b.id)) b,
    ];
    final selected = branches.any((b) => b.id == branchId) ? branchId : null;
    return ResultsPanel(
      icon: Icons.layers_outlined,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.bleuArdoiseSoft,
      title: l10n.mcrProgramme,
      subtitle: l10n.mcrProgrammeHint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          if (branches.length > 1)
            Semantics(
              container: true,
              explicitChildNodes: true,
              label: l10n.mcrBranches,
              child: Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final (id, name) in [
                    (null, l10n.mcrBranchAll),
                    for (final b in branches) (b.id, b.name),
                  ])
                    EteeloFilterChip(
                      label: name,
                      selected: selected == id,
                      color: AppColors.bleuArdoise,
                      soft: AppColors.bleuArdoiseSoft,
                      ink: AppColors.bleuArdoise,
                      padTapTarget: true,
                      onTap: () => onBranch(id),
                    ),
                ],
              ),
            ),
          ChaptersTable(
            programme: p,
            branchId: selected,
            flash: switch (flash) {
              final f? => (id: f.id, keys: {f.chapterId}),
              null => null,
            },
            onOpen: onChapter,
            pillsOf: (c) => _pills(l10n, c),
          ),
        ],
      ),
    );
  }

  Widget? _pills(AppLocalizations l10n, ProgrammeChapter chapter) {
    final pills = [
      if (chapter.lessons.isNotEmpty &&
          chapter.lessons.every((l) => course.readyLessons.contains(l.id)))
        EteeloTonePill(
          icon: Icons.book_outlined,
          label: l10n.mcrChapterReady,
          ink: AppColors.bleuArdoise,
          soft: AppColors.bleuArdoiseSoft,
        ),
      if (!chapter.ofSchool)
        EteeloTonePill(
          icon: Icons.person_outline_rounded,
          label: course.mine.contains(chapter.id) || chapter.author == null
              ? l10n.mcrAddedByYou
              : l10n.opgAddedBy(chapter.author!.name),
          ink: AppColors.terreCuite,
          soft: AppColors.terreCuiteSoft,
          maxLines: 2,
        ),
      if (course.unsent[chapter.id] case final unsent?)
        RecordSyncPill(state: unsent.state),
    ];
    return pills.isEmpty
        ? null
        : Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: pills,
          );
  }
}
