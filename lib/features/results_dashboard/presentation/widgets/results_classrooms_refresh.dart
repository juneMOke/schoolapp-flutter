import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:school_app_flutter/core/offline/pull_completion_bus.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/classes/domain/usecases/offline/sync_classrooms_usecase.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';

/// Première connexion sur un appareil : une page Résultats lit les classes
/// avant que la synchronisation ne les ait apportées, et rien ne les relisait.
/// Tant que la page n'en a aucune, la fin d'un pull des classes les fait
/// relire. Une fois là, elles ne bougent plus sous la main de l'utilisateur.
class ResultsClassroomsRefresh extends StatefulWidget {
  /// Par défaut, le bus de l'application.
  final PullCompletionBus? bus;
  final Widget child;

  const ResultsClassroomsRefresh({super.key, this.bus, required this.child});

  @override
  State<ResultsClassroomsRefresh> createState() =>
      _ResultsClassroomsRefreshState();
}

class _ResultsClassroomsRefreshState extends State<ResultsClassroomsRefresh> {
  StreamSubscription<Set<String>>? _subscription;

  @override
  void initState() {
    super.initState();
    final getIt = GetIt.instance;
    final bus =
        widget.bus ??
        (getIt.isRegistered<PullCompletionBus>()
            ? getIt<PullCompletionBus>()
            : null);
    _subscription = bus?.stream
        .where((pulled) => pulled.any(SyncClassroomsUseCase.resources.contains))
        .listen((_) => _reload());
  }

  void _reload() {
    if (!mounted) return;
    final classrooms = context.read<ClassroomOfflineBloc>();
    // Sans année, la page demandera les classes en la recevant.
    final year = context
        .read<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .id;
    if (year == null || classrooms.state.classrooms.isNotEmpty) return;
    classrooms.add(OfflineClassroomsRequested(academicYearId: year));
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
