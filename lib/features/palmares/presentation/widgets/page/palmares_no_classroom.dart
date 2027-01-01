import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_empty_result.dart';
import 'package:school_app_flutter/features/class_results/presentation/widgets/states/class_results_error_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/classroom_state.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_bloc.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_event.dart';
import 'package:school_app_flutter/features/classes/presentation/bloc/offline/classroom_offline_state.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/results_dashboard_skeleton.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Avant qu'une classe soit choisie : les listes arrivent, manquent, ou
/// l'année n'a pas de classe.
class PalmaresNoClassroom extends StatelessWidget {
  final ClassroomOfflineState rooms;
  final ResultsScopeCatalog catalog;
  final String? academicYearId;

  const PalmaresNoClassroom({
    super.key,
    required this.rooms,
    required this.catalog,
    required this.academicYearId,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (rooms.classroomsStatus == ClassroomStatus.failure) {
      return ClassResultsErrorState(
        failure: const StorageFailure(),
        onRetry: () {
          final year = academicYearId;
          if (year == null) return;
          context.read<ClassroomOfflineBloc>().add(
            OfflineClassroomsRequested(academicYearId: year),
          );
        },
      );
    }
    if (rooms.classroomsStatus == ClassroomStatus.success &&
        catalog.classrooms.isEmpty) {
      return EteeloEmptyResult(
        medallionIcon: Icons.class_outlined,
        label: l10n.rclChooseClassTitle,
        description: l10n.rclChooseClassMessage,
        fullWidthCard: true,
      );
    }
    return const ResultsDashboardSkeleton();
  }
}
