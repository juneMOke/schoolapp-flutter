import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_row_eye_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/popins/suivi_popin_parts.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/suivi_table.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/helpers/teacher_course_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'aperçu d'un cours : où en est chaque classe, sa prochaine séance, et
/// d'où vient le cours.
class CoursePreviewPopin extends StatefulWidget {
  final List<TeacherCourse> courses;
  final int index;
  final DateTime today;
  final ValueChanged<TeacherCourse> onOpen;
  final void Function(TeacherCourse course, ProgrammeChapter chapter) onChapter;

  /// Nul : le compte n'a pas l'emploi du temps.
  final VoidCallback? onTimetable;

  const CoursePreviewPopin({
    super.key,
    required this.courses,
    required this.index,
    required this.today,
    required this.onOpen,
    required this.onChapter,
    required this.onTimetable,
  });

  @override
  State<CoursePreviewPopin> createState() => _CoursePreviewPopinState();
}

class _CoursePreviewPopinState extends State<CoursePreviewPopin> {
  late int _index = widget.index;

  TeacherCourse get _course => widget.courses[_index];

  /// Referme l'aperçu, puis fait le geste.
  void _leave(VoidCallback then) {
    Navigator.of(context).pop();
    then();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final course = _course;
    final p = course.programme;
    return KubaPopin(
      width: AppDimensions.crsPopin,
      leading: ProgrammeTile(
        color: AppColors.info,
        size: AppDimensions.crsTileHero,
        text: TeacherCourseLabels.level(course),
      ),
      overtitle: p.levelName,
      title: p.summary.subject,
      head: [
        const SizedBox(height: AppSpacing.tight),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          children: [
            CoursHeroMeta(
              Icons.people_outline_rounded,
              l10n.opgClasses(p.classes.length),
            ),
            CoursHeroMeta(
              Icons.layers_outlined,
              l10n.opgChapters(p.chapters.length),
            ),
          ],
        ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          for (final c in p.classes) KubaPopinCard(child: _class(l10n, c)),
          KubaPopinCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                SuiviLead(
                  tile: const _SourceIcon(
                    Icons.account_balance_outlined,
                    filled: false,
                  ),
                  title: l10n.mcrSchoolProgramme,
                  subtitle: l10n.mcrInProgramme(p.summary.lessons),
                ),
                SuiviLead(
                  tile: const _SourceIcon(
                    Icons.person_outline_rounded,
                    filled: true,
                  ),
                  title: l10n.mcrYourVersion,
                  subtitle: l10n.mcrWritten(course.readyCount),
                ),
              ],
            ),
          ),
        ],
      ),
      foot: PopinPager(
        index: _index,
        count: widget.courses.length,
        onIndex: (i) => setState(() => _index = i),
        previousTooltip: l10n.mcrPreviousCourse,
        nextTooltip: l10n.mcrNextCourse,
        label: l10n.mcrOpenCourse,
        icon: Icons.menu_book_outlined,
        onOpen: () => _leave(() => widget.onOpen(course)),
      ),
    );
  }

  Widget _class(AppLocalizations l10n, ProgrammeClass c) {
    final p = _course.programme;
    final progress = p.summary.of(c.id);
    final chapter = p.chapter(progress?.currentChapterId);
    final rank =
        chapter?.lessons.indexWhere((l) => l.id == progress?.currentLessonId) ??
        -1;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        CoursClassTile(className: c.name, toneIndex: _course.toneOf(c)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              Text(
                chapter?.title ?? TeacherCourseLabels.where(l10n, _course, c),
                style: AppTypography.titleSmall,
              ),
              if (rank >= 0)
                Text(
                  l10n.mcrLessonShort(rank + 1, chapter!.lessons[rank].title),
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              if (_course.next[c.id] case final next?) _session(next),
              if (progress != null && !progress.idle && progress.seen != null)
                ClassProgressGauge(progress),
            ],
          ),
        ),
        if (chapter != null)
          EteeloRowEyeButton(
            tooltip: l10n.opgPreview(chapter.title),
            onPressed: () => _leave(() => widget.onChapter(_course, chapter)),
          ),
      ],
    );
  }

  /// « Prochaine séance demain à 11:10 », qui mène à l'emploi du temps.
  Widget _session(NextSession next) {
    final text = TeacherCourseLabels.session(
      context,
      next,
      today: widget.today,
    );
    final open = widget.onTimetable;
    if (open == null) {
      return Text(
        text,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: () => _leave(open),
        icon: const Icon(
          Icons.calendar_today_outlined,
          size: AppDimensions.crsMetaIcon,
        ),
        label: Text(text),
        style: TextButton.styleFrom(
          foregroundColor: AppColors.bleuArdoise,
          textStyle: AppTypography.labelMedium,
          padding: EdgeInsets.zero,
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
        ),
      ),
    );
  }
}

class _SourceIcon extends StatelessWidget {
  final IconData icon;
  final bool filled;

  const _SourceIcon(this.icon, {required this.filled});

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: AppDimensions.mcrClassTile / 2,
    backgroundColor: filled ? AppColors.terreCuite : AppColors.bleuArdoiseSoft,
    child: Icon(
      icon,
      size: AppDimensions.agendaActionIcon,
      color: filled ? AppColors.textOnDark : AppColors.bleuArdoise,
    ),
  );
}
