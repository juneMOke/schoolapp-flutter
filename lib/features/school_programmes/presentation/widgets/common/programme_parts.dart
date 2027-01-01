import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/components/status/eteelo_tone_pill.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_overview.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un pavé de couleur : le livre d'un domaine, le niveau d'un programme.
class ProgrammeTile extends StatelessWidget {
  final Color color;
  final double size;

  /// Nul : [icon].
  final String? text;
  final IconData icon;

  const ProgrammeTile({
    super.key,
    required this.color,
    this.text,
    this.icon = Icons.menu_book_outlined,
    this.size = AppDimensions.crsTile,
  });

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(
          size * AppDimensions.crsTileRadiusPart,
        ),
        boxShadow: AppElevation.shadowCard,
      ),
      child: switch (text) {
        final text? => FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            text,
            style: AppTypography.labelLarge.copyWith(
              fontSize: size * AppDimensions.crsTileTextPart,
              fontWeight: FontWeight.w700,
              color: AppColors.textOnDark,
            ),
          ),
        ),
        null => Icon(
          icon,
          size: size * AppDimensions.crsTileIconPart,
          color: AppColors.textOnDark,
        ),
      },
    ),
  );
}

/// Le numéro d'un chapitre ; [quiet] : gris, il ne bouge plus.
class ChapterNumber extends StatelessWidget {
  final int number;
  final bool quiet;

  const ChapterNumber(this.number, {super.key, this.quiet = false});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: AppDimensions.crsTile,
      height: AppDimensions.crsTile,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: quiet ? AppColors.opgLockedBadge : AppColors.bleuArdoiseSoft,
        borderRadius: AppRadius.brMd,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '$number',
          style: AppTypography.titleSmall.copyWith(
            color: quiet ? AppColors.textSecondary : AppColors.bleuArdoise,
          ),
        ),
      ),
    ),
  );
}

/// La part vue par une classe : « 49 % », sa jauge, le trait de l'attendu ;
/// rouge avec l'horloge si elle est en retard.
class ProgressCell extends StatelessWidget {
  final ClassProgress? progress;

  const ProgressCell(this.progress, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final progress = this.progress;
    if (progress == null || progress.idle || progress.seen == null) {
      return Text(
        l10n.opgIdle,
        style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
      );
    }
    final ink = progress.late ? AppColors.error : AppColors.textPrimary;
    return Semantics(
      label: [
        '${progress.seen} %',
        if (progress.expected case final expected?) l10n.opgExpected(expected),
        if (progress.late) l10n.opgLate,
      ].join(', '),
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.tight,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.tight,
            children: [
              Flexible(
                child: Text(
                  '${progress.seen} %',
                  style: AppTypography.labelLarge.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (progress.late)
                Icon(
                  Icons.history_rounded,
                  size: AppDimensions.crsMetaIcon,
                  color: ink,
                ),
            ],
          ),
          ResultsGauge(
            percent: progress.seen!.toDouble(),
            marker: progress.expected?.toDouble(),
            markerColor: AppColors.bleuProfond,
            color: progress.late ? AppColors.error : AppColors.vertSavane,
            height: AppDimensions.crsGauge,
            roundEnd: true,
          ),
        ],
      ),
    );
  }
}

/// La jauge d'une classe et ce qu'elle veut dire : « 49 % », « attendu 55 % »,
/// « Dans les temps ». [progress] a commencé.
class ClassProgressGauge extends StatelessWidget {
  final ClassProgress progress;

  const ClassProgressGauge(this.progress, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final late = progress.late;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.xs,
      children: [
        ResultsGauge(
          percent: progress.seen!.toDouble(),
          marker: progress.expected?.toDouble(),
          markerColor: AppColors.bleuProfond,
          color: late ? AppColors.error : AppColors.vertSavane,
          height: AppDimensions.crsGauge,
          roundEnd: true,
        ),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              '${progress.seen} %',
              style: AppTypography.labelLarge.copyWith(
                fontWeight: FontWeight.w700,
                color: late ? AppColors.error : AppColors.textPrimary,
              ),
            ),
            if (progress.expected case final expected?) ...[
              Text(l10n.opgExpected(expected), style: muted),
              late
                  ? EteeloTonePill(
                      icon: Icons.history_rounded,
                      label: l10n.opgLate,
                      ink: AppColors.error,
                      soft: AppColors.crsLowSoft,
                    )
                  : EteeloTonePill(
                      icon: Icons.check_rounded,
                      label: l10n.opgOnTime,
                      ink: AppColors.vertSavane,
                      soft: AppColors.crsDoneSoft,
                    ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Un chapitre dans une classe : « Terminé », ses leçons en segments, ou
/// « À venir ».
class ChapterStateCell extends StatelessWidget {
  final ProgrammeChapter chapter;
  final String classroomId;

  const ChapterStateCell({
    super.key,
    required this.chapter,
    required this.classroomId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    switch (chapter.of(classroomId)) {
      case null:
        return Text(
          '—',
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textMutedAa,
          ),
        );
      case ChapterProgress.done:
        return Row(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            Container(
              width: AppDimensions.opgCheck,
              height: AppDimensions.opgCheck,
              decoration: const BoxDecoration(
                color: AppColors.vertSavane,
                borderRadius: AppRadius.brSm,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: AppDimensions.crsMetaIcon,
                color: AppColors.textOnDark,
              ),
            ),
            Flexible(
              child: Text(
                l10n.opgDone,
                style: AppTypography.bodyMedium.copyWith(
                  color: AppColors.vertSavane,
                ),
              ),
            ),
          ],
        );
      case ChapterProgress.coming:
        return Text(
          l10n.opgComing,
          style: AppTypography.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        );
      case ChapterProgress.ongoing:
        final states = [
          for (final l in chapter.lessons) l.of(classroomId).progress,
        ];
        final done = states.where((s) => s == LessonProgress.done).length;
        final text = l10n.opgOfLessons(done, states.length);
        final figure = '$done';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.tight,
          children: [
            ExcludeSemantics(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppDimensions.opgSegments,
                ),
                child: Row(
                  spacing: AppSpacing.xs / 2,
                  children: [
                    for (final state in states)
                      Expanded(
                        child: Container(
                          height: AppDimensions.opgSegment,
                          decoration: BoxDecoration(
                            color: switch (state) {
                              LessonProgress.done => AppColors.vertSavane,
                              LessonProgress.ongoing => AppColors.orDoux,
                              LessonProgress.untreated => AppColors.textMutedAa,
                              LessonProgress.coming => AppColors.rtbGaugeTrack,
                            },
                            borderRadius: AppRadius.brPill,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Text.rich(
              TextSpan(
                children: [
                  if (text.startsWith(figure)) ...[
                    TextSpan(
                      text: figure,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextSpan(text: text.substring(figure.length)),
                  ] else
                    TextSpan(text: text),
                ],
              ),
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        );
    }
  }
}

/// Le texte d'une zone sans ligne.
class ProgrammeEmptyLine extends StatelessWidget {
  final String text;

  const ProgrammeEmptyLine(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: AppTypography.bodyMedium.copyWith(color: AppColors.textSecondary),
    ),
  );
}
