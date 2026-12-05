import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/palmares/presentation/bloc/palmares_cubit.dart';
import 'package:school_app_flutter/features/resultats/presentation/bloc/periodes_scolaires_bloc.dart';

/// Portée BLoC du palmarès (AGENTS.md §11) : le palmarès, les périodes de la
/// classe pour la portée, l'année et les classes pour la cascade.
class PalmaresFeatureScope extends StatefulWidget {
  final Widget child;

  const PalmaresFeatureScope({super.key, required this.child});

  @override
  State<PalmaresFeatureScope> createState() => _PalmaresFeatureScopeState();
}

class _PalmaresFeatureScopeState extends State<PalmaresFeatureScope> {
  late final PalmaresCubit _palmares;
  late final PeriodesScolairesBloc _periodes;
  late final AcademicYearContextBloc _year;
  late final ClassroomOfflineBloc _classrooms;

  @override
  void initState() {
    super.initState();
    final getIt = GetIt.instance;
    _palmares = getIt<PalmaresCubit>();
    _periodes = getIt<PeriodesScolairesBloc>();
    _year = getIt<AcademicYearContextBloc>()
      ..add(const AcademicYearContextRequested());
    _classrooms = getIt<ClassroomOfflineBloc>();
  }

  @override
  void dispose() {
    _palmares.close();
    _periodes.close();
    _year.close();
    _classrooms.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<PalmaresCubit>.value(value: _palmares),
      BlocProvider<PeriodesScolairesBloc>.value(value: _periodes),
      BlocProvider<AcademicYearContextBloc>.value(value: _year),
      BlocProvider<ClassroomOfflineBloc>.value(value: _classrooms),
    ],
    child: widget.child,
  );
}
