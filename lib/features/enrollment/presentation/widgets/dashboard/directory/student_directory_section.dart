import 'package:school_app_flutter/core/components/cards/eteelo_stats_card.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_dashboard_tones.dart';
import 'package:school_app_flutter/core/components/buttons/eteelo_export_button.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/directory/student_directory_footer.dart';
import 'dart:async';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/enrollment_navigation_helper.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/domain/usecases/offline/get_offline_classrooms_usecase.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_directory_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/directory/student_directory_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/directory/student_directory_error_state.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/directory/student_directory_filters.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard/directory/student_directory_row.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/reports/cash_report_viewer.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Liste nominative du tableau de bord (R29, TDB-02) : recherche, cinq
/// filtres, 8 lignes par page, exports PDF et Excel composés par le serveur
/// sur la liste filtrée (règle 14). Suit la fenêtre de temps de la page.
class StudentDirectorySection extends StatefulWidget {
  const StudentDirectorySection({super.key});

  @override
  State<StudentDirectorySection> createState() =>
      _StudentDirectorySectionState();
}

class _StudentDirectorySectionState extends State<StudentDirectorySection> {
  final _search = TextEditingController();
  Timer? _debounce;
  List<DirectoryClassroomOption> _classrooms = const [];

  @override
  void initState() {
    super.initState();
    _loadClassrooms();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadClassrooms() async {
    final yearId = context
        .read<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .id;
    if (yearId == null) return;
    final result = await getIt<GetOfflineClassroomsUseCase>()(
      academicYearId: yearId,
    );
    if (!mounted) return;
    result.fold((_) {}, (list) {
      final sorted = [for (final c in list) (id: c.id, name: c.name)]
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      setState(() => _classrooms = sorted);
    });
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(AppConstants.enrollmentDirectorySearchDebounce, () {
      if (!mounted) return;
      context.read<StudentDirectoryCubit>().refine((q) => q.copyWith(q: value));
    });
  }

  Future<void> _export(CashReportFormat format) {
    final l10n = AppLocalizations.of(context)!;
    final query = context.read<StudentDirectoryCubit>().state.query;
    return showEteeloAdaptiveDialog<void>(
      context: context,
      builder: (_) => CashReportViewer(
        reportId: l10n.dirExportTitle,
        title: l10n.dirExportTitle,
        initialFormat: format,
        errorBuilder: (failure, retry) =>
            StudentDirectoryErrorState(failure: failure, onRetry: retry),
        loader: (f) => getIt<EnrollmentDirectoryRepository>().export(query, f),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<StudentDirectoryCubit>().state;
    if (state.status == StudentDirectoryStatus.initial) {
      return const SizedBox.shrink();
    }
    final page = state.page;
    final exportable = (page?.totalElements ?? 0) > 0;
    return EteeloStatsCard(
      title: l10n.dirTitle,
      subtitle: page == null
          ? null
          : l10n.dirSubtitle(page.counts.total, page.academicYearName ?? ''),
      icon: Icons.format_list_bulleted_rounded,
      tone: EnrollmentDashboardTones.sectionTint('jour'),
      toneStrength: EnrollmentDashboardTones.sectionStrength('jour'),
      actionsBeside: true,
      actions: [
        EteeloExportButton.pdf(
          onPressed: exportable ? () => _export(CashReportFormat.pdf) : null,
        ),
        EteeloExportButton.excel(
          onPressed: exportable ? () => _export(CashReportFormat.xlsx) : null,
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EteeloTextInput(
            controller: _search,
            label: l10n.dirSearchLabel,
            placeholder: l10n.dirSearchHint,
            onChanged: _onSearchChanged,
          ),
          const SizedBox(height: AppSpacing.sm),
          StudentDirectoryFilters(
            classrooms: _classrooms,
            arrearsServed: page?.arrearsServed ?? false,
          ),
          const SizedBox(height: AppSpacing.md),
          _body(context, l10n, state),
        ],
      ),
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    StudentDirectoryState state,
  ) {
    final cubit = context.read<StudentDirectoryCubit>();
    switch (state.status) {
      case StudentDirectoryStatus.loading when state.page == null:
      case StudentDirectoryStatus.initial:
        return const EteeloListSkeleton(rowCount: 8);
      case StudentDirectoryStatus.failure:
        return StudentDirectoryErrorState(
          failure: state.failure,
          onRetry: cubit.retry,
        );
      default:
    }
    final page = state.page!;
    if (page.rows.isEmpty) {
      return EteeloEmptyResult(
        label: l10n.dirEmpty,
        primaryAction: EteeloButton.secondary(
          label: l10n.dirReset,
          fullWidth: false,
          onPressed: () {
            _search.clear();
            cubit.load(StudentDirectoryQuery(window: state.query.window));
          },
        ),
      );
    }
    final from = page.page * state.query.size + 1;
    final to = from + page.rows.length - 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StudentDirectoryTable(
          rows: page.rows,
          onOpen: (row) => EnrollmentNavigationHelper.openStudentFile(
            context,
            enrollmentId: row.enrollmentId!,
            studentId: row.studentId,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        StudentDirectoryFooter(
          range: l10n.dirPageRange(from, to, page.totalElements),
          currentPage: page.page + 1,
          totalPages: page.totalPages,
          onPageSelected: (p) => cubit.goToPage(p - 1),
          exportNote: page.arrearsServed
              ? l10n.dirExportNoteWithArrears
              : l10n.dirExportNote,
        ),
      ],
    );
  }
}
