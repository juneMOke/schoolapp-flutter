import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_dashboard_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/bloc/results_view_cubit.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_dashboard_address.dart';

/// Tient l'adresse et l'écran d'accord, dans les deux sens : un geste écrit
/// l'adresse, Précédent ou F5 repose la question.
///
/// Une cible corrigée par le serveur (`CIBLE_NOT_OFFERED`) s'écrit **sans**
/// entrée d'historique : Précédent ne ramène pas l'adresse refusée.
class ResultsDashboardLocation extends StatelessWidget {
  final Widget child;

  const ResultsDashboardLocation({super.key, required this.child});

  /// L'adresse à l'ouverture ; le défaut sans routeur (tests).
  static ResultsDashboardAddress opening(BuildContext context) {
    final router = LocationQuery.ownedBy(context);
    if (router == null) return const ResultsDashboardAddress();
    return ResultsDashboardAddress.fromParams({
      for (final key in ResultsDashboardAddress.keys)
        key: LocationQuery.read(router, key),
    });
  }

  /// Pose la question de [address] ; sans année connue, rien ne part (la
  /// page reposera la question quand l'année arrivera).
  static Future<void> ask(
    BuildContext context,
    ResultsDashboardAddress address, {
    bool force = false,
  }) {
    context.read<ResultsViewCubit>().apply(address);
    final year = context
        .read<AcademicYearContextBloc>()
        .state
        .context
        ?.academicYear
        .id;
    if (year == null) return Future.value();
    final cubit = context.read<ResultsDashboardCubit>();
    return force
        ? cubit.load(year, address.question)
        : cubit.ensure(year, address.question);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ResultsDashboardCubit, ResultsDashboardState>(
        buildWhen: (p, c) =>
            p.question != c.question || p.corrected != c.corrected,
        builder: (context, dashboard) =>
            BlocBuilder<ResultsViewCubit, ResultsViewState>(
              builder: (context, view) => LocationParamsSync(
                current: ResultsDashboardAddress(
                  question: dashboard.question,
                  palmares: view.palmares,
                  palmaresCible: view.cibleKey,
                  palmaresMode: view.mode,
                  palmaresClassroomId: view.classroomId,
                ).toParams(),
                quietKeys: dashboard.corrected
                    ? const {
                        ResultsDashboardAddress.cibleParam,
                        ResultsDashboardAddress.scopeParam,
                        ResultsDashboardAddress.scopeIdParam,
                      }
                    : const {},
                onLocation: (values) =>
                    ask(context, ResultsDashboardAddress.fromParams(values)),
                child: child,
              ),
            ),
      );
}
