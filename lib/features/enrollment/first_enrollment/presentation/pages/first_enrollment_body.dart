import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_sticky.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_state.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_rights.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_selection_cubit.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_highlight.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_row_actions.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_table.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/header/first_enrollment_header.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/lists/first_enrollment_lists.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/results/first_enrollment_results_area.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/results/first_enrollment_results_head.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/search/first_enrollment_search_card.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/search/first_enrollment_search_fields.dart';

/// A → B → C → D → E, dans cet ordre à tous les formats (§4.1), mesurés sur
/// la largeur reçue par la page : recherche dépliée dès 820, colonne Listes
/// dès 976 (Q7), cartes sous 600.
class FirstEnrollmentBody extends StatelessWidget {
  final FirstEnrollmentRights rights;
  final FeSearchControllers controllers;
  final ValueChanged<FirstEnrollmentQuery> onQuery;
  final VoidCallback? onNewEnrollment;

  /// « Inscrire cet élève » : l'assistant pré-rempli (A10).
  final VoidCallback? onEnrollThis;
  final FeRowCallbacks callbacks;
  final FirstEnrollmentHighlight highlight;
  final DateTime today;

  /// Excel ou PDF de la liste ; `null` hors ligne (grisés, avec [exportHint]).
  final ValueChanged<CashReportFormat>? onExport;
  final String? exportHint;

  const FirstEnrollmentBody({
    super.key,
    required this.rights,
    required this.controllers,
    required this.onQuery,
    required this.onNewEnrollment,
    required this.onEnrollThis,
    required this.callbacks,
    required this.highlight,
    required this.today,
    this.onExport,
    this.exportHint,
  });

  /// La sélection vue du tableau (R10) ; rien à cocher sans geste permis.
  FeCheck? _check(BuildContext context, List<FirstEnrollmentRow> page) {
    if (!rights.canPrint && !rights.canSuspend) return null;
    final selection = context.watch<FirstEnrollmentSelectionCubit>();
    final selectable = page.where((r) => r.isSelectable).toList();
    final chosen = selectable.where(selection.has).length;
    return FeCheck(
      isSelected: selection.has,
      onToggle: selection.toggle,
      pageState: chosen == 0
          ? false
          : chosen == selectable.length
          ? true
          : null,
      pageEnabled: selectable.isNotEmpty,
      onTogglePage: () => selection.togglePage(page),
    );
  }

  @override
  Widget build(BuildContext context) {
    final groups = context.select<AcademicYearContextBloc, List>(
      (b) => b.state.context?.schoolLevelGroups ?? const [],
    );
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth;
        final unfolded = width >= AppBreakpoints.searchUnfoldMin;
        final side = width >= AppBreakpoints.sideBySideMin;
        return BlocBuilder<FirstEnrollmentListCubit, FirstEnrollmentListState>(
          builder: (context, state) {
            final query = state.query;
            final counts = state.view?.counts;
            final choice = FeListChoice(query.list, query.missing);
            // La carte collée cède la place à la barre de sélection.
            final selecting = context
                .select<FirstEnrollmentSelectionCubit, bool>(
                  (c) => c.state.isNotEmpty,
                );
            void choose(FeListChoice c) =>
                onQuery(query.copyWith(list: c.list, missing: c.missing));
            final results = Container(
              decoration: ResultsPanel.decoration(),
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!side) ...[
                    FirstEnrollmentListSelect(
                      counts: counts,
                      selected: choice,
                      onChoice: choose,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  FirstEnrollmentResultsHead(
                    query: query,
                    view: state.view,
                    wide: unfolded,
                    listsBeside: side,
                    seesFees: rights.seesFees,
                    onQuery: onQuery,
                    onExcel: onExport == null
                        ? null
                        : () => onExport!(CashReportFormat.xlsx),
                    onPdf: onExport == null
                        ? null
                        : () => onExport!(CashReportFormat.pdf),
                    exportHint: exportHint,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ListenableBuilder(
                    listenable: highlight,
                    builder: (context, _) => FirstEnrollmentResultsArea(
                      state: state,
                      pageWidth: width,
                      seesFees: rights.seesFees,
                      today: today,
                      check: (page) => _check(context, page),
                      callbacks: callbacks,
                      lit: highlight.ids,
                      onQuery: onQuery,
                      onNewEnrollment: onNewEnrollment,
                      onEnrollThis: onEnrollThis,
                    ),
                  ),
                ],
              ),
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FirstEnrollmentHeader(
                  width: width,
                  onNewEnrollment: onNewEnrollment,
                ),
                const SizedBox(height: AppSpacing.sectionGap),
                FirstEnrollmentSearchCard(
                  query: query,
                  groups: groups.cast(),
                  counts: counts,
                  foldable: !unfolded,
                  controllers: controllers,
                  onQuery: onQuery,
                ),
                const SizedBox(height: AppSpacing.sectionGap),
                if (side)
                  // La carte « Listes » reste en haut au défilement, sans
                  // quitter la hauteur des résultats.
                  ResultsStickyFrame(
                    // Sous la barre de sélection quand elle est là.
                    top: selecting
                        ? AppDimensions.feSelectionBarClearance
                        : AppSpacing.md,
                    sticky: SizedBox(
                      width: AppDimensions.filterNavWidth,
                      child: FirstEnrollmentListsNav(
                        counts: counts,
                        selected: choice,
                        onChoice: choose,
                      ),
                    ),
                    builder: (context, slot) => Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        slot,
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: results),
                      ],
                    ),
                  )
                else
                  results,
              ],
            );
          },
        );
      },
    );
  }
}
