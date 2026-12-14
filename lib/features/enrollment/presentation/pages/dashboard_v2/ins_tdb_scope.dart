import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_overview_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_reenrollment_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_rhythm_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/directory/student_directory_cubit.dart';

/// Le tableau de bord v2 des inscriptions : un cubit par ressource du
/// serveur, tous en `registerFactory`, fermés ici. La vue d'ensemble porte
/// sur l'année ; seul le rythme suit la période (A3).
class InsTdbScope extends StatefulWidget {
  final Widget child;

  const InsTdbScope({super.key, required this.child});

  @override
  State<InsTdbScope> createState() => _InsTdbScopeState();
}

class _InsTdbScopeState extends State<InsTdbScope> {
  final _getIt = GetIt.instance;
  late final EnrollmentOverviewCubit _overview = _getIt();
  late final EnrollmentRhythmCubit _rhythm = _getIt();
  late final StudentDirectoryCubit _directory = _getIt();
  late final EnrollmentReenrollmentCubit _reenrollment = _getIt();

  @override
  void dispose() {
    _overview.close();
    _rhythm.close();
    _directory.close();
    _reenrollment.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _overview),
      BlocProvider.value(value: _rhythm),
      BlocProvider.value(value: _directory),
      BlocProvider.value(value: _reenrollment),
    ],
    child: widget.child,
  );
}
