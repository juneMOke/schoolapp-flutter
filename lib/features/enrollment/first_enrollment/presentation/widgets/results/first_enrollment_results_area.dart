import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/states/treasury_error_action.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_page_numbers.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_row.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/bloc/first_enrollment_list_state.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_highlight.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/by_level/first_enrollment_level_groups.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/results/fe_page_size_picker.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/results/first_enrollment_results_states.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_cards.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_row_actions.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/widgets/rows/first_enrollment_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Bloc E et ses états (§5) : lignes fantômes au premier chargement, « Aucun
/// élève inscrit », « Aucun élève ne correspond », puis le tableau (ou les
/// cartes sous 600) et sa pagination, ou les groupes Par classe. La liste se
/// lit sur la tablette : ni réseau, ni 401/403/500 ici (contrat §1).
class FirstEnrollmentResultsArea extends StatelessWidget {
  final FirstEnrollmentListState state;
  final double pageWidth;
  final DateTime today;
  final FeCheck? Function(List<FirstEnrollmentRow> page)? check;
  final FeRowCallbacks callbacks;
  final FirstEnrollmentHighlight? highlight;
  final ValueChanged<FirstEnrollmentQuery> onQuery;
  final VoidCallback? onNewEnrollment;
  final VoidCallback? onEnrollThis;

  const FirstEnrollmentResultsArea({
    super.key,
    required this.state,
    required this.pageWidth,
    required this.today,
    required this.check,
    required this.callbacks,
    this.highlight,
    required this.onQuery,
    required this.onNewEnrollment,
    required this.onEnrollThis,
  });

  @override
  Widget build(BuildContext context) {
    final view = state.view;
    final query = state.query;
    // La base locale n'a pas pu être lue (règle 10) : rien à montrer,
    // « Réessayer » relit.
    if (view == null && state.status == FirstEnrollmentLoadStatus.failure) {
      final l10n = AppLocalizations.of(context)!;
      return EteeloErrorResult(
        type: EteeloErrorType.unknown,
        title: l10n.feReadFailedTitle,
        message: l10n.feReadFailed,
        primaryAction: treasuryErrorAction(
          context,
          EteeloErrorType.unknown,
          onRetry: () => context.read<FirstEnrollmentListCubit>().refresh(),
          prominent: true,
        ),
      );
    }
    if (view == null || state.isFirstLoad) {
      return const FirstEnrollmentLoading();
    }
    if (view.counts.of(FirstEnrollmentList.all) == 0 && !query.hasCriteria) {
      return FirstEnrollmentEmpty(onNewEnrollment: onNewEnrollment);
    }
    if (view.matchCount == 0) {
      return FirstEnrollmentNoMatch(
        query: query,
        onQuery: onQuery,
        onEnrollThis: onEnrollThis,
      );
    }
    if (query.view == FirstEnrollmentView.byLevel) {
      return FirstEnrollmentLevelGroups(
        key: ValueKey(query),
        replayKey: query,
        groups: view.levelGroups,
        body: (group) => _rows(group.rows),
      );
    }
    final l10n = AppLocalizations.of(context)!;
    final from = view.page * query.pageSize + 1;
    final to = from + view.pageRows.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _rows(view.pageRows),
        const SizedBox(height: AppSpacing.md),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          runSpacing: AppSpacing.sm,
          children: [
            Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.fePageRange(
                    formatCount(from),
                    formatCount(to),
                    l10n.feStudents(view.matchCount),
                  ),
                  style: AppTextStyles.caption,
                ),
                FePageSizePicker(
                  value: query.pageSize,
                  onChanged: (n) => onQuery(query.copyWith(pageSize: n)),
                ),
              ],
            ),
            if (view.pageCount > 1)
              EteeloPageNumbers(
                currentPage: view.page + 1,
                totalPages: view.pageCount,
                onPageSelected: (p) => onQuery(query.copyWith(page: p - 1)),
              ),
          ],
        ),
      ],
    );
  }

  Widget _rows(List<FirstEnrollmentRow> rows) {
    final check = this.check?.call(rows);
    if (pageWidth < AppBreakpoints.dataTableCardsMax) {
      return FirstEnrollmentCards(
        rows: rows,
        today: today,
        check: check,
        callbacks: callbacks,
        highlight: highlight,
        replayKey: state.query,
      );
    }
    return FirstEnrollmentTable(
      rows: rows,
      compact: pageWidth < AppBreakpoints.sideBySideMin,
      today: today,
      check: check,
      callbacks: callbacks,
      highlight: highlight,
      replayKey: state.query,
    );
  }
}
