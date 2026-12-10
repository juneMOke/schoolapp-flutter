import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_effects.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/components/results/results_segmented.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_view_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/list/class_results_card.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/list/class_results_filters_bar.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/list/class_results_heatmap.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/list/class_results_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Élèves de la classe » : Classement ou Par cours, filtres, liste.
/// Toucher un élève ouvre sa fiche (I9).
class ClassResultsStudentsPanel extends StatelessWidget {
  final ClassResults results;
  final ClassResultsFilters filters;
  final ClassResultsViewCubit view;
  final Object? replayKey;
  final ValueChanged<String> onStudent;

  const ClassResultsStudentsPanel({
    super.key,
    required this.results,
    required this.filters,
    required this.view,
    required this.onStudent,
    this.replayKey,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = filters.apply(results);
    final ranking = filters.tab == ClassResultsTab.ranking;
    // Un filtre change : les lignes rejouent leur cascade ; une frappe, non.
    final replay = Object.hash(
      replayKey,
      filters.tab,
      filters.outcome,
      filters.gender,
      filters.bucket,
      filters.sort,
    );
    return ResultsPanel(
      icon: Icons.format_list_bulleted,
      tone: AppColors.bleuArdoise,
      toneSoft: AppColors.surfaceAlt,
      title: l10n.rclStudentsTitle,
      subtitle: l10n.rclStudentsSubtitle(
        ranking ? l10n.rclTabRanking : l10n.rclTabCourses,
        results.entete.cibleLibelle,
      ),
      action: ResultsSegmented<ClassResultsTab>(
        value: filters.tab,
        options: [
          (ClassResultsTab.ranking, l10n.rclTabRanking),
          (ClassResultsTab.courses, l10n.rclTabCourses),
        ],
        onChanged: view.tab,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClassResultsFiltersBar(
            header: results.entete,
            filters: filters,
            shown: rows.length,
            onQuery: view.query,
            onOutcome: view.outcome,
            onGender: view.gender,
            onClearBucket: () => view.bucket(null),
          ),
          const SizedBox(height: AppDimensions.spacingM),
          if (rows.isEmpty)
            EteeloEmptyResult(
              medallionIcon: Icons.filter_alt_off_outlined,
              label: l10n.rclNoMatchTitle,
              description: l10n.rclNoMatchMessage,
              primaryAction: filters.narrowed
                  ? EteeloButton.secondary(
                      label: l10n.rclClearFilters,
                      icon: Icons.filter_alt_off_outlined,
                      fullWidth: false,
                      onPressed: view.clearFilters,
                    )
                  : null,
              fullWidthCard: true,
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                if (!ranking) {
                  return ClassResultsHeatmap(
                    results: results,
                    rows: rows,
                    replayKey: replay,
                    onStudent: onStudent,
                  );
                }
                final withEvolution =
                    width >= AppBreakpoints.classResultsFullMin;
                // Les colonnes fixes (place, une par étape, moyenne,
                // évolution) laissent-elles au moins la colonne élève ? Une
                // classe en étapes sur l'année peut en compter huit.
                final fixed =
                    AppDimensions.rclPlaceColumn +
                    results.colonnes.length * AppDimensions.rclScoreColumn +
                    AppDimensions.rclAverageColumn +
                    (withEvolution ? AppDimensions.rclEvolutionColumn : 0) +
                    AppDimensions.rtbChevronSize +
                    AppDimensions.spacingM * 2;
                if (width < AppBreakpoints.classResultsCardsMax ||
                    width - fixed < AppDimensions.rclStudentColumnMin) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, s) in rows.indexed)
                        Padding(
                          padding: const EdgeInsets.only(
                            bottom: AppDimensions.spacingS,
                          ),
                          child: ResultsCascade(
                            index: i,
                            replayKey: replay,
                            child: ClassResultsCard(
                              student: s,
                              columns: results.colonnes,
                              seuil: results.entete.seuil,
                              onTap: () => onStudent(s.studentId),
                            ),
                          ),
                        ),
                    ],
                  );
                }
                return ClassResultsTable(
                  results: results,
                  rows: rows,
                  sort: filters.sort,
                  withEvolution: withEvolution,
                  replayKey: replay,
                  onSort: view.sortBy,
                  onStudent: onStudent,
                );
              },
            ),
          const SizedBox(height: AppDimensions.spacingS),
          Text(
            l10n.rclListFooter,
            style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
