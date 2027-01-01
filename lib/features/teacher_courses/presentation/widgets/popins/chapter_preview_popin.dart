import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/status/eteelo_notice.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/helpers/teacher_course_labels.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/popins/chapter_preview_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'aperçu d'un chapitre, et de chacune de ses leçons dans la même fenêtre.
/// Un chapitre que l'école a refusé s'y corrige ou s'y retire.
class ChapterPreviewPopin extends StatefulWidget {
  final TeacherCourse course;
  final ProgrammeChapter chapter;
  final ValueChanged<ProgrammeChapter> onOpen;

  /// Nuls : le compte ne change pas les programmes.
  final ValueChanged<ProgrammeChapter>? onFix;
  final ValueChanged<ProgrammeChapter>? onDiscard;

  const ChapterPreviewPopin({
    super.key,
    required this.course,
    required this.chapter,
    required this.onOpen,
    required this.onFix,
    required this.onDiscard,
  });

  @override
  State<ChapterPreviewPopin> createState() => _ChapterPreviewPopinState();
}

class _ChapterPreviewPopinState extends State<ChapterPreviewPopin> {
  late int _index = widget.course.programme.chapters.indexOf(widget.chapter);

  /// La leçon lue ; nulle, le chapitre.
  int? _lesson;
  bool _forward = true;

  ProgrammeDetail get _programme => widget.course.programme;
  ProgrammeChapter get _chapter => _programme.chapters[_index];
  ChapterSync? get _unsent => widget.course.unsent[_chapter.id];

  void _show({int? chapter, int? lesson}) => setState(() {
    _forward = chapter != null
        ? chapter > _index
        : (lesson ?? -1) > (_lesson ?? -1);
    _index = chapter ?? _index;
    _lesson = lesson;
  });

  void _leave(ValueChanged<ProgrammeChapter> then) {
    final chapter = _chapter;
    Navigator.of(context).pop();
    then(chapter);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final chapter = _chapter;
    final rank = _lesson;
    final lesson = rank == null ? null : chapter.lessons[rank];
    final subject = '${_programme.summary.subject}, ${_programme.levelName}';
    return PopScope(
      canPop: rank == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _show();
      },
      child: KubaPopin(
        width: AppDimensions.crsPopin,
        leading: ProgrammeTile(
          color: AppColors.info,
          size: AppDimensions.crsTileHero,
          text: '${(rank ?? _index) + 1}',
        ),
        overtitle: lesson == null
            ? subject
            : [subject, ?lesson.code].join(', '),
        title: lesson?.title ?? chapter.title,
        head: [
          if (lesson == null) ...[
            const SizedBox(height: AppSpacing.tight),
            _meta(l10n, chapter),
          ],
        ],
        body: EtStepSwitcher(
          stepKey: (_index, rank),
          forward: _forward,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              if (lesson != null)
                ChapterLessonView(
                  course: widget.course,
                  chapter: chapter,
                  lesson: lesson,
                  onBack: _show,
                )
              else ...[
                if (_unsent case final unsent?) _notice(l10n, unsent),
                ChapterClassesCard(course: widget.course, chapter: chapter),
                if (chapter.lessons.isEmpty)
                  ProgrammeEmptyLine(l10n.opgLessons(0))
                else
                  ChapterLessonsCard(
                    course: widget.course,
                    chapter: chapter,
                    onLesson: (i) => _show(lesson: i),
                  ),
              ],
            ],
          ),
        ),
        foot: _foot(l10n, chapter),
      ),
    );
  }

  Widget _meta(AppLocalizations l10n, ProgrammeChapter chapter) {
    final branch = _programme.branches.length < 2
        ? null
        : _programme.branches
              .where((b) => b.id == chapter.branchId)
              .firstOrNull;
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.xs,
      children: [
        CoursHeroMeta(
          Icons.calendar_today_outlined,
          ProgrammeLabels.period(l10n, _programme.period(chapter.periodId)),
        ),
        if (branch != null) CoursHeroMeta(Icons.layers_outlined, branch.name),
        CoursHeroMeta(
          Icons.checklist_rounded,
          ProgrammeLabels.lessons(l10n, chapter),
        ),
      ],
    );
  }

  Widget _notice(AppLocalizations l10n, ChapterSync unsent) =>
      unsent.state == RecordSyncState.failed
      ? EteeloNotice.error(TeacherCourseLabels.refusal(l10n, unsent.code))
      : EteeloNotice.warning(l10n.mcrPendingNote);

  Widget _foot(AppLocalizations l10n, ProgrammeChapter chapter) {
    final rank = _lesson;
    final refused = _unsent?.state == RecordSyncState.failed;
    final fix = refused ? widget.onFix : null;
    final discard = refused ? widget.onDiscard : null;
    return PopinPager(
      index: rank ?? _index,
      count: rank == null ? _programme.chapters.length : chapter.lessons.length,
      onIndex: (i) => rank == null ? _show(chapter: i) : _show(lesson: i),
      previousTooltip: rank == null
          ? l10n.opgPreviousChapter
          : l10n.mcrPreviousLesson,
      nextTooltip: rank == null ? l10n.opgNextChapter : l10n.mcrNextLesson,
      label: fix == null ? l10n.mcrOpenChapter : l10n.mcrFix,
      icon: fix == null ? Icons.menu_book_outlined : Icons.edit_outlined,
      // Tant que l'école ne l'a pas, le chapitre ne s'ouvre pas.
      onOpen: fix != null
          ? () => _leave(fix)
          : _unsent == null
          ? () => _leave(widget.onOpen)
          : null,
      secondary: discard == null
          ? null
          : KubaButton(
              label: l10n.mcrDiscard,
              icon: Icons.delete_outline_rounded,
              tone: KubaButtonTone.outline,
              onPressed: () => _leave(discard),
            ),
    );
  }
}
