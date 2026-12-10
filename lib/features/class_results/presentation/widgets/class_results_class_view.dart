import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/eteelo_entrance.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/class_results/domain/entities/class_results.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_view_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/header/class_results_band.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/list/class_results_students_panel.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sections/class_results_distribution.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sections/class_results_figures.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/sections/class_results_landmarks_panel.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_offline_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La classe chargée : note hors ligne, bandeau, puis la synthèse, la
/// répartition et les repères, et les élèves — ou l'état vide.
class ClassResultsClassView extends StatelessWidget {
  final ClassResults results;
  final ClassResultsFilters filters;
  final ClassResultsViewCubit view;
  final int generation;
  final List<Widget> scopePickers;
  final Widget finder;
  final Widget actions;
  final ValueChanged<String> onCible;
  final ValueChanged<String> onStudent;
  final VoidCallback? onOpenEntry;

  const ClassResultsClassView({
    super.key,
    required this.results,
    required this.filters,
    required this.view,
    required this.generation,
    required this.scopePickers,
    required this.finder,
    required this.actions,
    required this.onCible,
    required this.onStudent,
    this.onOpenEntry,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final header = results.entete;
    const gap = SizedBox(height: AppDimensions.spacingM);
    Widget? empty;
    if (header.effectif == 0) {
      empty = EteeloEmptyResult(
        medallionIcon: Icons.groups_outlined,
        label: l10n.rclEmptyClassTitle,
        description: l10n.rclEmptyClassMessage,
        fullWidthCard: true,
      );
    } else if (header.vide) {
      empty = EteeloEmptyResult(
        medallionIcon: Icons.percent,
        label: l10n.rclNoNotesTitle,
        description: l10n.rclNoNotesMessage(header.cibleLibelle, header.classe),
        primaryAction: onOpenEntry == null
            ? null
            : EteeloButton.secondary(
                label: l10n.rclOpenEntryFull,
                icon: Icons.edit_outlined,
                fullWidth: false,
                onPressed: onOpenEntry,
              ),
        fullWidthCard: true,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (results.cachedAt != null) ...[
          ResultsOfflineNote(at: results.cachedAt!),
          gap,
        ],
        EteeloEntrance(
          index: 0,
          child: ClassResultsBand(
            results: results,
            scopePickers: scopePickers,
            finder: finder,
            actions: actions,
            onCible: onCible,
            onOpenEntry: onOpenEntry,
          ),
        ),
        gap,
        // La génération change à chaque réponse : les entrées rejouent.
        KeyedSubtree(
          key: ValueKey(generation),
          child:
              empty ??
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  EteeloEntrance(
                    index: 1,
                    child: ClassResultsFigures(header: header),
                  ),
                  gap,
                  EteeloEntrance(
                    index: 2,
                    child: _Panels(
                      results: results,
                      onBucket: (b) => view.bucket(b.tranche),
                      onStudent: onStudent,
                      onCourses: () => view.tab(ClassResultsTab.courses),
                    ),
                  ),
                  gap,
                  EteeloEntrance(
                    index: 3,
                    child: ClassResultsStudentsPanel(
                      results: results,
                      filters: filters,
                      view: view,
                      replayKey: generation,
                      onStudent: onStudent,
                    ),
                  ),
                ],
              ),
        ),
      ],
    );
  }
}

/// Répartition et Repères : côte à côte dès 1100, l'un sous l'autre avant.
class _Panels extends StatelessWidget {
  final ClassResults results;
  final ValueChanged<ResultsBucket> onBucket;
  final ValueChanged<String> onStudent;
  final VoidCallback onCourses;

  const _Panels({
    required this.results,
    required this.onBucket,
    required this.onStudent,
    required this.onCourses,
  });

  @override
  Widget build(BuildContext context) {
    final distribution = ClassResultsDistribution(
      buckets: results.repartition,
      seuil: results.entete.seuil,
      onPick: onBucket,
    );
    final landmarks = ClassResultsLandmarksPanel(
      results: results,
      onStudent: onStudent,
      onCourses: onCourses,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= AppBreakpoints.classResultsFullMin) {
          // Alignés en haut : IntrinsicHeight ne traverse pas les
          // LayoutBuilder des panneaux.
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: distribution),
              const SizedBox(width: AppDimensions.spacingM),
              Expanded(child: landmarks),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            distribution,
            const SizedBox(height: AppDimensions.spacingM),
            landmarks,
          ],
        );
      },
    );
  }
}
