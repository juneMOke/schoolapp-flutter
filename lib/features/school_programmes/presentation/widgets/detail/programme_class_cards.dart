import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_choice.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Où en est chaque classe, sur le bandeau d'un programme ; une carte ouvre le
/// chapitre en cours.
class ProgrammeClassCards extends StatelessWidget {
  final ProgrammeDetail programme;
  final ValueChanged<ProgrammeChapter> onChapter;

  /// La couleur d'une classe ; nul, son rang dans le programme.
  final int Function(ProgrammeClass c)? toneOf;

  const ProgrammeClassCards({
    super.key,
    required this.programme,
    required this.onChapter,
    this.toneOf,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final min = MediaQuery.textScalerOf(
        context,
      ).scale(AppDimensions.opgClassCard);
      const gap = AppSpacing.md;
      final fit = ((box.maxWidth + gap) / (min + gap)).floor().clamp(1, 4);
      final columns = programme.classes.length.clamp(1, fit);
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (i, c) in programme.classes.indexed)
            SizedBox(
              width: width.floorToDouble(),
              child: _class(context, i, c),
            ),
        ],
      );
    },
  );

  Widget _class(BuildContext context, int index, ProgrammeClass c) {
    final l10n = AppLocalizations.of(context)!;
    final progress = programme.summary.of(c.id);
    final chapter = programme.chapter(progress?.currentChapterId);
    final lesson = chapter == null
        ? -1
        : chapter.lessons.indexWhere((l) => l.id == progress!.currentLessonId);
    final title =
        chapter?.title ??
        ((progress?.started ?? false) ? l10n.opgFinished : l10n.opgIdleLong);
    final where = lesson < 0
        ? null
        : l10n.opgLessonAt(
            lesson + 1,
            chapter!.lessons.length,
            chapter.lessons[lesson].title,
          );
    final seen = progress?.seen;
    final late = progress?.late ?? false;
    return CoursHeroChoice(
      selected: false,
      onTap: () => onChapter(chapter ?? programme.chapters.last),
      semantics: [
        c.name,
        title,
        if (seen != null) '$seen %',
        if (progress?.expected case final e?) l10n.opgExpected(e),
        if (late) l10n.opgLate,
        ?where,
      ].join('. '),
      builder: (context, ink, muted) => Row(
        spacing: AppSpacing.md,
        children: [
          CoursClassTile(
            className: c.name,
            toneIndex: toneOf?.call(c) ?? index,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.tight,
              children: [
                Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.labelLarge.copyWith(
                          color: ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (late)
                      const Icon(
                        Icons.history_rounded,
                        size: AppDimensions.crsMetaIcon,
                        color: AppColors.crsJnLateOnDark,
                      ),
                    if (seen != null)
                      Text(
                        '$seen %',
                        style: AppTypography.labelLarge.copyWith(
                          color: late ? AppColors.crsJnLateOnDark : ink,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
                if (seen != null)
                  ResultsGauge(
                    percent: seen.toDouble(),
                    marker: progress?.expected?.toDouble(),
                    markerColor: AppColors.orDoux,
                    color: late
                        ? AppColors.crsJnLateOnDark
                        : AppColors.crsJnDoneOnDark,
                    track: AppColors.opgOnBannerTrack,
                    height: AppDimensions.crsGauge,
                    roundEnd: true,
                  ),
                if (where != null)
                  Text(
                    where,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.bodySmall.copyWith(color: muted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
