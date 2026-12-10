import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_sheet_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/bloc/class_results_view_cubit.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_address.dart';
import 'package:school_app_flutter/features/class_results/presentation/helpers/class_results_filters.dart';

/// Tient l'adresse et l'écran d'accord, dans les deux sens : un geste
/// (classe, cible, filtre, fiche) écrit l'adresse ; Précédent ou F5 repose
/// la question. La cible par défaut du serveur, ou corrigée par lui,
/// s'écrit sans entrée d'historique.
class ClassResultsLocation extends StatelessWidget {
  final Widget child;

  const ClassResultsLocation({super.key, required this.child});

  static ClassResultsAddress opening(BuildContext context) {
    final router = LocationQuery.ownedBy(context);
    if (router == null) return const ClassResultsAddress();
    return ClassResultsAddress.fromParams({
      for (final key in ClassResultsAddress.keys)
        key: LocationQuery.read(router, key),
    });
  }

  /// Pose la question de [address]. Sans année ou sans classe, rien ne part :
  /// la page choisira sa première classe quand les listes seront là.
  static Future<void> ask(BuildContext context, ClassResultsAddress address) {
    final year = context
        .read<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .id;
    // Sans année (F5 : elle arrive après la première image), rien ne bouge,
    // pas même les filtres : changer la vue réécrirait l'adresse sans sa
    // classe ni sa cible, perdues avant d'avoir été lues.
    if (year == null) return Future.value();
    context.read<ClassResultsViewCubit>().apply(address.filters);
    final classroom = address.classroomId;
    if (classroom == null) return Future.value();
    final results = context.read<ClassResultsCubit>();
    final sheet = context.read<ClassResultsSheetCubit>();
    final student = address.studentId;
    if (student == null) {
      sheet.clear();
    } else {
      sheet.load((
        classroomId: classroom,
        studentId: student,
        cibleKey: address.cibleKey,
      ));
    }
    return results.ensure(year, classroom, address.cibleKey);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ClassResultsCubit, ClassResultsState>(
        buildWhen: (p, c) =>
            p.classroomId != c.classroomId ||
            p.shownCible != c.shownCible ||
            p.corrected != c.corrected,
        builder: (context, results) =>
            BlocBuilder<ClassResultsSheetCubit, ClassResultsSheetState>(
              buildWhen: (p, c) =>
                  p.question?.studentId != c.question?.studentId,
              builder: (context, sheet) =>
                  BlocBuilder<ClassResultsViewCubit, ClassResultsFilters>(
                    buildWhen: (p, c) =>
                        p.tab != c.tab ||
                        p.outcome != c.outcome ||
                        p.gender != c.gender ||
                        p.bucket != c.bucket,
                    builder: (context, filters) => LocationParamsSync(
                      current: ClassResultsAddress(
                        classroomId: results.classroomId,
                        cibleKey: results.shownCible,
                        studentId: sheet.question?.studentId,
                        filters: filters,
                      ).toParams(),
                      // Le défaut du serveur (aucune cible demandée) ou sa
                      // correction ne laisse pas de trace dans l'historique.
                      quietKeys: results.corrected || results.cibleKey == null
                          ? const {
                              ClassResultsAddress.classParam,
                              ClassResultsAddress.cibleParam,
                            }
                          : const {},
                      onLocation: (values) =>
                          ask(context, ClassResultsAddress.fromParams(values)),
                      child: child,
                    ),
                  ),
            ),
      );
}
