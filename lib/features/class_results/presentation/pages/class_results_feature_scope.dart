import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_documents_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_sheet_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_view_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/student_finder_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_classrooms_refresh.dart';

/// Portée BLoC de Résultats par classe (AGENTS.md §11) : la classe, la vue,
/// la fiche, les documents, la recherche dans l'école, l'année et les
/// classes pour les listes. Tout se ferme avec la page.
class ClassResultsFeatureScope extends StatefulWidget {
  final Widget child;

  const ClassResultsFeatureScope({super.key, required this.child});

  @override
  State<ClassResultsFeatureScope> createState() =>
      _ClassResultsFeatureScopeState();
}

class _ClassResultsFeatureScopeState extends State<ClassResultsFeatureScope> {
  final _getIt = GetIt.instance;
  late final ClassResultsCubit _results = _getIt();
  late final ClassResultsViewCubit _view = _getIt();
  late final ClassResultsSheetCubit _sheet = _getIt();
  late final ClassResultsDocumentsCubit _documents = _getIt();
  late final StudentFinderCubit _finder = _getIt();
  late final AcademicYearContextBloc _year = _getIt<AcademicYearContextBloc>()
    ..add(const AcademicYearContextRequested());
  late final ClassroomOfflineBloc _classrooms = _getIt();

  @override
  void dispose() {
    _results.close();
    _view.close();
    _sheet.close();
    _documents.close();
    _finder.close();
    _year.close();
    _classrooms.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<ClassResultsCubit>.value(value: _results),
      BlocProvider<ClassResultsViewCubit>.value(value: _view),
      BlocProvider<ClassResultsSheetCubit>.value(value: _sheet),
      BlocProvider<ClassResultsDocumentsCubit>.value(value: _documents),
      BlocProvider<StudentFinderCubit>.value(value: _finder),
      BlocProvider<AcademicYearContextBloc>.value(value: _year),
      BlocProvider<ClassroomOfflineBloc>.value(value: _classrooms),
    ],
    child: ResultsClassroomsRefresh(child: widget.child),
  );
}
