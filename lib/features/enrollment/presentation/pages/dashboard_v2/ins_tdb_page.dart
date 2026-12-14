import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_dashboard_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/ins_tdb_export.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_overview_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/directory/student_directory_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_rhythm_cubit.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/enrollment_list_filters.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_address.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_points.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_list_launch.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/ins_tdb_overview_tab.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/students/ins_tdb_students_tab.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/banner/ins_tdb_banner.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/banner/ins_tdb_head.dart';

/// Inscriptions ▸ Tableau de bord (v2). L'onglet et la période vivent dans
/// l'adresse (Q2) ; F5, Ctrl+R ou la page tirée relisent tout en les gardant
/// (I11). Changer de période ne relit que le rythme (A3).
class InsTdbPage extends StatefulWidget {
  const InsTdbPage({super.key});

  @override
  State<InsTdbPage> createState() => _InsTdbPageState();
}

class _InsTdbPageState extends State<InsTdbPage> {
  InsTdbAddress? _address;

  InsTdbAddress get address => _address ?? const InsTdbAddress();

  String? _year(BuildContext context) =>
      context.read<AcademicYearContextBloc>().state.context?.academicYear.id;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_address != null) return;
    final router = LocationQuery.ownedBy(context);
    _address = router == null
        ? const InsTdbAddress()
        : InsTdbAddress.fromParams({
            for (final key in InsTdbAddress.keys)
              key: LocationQuery.read(router, key),
          });
    _load();
  }

  /// Relit la vue d'ensemble et le rythme ; sans année connue, rien ne part
  /// (l'écouteur de l'année relancera).
  Future<void> _load({bool force = false}) async {
    final year = _year(context);
    if (year == null) return;
    final directory = context.read<StudentDirectoryCubit>();
    await Future.wait([
      if (force && directory.state.status != StudentDirectoryStatus.initial)
        directory.retry(),
      context.read<EnrollmentOverviewCubit>().load(year),
      context.read<EnrollmentRhythmCubit>().select(
        address.period,
        force: force,
      ),
    ]);
  }

  void _apply(InsTdbAddress next) {
    if (next == address) return;
    final periodChanged = next.period != address.period;
    setState(() => _address = next);
    if (periodChanged) {
      context.read<EnrollmentRhythmCubit>().select(next.period);
    }
  }

  void _showView(InsTdbView view) => _apply(address.copyWith(view: view));

  /// L'effectif par classe entier, composé par le serveur (§7).
  void _exportClasses(CashReportFormat format) {
    final l10n = AppLocalizations.of(context)!;
    final repository = getIt<EnrollmentDashboardRepository>();
    openInsTdbExport(
      context,
      title: l10n.insTdbClassesTitle,
      reference: l10n.insTdbClassesExportRef,
      format: format,
      loader: repository.classesExport,
    );
  }

  /// Un point « À traiter » (I2) : l'onglet Élèves filtré, l'onglet
  /// Réinscription, ou Première inscription ▸ Brouillons à terminer.
  void _open(InsTdbTarget target) {
    switch (target) {
      case InsTdbStudentsTarget(:final filter):
        _apply(address.copyWith(view: InsTdbView.students, students: filter));
      case InsTdbReenrollmentTarget():
        _showView(InsTdbView.reenrollment);
      case InsTdbDraftsTarget():
        EnrollmentListLaunch.maybe?.requestDossier(DossierFilter.drafts);
        context.read<NavigationBloc>().add(
          SubMenuItemSelected(
            menuId: MenuConstants.inscriptionsMenuId,
            subMenuId: MenuConstants.preInscriptionsId,
            title: AppLocalizations.of(context)!.subMenuPreRegistrations,
          ),
        );
    }
  }

  /// E · liste nominative, sur les filtres de l'adresse.
  Widget _students(bool narrow) =>
      BlocBuilder<EnrollmentOverviewCubit, EnrollmentOverviewState>(
        buildWhen: (p, c) => p.overview != c.overview,
        builder: (context, state) {
          final overview = state.overview;
          return InsTdbStudentsTab(
            filter: address.students,
            arrears: overview?.arrearsAvailable,
            total: overview?.headcount.total,
            classes: [
              for (final cycle in overview?.classes.cycles ?? const [])
                for (final c in cycle.classes)
                  (id: c.classroomId, name: c.name),
            ],
            compact: narrow,
            onFilter: (filter) => _apply(address.copyWith(students: filter)),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    return BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
      listenWhen: (p, c) =>
          p.context?.academicYear.id != c.context?.academicYear.id,
      listener: (context, _) => _load(force: true),
      child: LocationParamsSync(
        current: address.toParams(),
        onLocation: (values) => _apply(InsTdbAddress.fromParams(values)),
        child: PageRefreshScope(
          onRefresh: () => _load(force: true),
          child: AppPageBackground(
            width: PageContentWidth.wide,
            scrollable: true,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final layout = InsTdbBannerLayout.of(
                  receivedWidth: constraints.maxWidth,
                  windowHeight: MediaQuery.sizeOf(context).height,
                );
                final narrow =
                    constraints.maxWidth < AppBreakpoints.detailCompactMax;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    InsTdbHead(
                      layout: layout,
                      narrow: narrow,
                      view: address.view,
                      onView: _showView,
                      onRetry: () => _load(force: true),
                    ),
                    const SizedBox(height: AppSpacing.sectionGap),
                    // L'onglet Réinscription arrive avec son lot (L9).
                    if (address.view == InsTdbView.students) _students(narrow),
                    if (address.view == InsTdbView.overview)
                      InsTdbOverviewTab(
                        compact: narrow,
                        onOpen: _open,
                        onExportClasses: _exportClasses,
                        onPeriod: (period) =>
                            _apply(address.copyWith(period: period)),
                        onRetryRhythm: () => context
                            .read<EnrollmentRhythmCubit>()
                            .select(address.period, force: true),
                        yearStart: context
                            .read<AcademicYearContextBloc>()
                            .state
                            .context
                            ?.academicYear
                            .startDate,
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
