import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une leçon : son numéro, les classes qui l'ont vue, et les motifs de celles
/// qui l'ont laissée de côté.
class ChapterLessonRow extends StatelessWidget {
  final ProgrammeDetail programme;
  final ProgrammeChapter chapter;
  final ProgrammeLesson lesson;
  final int number;

  const ChapterLessonRow({
    super.key,
    required this.programme,
    required this.chapter,
    required this.lesson,
    required this.number,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final classes = [
      for (final c in programme.classes)
        if (chapter.of(c.id) != null) c,
    ];
    final aside = [
      for (final c in classes)
        if (lesson.of(c.id).progress == LessonProgress.untreated) c,
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.md,
      children: [
        SizedBox(
          width: MediaQuery.textScalerOf(
            context,
          ).scale(AppDimensions.crsRankWidth),
          child: Text(
            '$number',
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.bleuArdoise,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xs,
            children: [
              Text(lesson.title, style: AppTypography.bodyMedium),
              if (lesson.code ?? lesson.goal case final detail?)
                Text(
                  detail,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final c in classes)
                    LessonClassTag(c, lesson.of(c.id).progress),
                ],
              ),
              for (final c in aside)
                Text(
                  switch (lesson.of(c.id).reason) {
                    final reason? => l10n.opgSetAside(
                      ClassroomIdentity.inText(c.name),
                      reason,
                    ),
                    null => l10n.opgSetAsideBare(
                      ClassroomIdentity.inText(c.name),
                    ),
                  },
                  style: AppTypography.labelMedium.copyWith(
                    color: AppColors.warningInk,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// « 7A » plein : vue ; doré : en cours ; contour : à venir ; barré : laissée
/// de côté.
class LessonClassTag extends StatelessWidget {
  final ProgrammeClass classroom;
  final LessonProgress progress;

  /// « En cours » en doré plein, sur un fond déjà teinté ; faux par défaut.
  final bool strong;

  const LessonClassTag(
    this.classroom,
    this.progress, {
    super.key,
    this.strong = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (fill, edge, ink, label) = switch (progress) {
      LessonProgress.done => (
        AppColors.vertSavane,
        AppColors.vertSavane,
        AppColors.textOnDark,
        l10n.opgDone,
      ),
      LessonProgress.ongoing => (
        strong ? AppColors.orDoux : AppColors.crsTodoSoft,
        AppColors.orDoux,
        strong ? AppColors.bleuProfond : AppColors.warningInk,
        l10n.opgOngoing,
      ),
      LessonProgress.untreated => (
        AppColors.crsTodoSoft,
        AppColors.crsTodoSoft,
        AppColors.warningInk,
        l10n.opgUntreatedShort,
      ),
      LessonProgress.coming => (
        AppColors.surfaceRaised,
        AppColors.border,
        AppColors.textSecondary,
        l10n.opgComing,
      ),
    };
    final name = ClassroomIdentity.inText(classroom.name);
    return Semantics(
      label: '$name, $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: AppRadius.brSm,
          border: Border.all(color: edge),
        ),
        child: Text(
          name,
          style: AppTypography.labelSmall.copyWith(
            color: ink,
            fontWeight: FontWeight.w700,
            decoration: progress == LessonProgress.untreated
                ? TextDecoration.lineThrough
                : null,
          ),
        ),
      ),
    );
  }
}
