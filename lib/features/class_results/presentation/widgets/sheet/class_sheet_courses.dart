import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_sheet.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/common/class_threshold_bar.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_cells.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sheet/class_sheet_tile.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_rate_tone.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les cours d'une fiche qui ont une note, du plus fort au plus faible.
List<ClassResultsSheetCourse> classSheetRanked(ClassResultsSheet sheet) {
  final order =
      [
        for (final (i, c) in sheet.cours.indexed)
          if (c.pourcentage != null) (i, c),
      ]..sort((a, b) {
        final byScore = b.$2.pourcentage!.compareTo(a.$2.pourcentage!);
        return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
      });
  return [for (final (_, c) in order) c];
}

/// « Points forts » et « À travailler » : deux cours chacun, jamais le même
/// des deux côtés.
class ClassSheetStrengths extends StatelessWidget {
  final ClassResultsSheet sheet;

  const ClassSheetStrengths({super.key, required this.sheet});

  static const _each = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ranked = classSheetRanked(sheet);
    final strong = ranked.take(_each).toList();
    final weak = ranked.reversed
        .take(ranked.length - strong.length)
        .take(_each);
    if (strong.isEmpty) return const SizedBox.shrink();
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _box(
              l10n,
              title: l10n.rcvSheetStrong,
              icon: Icons.trending_up_rounded,
              ink: AppColors.rdReadyInk,
              soft: AppColors.rcvRiseWash,
              courses: strong,
            ),
          ),
          if (weak.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _box(
                l10n,
                title: l10n.rcvSheetWeak,
                icon: Icons.track_changes_rounded,
                ink: AppColors.rdLateInk,
                soft: AppColors.rcvDropWash,
                courses: weak.toList(),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _box(
    AppLocalizations l10n, {
    required String title,
    required IconData icon,
    required Color ink,
    required Color soft,
    required List<ClassResultsSheetCourse> courses,
  }) => DecoratedBox(
    decoration: BoxDecoration(
      color: soft,
      borderRadius: BorderRadius.circular(AppDimensions.rdFigureRadius),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: AppDimensions.rdStateIcon + 1, color: ink),
              const SizedBox(width: AppSpacing.xs + 1),
              Flexible(
                child: Text(
                  title,
                  style: AppTypography.labelMedium.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.tight),
          for (final c in courses)
            Row(
              children: [
                Expanded(
                  child: Text(
                    c.libelle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.resultsBannerText.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.bleuProfond,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  l10n.rclPercent(
                    ClassRankingCells.whole(c.pourcentage, sheet.entete.seuil),
                  ),
                  style: AppTypography.resultsBannerControl.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
        ],
      ),
    ),
  );
}

/// « Tous les cours » : la barre de l'élève, le trait de la classe. Les cours
/// sans note ferment la liste.
class ClassSheetCourses extends StatelessWidget {
  final ClassResultsSheet sheet;

  const ClassSheetCourses({super.key, required this.sheet});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final seuil = sheet.entete.seuil;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final courses = [
      ...classSheetRanked(sheet),
      for (final c in sheet.cours)
        if (c.pourcentage == null) c,
    ];
    return ClassSheetCard(
      title: l10n.rcvSheetCourses,
      hint: l10n.rcvSheetCoursesHint,
      child: Column(
        children: [
          for (final c in courses)
            ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppDimensions.rcvSheetCourse,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: AppDimensions.rcvSheetCourseName,
                    child: Text(
                      c.libelle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.resultsBannerText.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.bleuProfond,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: ClassThresholdBar(
                      value: c.pourcentage,
                      marker: c.moyenneClasse,
                      color: resultsRateTone(c.pourcentage, seuil),
                      thin: true,
                    ),
                  ),
                  SizedBox(
                    width: AppDimensions.rcvPercent * scale,
                    child: Text(
                      c.pourcentage == null
                          ? '—'
                          : '${ClassRankingCells.whole(c.pourcentage, seuil)}%',
                      textAlign: TextAlign.end,
                      style: AppTypography.resultsBannerControl.copyWith(
                        fontWeight: FontWeight.w700,
                        color: c.pourcentage == null
                            ? AppColors.textMutedAa
                            : resultsRateTone(c.pourcentage, seuil),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
