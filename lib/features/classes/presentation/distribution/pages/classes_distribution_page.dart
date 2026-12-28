import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/widgets/eteelo_error_result.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/board/classes_board_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/class_distribution_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/bloc/level_movements_cubit.dart';
import 'package:school_app_flutter/features/classes/presentation/distribution/pages/classes_distribution_screen.dart';

/// Classes ▸ Répartition des élèves : ouvre l'année courante et la lecture
/// commune, puis laisse la main à l'écran.
class ClassesDistributionPage extends StatelessWidget {
  const ClassesDistributionPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<ClassDistributionCubit>()),
      BlocProvider(create: (_) => getIt<LevelMovementsCubit>()),
    ],
    child: const _YearGate(),
  );
}

class _YearGate extends StatefulWidget {
  const _YearGate();

  @override
  State<_YearGate> createState() => _YearGateState();
}

class _YearGateState extends State<_YearGate> {
  /// Un seul tirage des classes par montage.
  bool _pullRequested = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _requestYear();
    });
  }

  void _requestYear() => context.read<AcademicYearContextBloc>().add(
    const AcademicYearContextRequested(),
  );

  void _open(BuildContext context, AcademicYearContextState state) {
    final yearId = state.context?.academicYear.id ?? '';
    if (yearId.isEmpty) return;
    unawaited(
      context.read<ClassesBoardCubit>().open(
        ClassesBoardScope(
          academicYearId: yearId,
          ownClassesOnly: seesOwnClassesOnly(context),
        ),
      ),
    );
    if (_pullRequested) return;
    _pullRequested = true;
    context.read<ClassroomOfflineBloc>().add(const ClassroomsSyncRequested());
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<AcademicYearContextBloc, AcademicYearContextState>(
        listenWhen: (previous, current) =>
            previous.status != current.status &&
            current.status == AcademicYearContextLoadStatus.success,
        listener: _open,
        buildWhen: (previous, current) =>
            previous.status != current.status ||
            previous.context != current.context,
        builder: (context, state) => ClassesDistributionScreen(
          yearName: state.context?.academicYear.name,
          yearError: state.hasBlockingFailure
              ? state.sessionExpired
                    ? EteeloErrorType.unauthorized
                    : state.insufficientPermissions
                    ? EteeloErrorType.forbidden
                    : EteeloErrorType.network
              : null,
          onRetryYear: _requestYear,
        ),
      );
}

/// Un enseignant lit les classes, pas les inscriptions : l'affichage se limite
/// aux siennes (décision 6).
bool seesOwnClassesOnly(BuildContext context) =>
    PermissionGate.maybeBlocOf(context) != null &&
    !PermissionGate.allows(context, const [Perm.enrollmentRead]) &&
    PermissionGate.allows(context, const [Perm.academicsGradeWrite]);
