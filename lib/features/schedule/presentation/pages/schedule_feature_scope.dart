import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/schedule/presentation/teacher/bloc/teacher_week_cubit.dart';

/// Le sous-arbre de Cours ▸ Emploi du temps : la semaine du professeur, qui
/// tire ses flux et se relit après chaque descente, et l'année scolaire.
class ScheduleFeatureScope extends StatelessWidget {
  final Widget child;

  const ScheduleFeatureScope({super.key, required this.child});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<TeacherWeekCubit>(
        create: (_) => GetIt.instance<TeacherWeekCubit>(),
      ),
      BlocProvider<AcademicYearContextBloc>(
        create: (_) => GetIt.instance<AcademicYearContextBloc>(),
      ),
    ],
    child: child,
  );
}
