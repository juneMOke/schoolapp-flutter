import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_sheet_cubit.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_print_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_proclamation_cubit.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_tab_cubits.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_view_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_classrooms_refresh.dart';

/// Portée BLoC du palmarès (AGENTS.md §11) : la proclamation, l'onglet
/// ouvert, la feuille de cotes, les prix, le détail d'un élève, les
/// impressions, l'année et les classes pour les listes du bandeau. Tout se ferme avec
/// la page.
class PalmaresHomeScope extends StatefulWidget {
  final Widget child;

  const PalmaresHomeScope({super.key, required this.child});

  @override
  State<PalmaresHomeScope> createState() => _PalmaresHomeScopeState();
}

class _PalmaresHomeScopeState extends State<PalmaresHomeScope> {
  final _getIt = GetIt.instance;
  late final PalmaresProclamationCubit _proclamation = _getIt();
  late final PalmaresViewCubit _view = _getIt();
  late final PalmaresPrintCubit _print = _getIt();
  late final PalmaresGridCubit _grid = _getIt();
  late final PalmaresSheetCubit _sheet = _getIt();
  late final PalmaresBranchesCubit _branches = _getIt();
  late final PalmaresLeadersCubit _leaders = _getIt();
  late final AcademicYearContextBloc _year = _getIt<AcademicYearContextBloc>()
    ..add(const AcademicYearContextRequested());
  late final ClassroomOfflineBloc _classrooms = _getIt();

  @override
  void dispose() {
    _proclamation.close();
    _view.close();
    _print.close();
    _grid.close();
    _sheet.close();
    _branches.close();
    _leaders.close();
    _year.close();
    _classrooms.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<PalmaresProclamationCubit>.value(value: _proclamation),
      BlocProvider<PalmaresViewCubit>.value(value: _view),
      BlocProvider<PalmaresPrintCubit>.value(value: _print),
      BlocProvider<PalmaresGridCubit>.value(value: _grid),
      BlocProvider<PalmaresSheetCubit>.value(value: _sheet),
      BlocProvider<PalmaresBranchesCubit>.value(value: _branches),
      BlocProvider<PalmaresLeadersCubit>.value(value: _leaders),
      BlocProvider<AcademicYearContextBloc>.value(value: _year),
      BlocProvider<ClassroomOfflineBloc>.value(value: _classrooms),
    ],
    child: ResultsClassroomsRefresh(child: widget.child),
  );
}
