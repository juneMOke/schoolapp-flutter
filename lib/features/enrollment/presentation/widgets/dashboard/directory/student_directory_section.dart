import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/dialogs/eteelo_adaptive_dialog.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_constants.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.md,
            runSpacing: AppSpacing.sm,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.dirTitle, style: AppTypography.titleSmall),
                  if (page != null)
                    Text(
                      l10n.dirSubtitle(
                        page.counts.total,
                        page.academicYearName ?? '',
                      ),
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                ],
              ),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  EteeloButton.secondary(
                    label: l10n.dirExportPdf,
                    icon: Icons.picture_as_pdf_outlined,
                    fullWidth: false,
                    onPressed: (page?.totalElements ?? 0) == 0
                        ? null
                        : () => _export(CashReportFormat.pdf),
                  ),
                  EteeloButton.secondary(
                    label: l10n.dirExportExcel,
                    icon: Icons.table_chart_outlined,
                    fullWidth: false,
                    onPressed: (page?.totalElements ?? 0) == 0
                        ? null
                        : () => _export(CashReportFormat.xlsx),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < AppBreakpoints.dataTableCardsMax;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final row in page.rows)
              StudentDirectoryRowTile(row: row, compact: compact),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.dirPageRange(from, to, page.totalElements),
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.dirPrevious,
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: page.page > 0
                      ? () => cubit.goToPage(page.page - 1)
                      : null,
                ),
                IconButton(
                  tooltip: l10n.dirNext,
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: page.page + 1 < page.totalPages
                      ? () => cubit.goToPage(page.page + 1)
                      : null,
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
