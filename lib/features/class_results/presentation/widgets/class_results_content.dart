import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_dashboard_skeletons.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results_header.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_view_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/courses/class_courses_tab.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/ranking/class_ranking_panel.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sections/class_landmarks.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sections/class_provisional_note.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_board_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sous le bandeau : pourquoi c'est provisoire, puis l'onglet choisi — ou la
/// carte « Aucun résultat pour cette classe ».
class ClassResultsContent extends StatelessWidget {
  final ClassResults results;
  final ClassResultsFilters filters;
  final int generation;
  final ValueChanged<String> onStudent;

  /// `null` : sans droit d'ouvrir la page.
  final VoidCallback? onEntry;
  final VoidCallback? onFilling;

  const ClassResultsContent({
    super.key,
    required this.results,
    required this.filters,
    required this.generation,
    required this.onStudent,
    this.onEntry,
    this.onFilling,
  });

  @override
  Widget build(BuildContext context) {
    final header = results.entete;
    if (header.vide || header.effectif == 0) return _empty(context, header);
    final view = context.read<ClassResultsViewCubit>();
    const gap = SizedBox(height: AppDimensions.rdTilePad);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (ClassProvisionalNote.shows(header)) ...[
          ClassProvisionalNote(header: header, onFilling: onFilling),
          gap,
        ],
        EtStepSwitcher(
          stepKey: filters.tab,
          forward: filters.tab == ClassResultsTab.courses,
          child: switch (filters.tab) {
            ClassResultsTab.ranking => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EtRiseIn(
                  child: ClassLandmarks(results: results, onStudent: onStudent),
                ),
                gap,
                EtRiseIn(
                  delay: AppMotion.panelStep,
                  child: ClassRankingPanel(
                    results: results,
                    filters: filters,
                    onOutcome: view.outcome,
                    onQuery: view.query,
                    onStudent: onStudent,
                    generation: generation,
                  ),
                ),
              ],
            ),
            ClassResultsTab.courses => ClassCoursesTab(
              results: results,
              onStudent: onStudent,
            ),
          },
        ),
      ],
    );
  }

  Widget _empty(BuildContext context, ClassResultsHeader header) {
    final l10n = AppLocalizations.of(context)!;
    final noStudent = header.effectif == 0;
    return EteeloEmptyResult(
      medallionIcon: Icons.groups_outlined,
      label: noStudent ? l10n.rclEmptyClassTitle : l10n.rcvEmptyTitle,
      description: noStudent
          ? l10n.rclEmptyClassMessage
          : l10n.rcvEmptyText(header.cibleLibelle),
      primaryAction: noStudent || onEntry == null
          ? null
          : EteeloButton.secondary(
              label: l10n.rclOpenEntryFull,
              icon: Icons.edit_outlined,
              fullWidth: false,
              onPressed: onEntry,
            ),
      fullWidthCard: true,
    );
  }
}

/// Les fantômes d'une classe qui charge, sous un bandeau déjà utilisable.
class ClassResultsLoading extends StatelessWidget {
  const ClassResultsLoading({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      EteeloKpiBandSkeleton(count: 3),
      SizedBox(height: AppDimensions.rdTilePad),
      ResultsBoardCard(child: EteeloBarRowsSkeleton(rows: 5)),
    ],
  );
}
