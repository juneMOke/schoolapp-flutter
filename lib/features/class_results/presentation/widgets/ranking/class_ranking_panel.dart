import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_filters.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_layout.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_rank_slide.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_row.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_head.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'onglet Classement (R7 à R9) : filtres rapides, recherche, puis une
/// ligne par élève. Changer de temps fait **glisser** chaque élève vers son
/// nouveau rang ; un filtre réduit la liste sans mouvement.
class ClassRankingPanel extends StatelessWidget {
  final ClassResults results;
  final ClassResultsFilters filters;
  final ValueChanged<ClassResultsOutcome> onOutcome;
  final ValueChanged<String> onQuery;
  final ValueChanged<String> onStudent;

  /// Change à chaque réponse du serveur.
  final int generation;

  const ClassRankingPanel({
    super.key,
    required this.results,
    required this.filters,
    required this.onOutcome,
    required this.onQuery,
    required this.onStudent,
    required this.generation,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = filters.apply(results);
    final since = results.entete.comparaison?.code;
    final seuil = results.entete.seuil;
    return ResultsBoardCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: ResultsBoardCard.innerRadius,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final layout = ClassRankingLayout.of(
              context,
              constraints.maxWidth,
              results.colonnes,
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClassRankingFilters(
                  results: results,
                  filters: filters,
                  onOutcome: onOutcome,
                  onQuery: onQuery,
                ),
                if (layout.wide)
                  ClassRankingHead(layout: layout)
                else
                  const Divider(height: 1, color: AppColors.rdRowLine),
                if (rows.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.xxl),
                    child: Text(
                      l10n.rcvNoMatch,
                      textAlign: TextAlign.center,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                for (final (i, s) in rows.indexed)
                  ClassRankSlide(
                    key: ValueKey(s.studentId),
                    index: i,
                    generation: generation,
                    child: ClassRankingRow(
                      student: s,
                      results: results,
                      layout: layout,
                      onOpen: () => onStudent(s.studentId),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppDimensions.rdFriseGap,
                  ),
                  child: Text(
                    since == null
                        ? l10n.rcvFoot(seuil)
                        : l10n.rcvFootMoves(since, seuil),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textMutedAa,
                      letterSpacing: 0,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
