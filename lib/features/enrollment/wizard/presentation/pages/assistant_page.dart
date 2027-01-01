import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_cubit.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_launch.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/pages/assistant_view.dart';

/// L'assistant d'inscription v2 (page 2/3) : il attend le contexte de
/// l'année (posé par `EnrollmentFeatureScope`), puis démarre une saisie
/// vierge ou reprend un brouillon.
class AssistantPage extends StatelessWidget {
  final AssistantLaunch launch;

  const AssistantPage({super.key, required this.launch});

  @override
  Widget build(BuildContext context) {
    // Une autre adresse (brouillon repris, saisie neuve) : une autre saisie,
    // donc un autre cubit.
    return KeyedSubtree(key: ValueKey(launch.toLocation('')), child: _scoped());
  }

  Widget _scoped() {
    return BlocProvider<AssistantCubit>(
      create: (_) => getIt<AssistantCubit>(),
      child: BlocListener<AcademicYearContextBloc, AcademicYearContextState>(
        listenWhen: (a, b) => a.context != b.context,
        listener: (context, state) => _start(context, state),
        child: Builder(
          builder: (context) {
            _start(context, context.read<AcademicYearContextBloc>().state);
            return AssistantView(launch: launch);
          },
        ),
      ),
    );
  }

  void _start(BuildContext context, AcademicYearContextState yearState) {
    final year = yearState.context;
    final cubit = context.read<AssistantCubit>();
    if (year == null || cubit.state.academicYearId != null) return;
    cubit.start(
      launch,
      AssistantYear(
        id: year.academicYear.id,
        name: year.academicYear.name,
        groups: year.schoolLevelGroups,
      ),
    );
  }
}
