import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/palmares/presentation/helpers/palmares_page_address.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/core/widgets/eteelo_page_header.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_dashboard.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_question.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_students.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_closure_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_view_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/pages/results_dashboard_feature_scope.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/palmares/results_palmares_view.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_content.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_location.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_skeleton.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/states/results_dashboard_error_state.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/students/results_students_dialog.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_refresh_scope.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Résultats ▸ Tableau de bord — **où en sont les élèves, et que reste-t-il
/// à faire pour clore la période ?** Tous les chiffres viennent du serveur
/// (règle 14), sur la question de l'adresse (cible, périmètre).
class ResultsDashboardPage extends StatelessWidget {
  const ResultsDashboardPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const ResultsDashboardFeatureScope(child: ResultsDashboardView());
}

/// La vue, sous des blocs fournis par l'appelant (la page, ou un test).
class ResultsDashboardView extends StatefulWidget {
  const ResultsDashboardView({super.key});

  @override
  State<ResultsDashboardView> createState() => _ResultsDashboardViewState();
}

class _ResultsDashboardViewState extends State<ResultsDashboardView> {
  final _closureKey = GlobalKey();
  bool _asked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_asked) return;
    _asked = true;
    _onYear(context, context.read<AcademicYearContextBloc>().state);
  }

  /// L'année connue : les classes pour les listes, puis la question de
  /// l'adresse (un F5 la retrouve).
  void _onYear(BuildContext context, AcademicYearContextState state) {
    final year = state.context?.academicYear.id;
    if (year == null) return;
    context.read<ClassroomOfflineBloc>().add(
      OfflineClassroomsRequested(academicYearId: year),
    );
    unawaited(
      ResultsDashboardLocation.ask(
        context,
        ResultsDashboardLocation.opening(context),
      ),
    );
  }

  /// « 15 avr. 2027 » ; la chaîne du serveur telle quelle si elle ne se lit
  /// pas comme une date.
  static String _today(BuildContext context, String? raw) {
    if (raw == null) return '—';
    final day = DateTime.tryParse(raw);
    return day == null ? raw : ResultsFormat.day(context, day);
  }

  void _ask(ResultsQuestion question) {
    final year = context.read<ResultsDashboardCubit>().state.academicYearId;
    if (year == null) return;
    unawaited(context.read<ResultsDashboardCubit>().load(year, question));
  }

  Future<void> _refresh() async {
    final cubit = context.read<ResultsDashboardCubit>();
    await Future.wait([
      cubit.retry(),
      context.read<ResultsClosureCubit>().refresh(),
    ]);
  }

  /// « Palmarès » (I12) : la page Palmarès, sur le même périmètre et la
  /// même période.
  void _openPalmares(ResultsDashboard dashboard) {
    final params = PalmaresPageAddress(
      question: dashboard.entete.question,
    ).toParams();
    context.go(
      Uri(
        path: AppRoutesNames.homeSubMenuPath(MenuConstants.resultatsPalmaresId),
        queryParameters: {
          for (final e in params.entries)
            if (e.value != null) e.key: e.value,
        },
      ).toString(),
    );
  }

  void _goToClosure() {
    final target = _closureKey.currentContext;
    if (target == null) return;
    final motion = !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);
    unawaited(
      Scrollable.ensureVisible(
        target,
        duration: motion ? AppMotion.layout : Duration.zero,
        curve: AppMotion.outCurve,
      ),
    );
  }

  void _students(
    ResultsDashboard dashboard,
    ResultsStudentFilter filter,
    String title,
  ) {
    final year = context.read<ResultsDashboardCubit>().state.academicYearId;
    if (year == null) return;
    unawaited(
      ResultsStudentsDialog.show(
        context,
        academicYearId: year,
        question: dashboard.entete.question,
        filter: filter,
        eyebrow: dashboard.entete.cibleLibelle,
        title: title,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
      listenWhen: (p, c) =>
          p.context?.academicYear.id != c.context?.academicYear.id,
      listener: _onYear,
      child: ResultsDashboardLocation(
        child: TreasuryRefreshScope(
          onRefresh: _refresh,
          child: AppPageBackground(
            width: PageContentWidth.wide,
            scrollable: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BlocBuilder<ResultsDashboardCubit, ResultsDashboardState>(
                  buildWhen: (p, c) =>
                      p.dashboard?.entete != c.dashboard?.entete,
                  builder: (context, state) {
                    final header = state.dashboard?.entete;
                    return EteeloPageHeader(
                      eyebrow: l10n.menuResultats,
                      title: l10n.subMenuDashboard,
                      subtitle: header == null
                          ? l10n.rtbPageSubtitleNoYear
                          : l10n.rtbPageSubtitle(
                              header.anneeScolaire,
                              _today(context, header.aujourdhui),
                              header.seuil,
                            ),
                    );
                  },
                ),
                const SizedBox(height: AppDimensions.spacingL),
                _body(context, l10n),
                const SizedBox(height: AppDimensions.spacingXL),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, AppLocalizations l10n) {
    return BlocBuilder<ClassroomOfflineBloc, ClassroomOfflineState>(
      buildWhen: (p, c) => p.classrooms != c.classrooms,
      builder: (context, rooms) {
        final year = context.watch<AcademicYearContextBloc>().state.context;
        final catalog = ResultsScopeCatalog.of(year, rooms.classrooms);
        return BlocBuilder<ResultsViewCubit, ResultsViewState>(
          buildWhen: (p, c) => p.palmares != c.palmares,
          builder: (context, view) =>
              BlocBuilder<ResultsDashboardCubit, ResultsDashboardState>(
                builder: (context, state) {
                  final dashboard = state.dashboard;
                  if (dashboard == null) {
                    if (state.status == ResultsDashboardStatus.failure) {
                      return ResultsDashboardErrorState(
                        failure: state.failure!,
                        onRetry: context.read<ResultsDashboardCubit>().retry,
                      );
                    }
                    return const ResultsDashboardSkeleton();
                  }
                  if (view.palmares) {
                    return ResultsPalmaresView(
                      academicYearId: state.academicYearId!,
                      dashboard: dashboard,
                      catalog: catalog,
                    );
                  }
                  return ResultsDashboardContent(
                    state: state,
                    dashboard: dashboard,
                    catalog: catalog,
                    closureKey: _closureKey,
                    onAsk: _ask,
                    onPalmares: () => _openPalmares(dashboard),
                    onGoToClosure: _goToClosure,
                    onStudents: (filter, title) =>
                        _students(dashboard, filter, title),
                  );
                },
              ),
        );
      },
    );
  }
}
