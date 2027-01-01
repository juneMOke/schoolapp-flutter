import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_closure_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_filling_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_tab_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_closing_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/school_leaders_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_classrooms_refresh.dart';

/// Portée BLoC du tableau de bord Résultats (AGENTS.md §11) : la page, la
/// clôture, le palmarès (par classe et de l'école), l'année et les classes
/// pour les listes de périmètre. Tout se ferme avec la page.
class ResultsDashboardFeatureScope extends StatefulWidget {
  final Widget child;

  const ResultsDashboardFeatureScope({super.key, required this.child});

  @override
  State<ResultsDashboardFeatureScope> createState() =>
      _ResultsDashboardFeatureScopeState();
}

class _ResultsDashboardFeatureScopeState
    extends State<ResultsDashboardFeatureScope> {
  final _getIt = GetIt.instance;
  late final ResultsDashboardCubit _dashboard = _getIt();
  late final ResultsTabCubit _tab = _getIt();
  late final ResultsFillingCubit _filling = _getIt();
  late final ResultsClosureCubit _closure = _getIt();
  late final SchoolClosingCubit _closing = _getIt();
  late final SchoolLeadersCubit _leaders = _getIt();
  late final AcademicYearContextBloc _year = _getIt<AcademicYearContextBloc>()
    ..add(const AcademicYearContextRequested());
  late final ClassroomOfflineBloc _classrooms = _getIt();

  @override
  void dispose() {
    _dashboard.close();
    _tab.close();
    _filling.close();
    _closure.close();
    _closing.close();
    _leaders.close();
    _year.close();
    _classrooms.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<ResultsDashboardCubit>.value(value: _dashboard),
      BlocProvider<ResultsTabCubit>.value(value: _tab),
      BlocProvider<ResultsFillingCubit>.value(value: _filling),
      BlocProvider<ResultsClosureCubit>.value(value: _closure),
      BlocProvider<SchoolClosingCubit>.value(value: _closing),
      BlocProvider<SchoolLeadersCubit>.value(value: _leaders),
      BlocProvider<AcademicYearContextBloc>.value(value: _year),
      BlocProvider<ClassroomOfflineBloc>.value(value: _classrooms),
    ],
    child: ResultsClassroomsRefresh(child: widget.child),
  );
}
