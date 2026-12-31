import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/banner/cours_hero_choice.dart';
import 'package:school_app_flutter/features/academics/presentation/widgets/suivi/cours_tiles.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/helpers/programme_labels.dart';
import 'package:school_app_flutter/features/school_programmes/presentation/widgets/common/programme_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau d'un programme : ses deux gestes, et où en est chaque classe.
class ProgrammeHero extends StatelessWidget {
  final ProgrammeDetail programme;
  final bool ordering;
  final VoidCallback onBack;

  /// Nuls : hors connexion, ou rien à déplacer.
  final VoidCallback? onAdd;
  final VoidCallback? onOrder;
  final VoidCallback onHistory;
  final ValueChanged<ProgrammeChapter> onChapter;

  const ProgrammeHero({
    super.key,
    required this.programme,
    required this.ordering,
    required this.onBack,
    required this.onAdd,
    required this.onOrder,
    required this.onHistory,
    required this.onChapter,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = programme;
    final narrow = AgendaHero.isNarrow(context);
    final acts = !ordering && p.chapters.isNotEmpty;
    return CoursHero(
      back: (l10n.opgTitle, onBack),
      leading: ProgrammeTile(
        color: AppColors.terreCuite,
        size: AppDimensions.crsTileHero,
        text: p.levelName.split(' ').first,
      ),
      eyebrow: l10n.opgClassesOf(
        p.levelName,
        p.classes.length,
        ProgrammeLabels.classes(l10n, p.classes),
      ),
      title: p.summary.subject,
      meta: [
        CoursHeroMeta(
          Icons.layers_outlined,
          l10n.opgChapters(p.chapters.length),
        ),
        if (p.chapters.isNotEmpty)
          CoursHeroMeta(
            Icons.checklist_rounded,
            l10n.opgLessons(p.summary.lessons),
          ),
        if (p.lastChange case final change?)
          TextButton.icon(
            onPressed: onHistory,
            icon: const Icon(
              Icons.history_rounded,
              size: AppDimensions.crsMetaIcon,
            ),
            label: Text(
              l10n.opgOrderChanged(ProgrammeLabels.day(context, change.at)),
            ),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.kubaBannerOn,
              textStyle: AppTypography.resultsBannerText.copyWith(
                decoration: TextDecoration.underline,
              ),
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, AppDimensions.minTouchTarget),
            ),
          ),
      ],
      action: !acts || narrow ? null : _actions(l10n, box: null),
      blocks: [
        // Sous 760, à côté du titre, ils l'écraseraient.
        if (acts && narrow)
          LayoutBuilder(builder: (context, box) => _actions(l10n, box: box)),
        if (!ordering && p.chapters.isNotEmpty && p.classes.isNotEmpty)
          _classes(context, l10n),
      ],
    );
  }

  /// L'un sous l'autre au téléphone, côte à côte ailleurs.
  Widget _actions(AppLocalizations l10n, {required BoxConstraints? box}) {
    final buttons = [
      OutlinedButton.icon(
        onPressed: onAdd,
        icon: const Icon(
          Icons.add_rounded,
          size: AppDimensions.agendaActionIcon,
        ),
        label: Text(l10n.opgAddChapter),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.kubaBannerOn,
          disabledForegroundColor: AppColors.kubaBannerOnMuted,
          side: const BorderSide(color: AppColors.resultsBannerLine),
          shape: const StadiumBorder(),
          textStyle: AppTypography.labelLarge,
          minimumSize: const Size(0, AppDimensions.minTouchTarget),
        ),
      ),
      // Tout est commencé : le geste n'existe plus, le panneau dit pourquoi.
      if (programme.canReorder)
        KubaButton(
          label: l10n.opgChangeOrder,
          icon: Icons.layers_outlined,
          onPressed: onOrder,
        ),
    ];
    return box != null && box.maxWidth < AppBreakpoints.classCourseRowMin
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.sm,
            children: buttons,
          )
        : Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: buttons,
          );
  }

  Widget _classes(BuildContext context, AppLocalizations l10n) => LayoutBuilder(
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
              child: _class(context, l10n, i, c),
            ),
        ],
      );
    },
  );

  Widget _class(
    BuildContext context,
    AppLocalizations l10n,
    int index,
    ProgrammeClass c,
  ) {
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
          CoursClassTile(className: c.name, toneIndex: index),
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
