import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_choice_cubits.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_generation_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_history_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_open_cubit.dart';
import 'package:school_app_flutter/features/result_documents/presentation/bloc/document_preview_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_classrooms_refresh.dart';

/// Portée BLoC de Résultats ▸ Documents (AGENTS.md §11). Tout se ferme avec
/// la page ; une génération, elle, continue sur le serveur.
class DocumentsScope extends StatefulWidget {
  final Widget child;

  const DocumentsScope({super.key, required this.child});

  @override
  State<DocumentsScope> createState() => _DocumentsScopeState();
}

class _DocumentsScopeState extends State<DocumentsScope> {
  final _getIt = GetIt.instance;
  late final DocumentsViewCubit _view = _getIt();
  late final DocumentsFriseCubit _frise = _getIt();
  late final DocumentsRosterCubit _roster = _getIt();
  late final DocumentPreviewCubit _preview = _getIt();
  late final DocumentGenerationCubit _generation = _getIt();
  late final DocumentHistoryCubit _history = _getIt();
  late final DocumentOpenCubit _open = _getIt();
  late final AcademicYearContextBloc _year = _getIt<AcademicYearContextBloc>()
    ..add(const AcademicYearContextRequested());
  late final ClassroomOfflineBloc _classrooms = _getIt();

  @override
  void dispose() {
    _view.close();
    _frise.close();
    _roster.close();
    _preview.close();
    _generation.close();
    _history.close();
    _open.close();
    _year.close();
    _classrooms.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<DocumentsViewCubit>.value(value: _view),
      BlocProvider<DocumentsFriseCubit>.value(value: _frise),
      BlocProvider<DocumentsRosterCubit>.value(value: _roster),
      BlocProvider<DocumentPreviewCubit>.value(value: _preview),
      BlocProvider<DocumentGenerationCubit>.value(value: _generation),
      BlocProvider<DocumentHistoryCubit>.value(value: _history),
      BlocProvider<DocumentOpenCubit>.value(value: _open),
      BlocProvider<AcademicYearContextBloc>.value(value: _year),
      BlocProvider<ClassroomOfflineBloc>.value(value: _classrooms),
    ],
    child: ResultsClassroomsRefresh(child: widget.child),
  );
}
