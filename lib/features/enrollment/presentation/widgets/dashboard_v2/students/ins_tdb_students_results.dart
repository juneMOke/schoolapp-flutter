import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_table_footer.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/directory/student_directory_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/enrollment_dashboard_error_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/students/ins_tdb_students_table.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Lignes fantômes, erreur, « Aucun élève ne correspond… », ou le
/// tableau et sa pagination (« 1–12 sur 468 élèves »).
class InsTdbStudentsResults extends StatelessWidget {
  final StudentDirectoryState state;
  final String? lit;
  final Object? litTrigger;
  final ValueChanged<StudentDirectoryRow> onOpen;
  final ValueChanged<int> onPage;
  final VoidCallback onRetry;
  final VoidCallback? onClear;

  const InsTdbStudentsResults({
    super.key,
    required this.state,
    required this.onOpen,
    required this.onPage,
    required this.onRetry,
    this.onClear,
    this.lit,
    this.litTrigger,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final page = state.page;
    if (state.status == StudentDirectoryStatus.failure) {
      return EnrollmentDashboardErrorState(
        failure: state.failure!,
        onRetry: onRetry,
      );
    }
    if (page == null || state.status == StudentDirectoryStatus.initial) {
      return EteeloListSkeleton(rowCount: state.query.size);
    }
    if (page.rows.isEmpty) {
      final clear = onClear;
      return EteeloEmptyResult(
        label: l10n.insTdbStudentsEmpty,
        primaryAction: clear == null
            ? null
            : EteeloButton.secondary(
                label: l10n.insTdbClearAll,
                fullWidth: false,
                onPressed: clear,
              ),
      );
    }
    final from = page.page * state.query.size + 1;
    final to = from + page.rows.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InsTdbStudentsTable(
          rows: page.rows,
          onOpen: onOpen,
          lit: lit,
          litTrigger: litTrigger,
        ),
        const SizedBox(height: AppSpacing.md),
        EteeloTableFooter(
          range: l10n.insTdbStudentsRange(from, to, page.totalElements),
          currentPage: page.page + 1,
          totalPages: page.totalPages,
          enabled: state.status != StudentDirectoryStatus.loading,
          onPageSelected: (p) => onPage(p - 1),
        ),
      ],
    );
  }
}
