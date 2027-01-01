import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_outline_button.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/chapter_sheet.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/cubit/teacher_courses_cubit.dart';
import 'package:school_app_flutter/features/teacher_courses/presentation/widgets/chapter/chapter_tabs.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'un chapitre : d'où il vient, sa période, ses leçons, et ses
/// trois parties.
class ChapterHero extends StatelessWidget {
  final OpenChapter open;
  final ChapterPart part;
  final ValueChanged<ChapterPart> onPart;
  final VoidCallback onBack;

  /// Nul : le compte ne prépare pas.
  final VoidCallback? onPrepare;

  const ChapterHero({
    super.key,
    required this.open,
    required this.part,
    required this.onPart,
    required this.onBack,
    required this.onPrepare,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final programme = open.course.programme;
    final chapter = open.chapter;
    final course = '${programme.summary.subject}, ${programme.levelName}';
    final branch = programme.branches.length < 2
        ? null
        : programme.branches.where((b) => b.id == chapter.branchId).firstOrNull;
    final codes = [for (final l in chapter.lessons) ?l.code];
    return CoursHero(
      back: (course, onBack),
      leading: ProgrammeTile(
        color: AppColors.info,
        size: AppDimensions.crsTileHero,
        text: '${programme.numberOf(chapter)}',
      ),
      eyebrow: branch?.name ?? course,
      title: chapter.title,
      meta: [
        CoursHeroMeta(
          Icons.calendar_today_outlined,
          ProgrammeLabels.period(l10n, programme.period(chapter.periodId)),
        ),
        CoursHeroMeta(
          Icons.checklist_rounded,
          l10n.opgLessons(chapter.lessons.length),
        ),
        if (codes.isNotEmpty)
          CoursHeroMeta(
            Icons.account_balance_outlined,
            codes.length == 1
                ? codes.single
                : l10n.crsChCodes(codes.first, codes.last),
          ),
      ],
      action: onPrepare == null
          ? null
          : CoursHeroOutlineButton(
              label: l10n.crsChPrepare,
              icon: Icons.edit_outlined,
              onPressed: onPrepare,
            ),
      blocks: [ChapterTabs(part: part, onPart: onPart)],
    );
  }
}
