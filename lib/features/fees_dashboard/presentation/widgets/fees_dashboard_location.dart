import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_dashboard_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_payments_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_dashboard_address.dart';

/// Tient l'adresse et l'écran d'accord, dans les deux sens : un geste écrit
/// l'adresse, un retour arrière ou un F5 repose la question.
class FeesDashboardLocation extends StatelessWidget {
  final Widget child;

  const FeesDashboardLocation({super.key, required this.child});

  /// La question portée par l'adresse à l'ouverture ; le défaut sans routeur
  /// (tests, écran poussé par-dessus une autre page).
  static FeesDashboardAddress opening(BuildContext context) {
    final router = LocationQuery.ownedBy(context);
    if (router == null) return const FeesDashboardAddress();
    return FeesDashboardAddress.fromParams({
      for (final key in FeesDashboardAddress.keys)
        key: LocationQuery.read(router, key),
    });
  }

  /// Pose toute la question : chiffres et liste sur la même fenêtre. Ce qui
  /// est déjà chargé n'est pas redemandé, sauf [force] (actualiser).
  static Future<void> ask(
    BuildContext context,
    FeesDashboardAddress address, {
    bool force = false,
  }) {
    final dashboard = context.read<FeesDashboardCubit>();
    return Future.wait([
      force ? dashboard.load(address.window) : dashboard.ensure(address.window),
      context.read<FeesPaymentsCubit>().apply(
        window: address.window,
        filter: address.filter,
        pageIndex: address.pageIndex,
        force: force,
      ),
    ]);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<FeesDashboardCubit, FeesDashboardState>(
        buildWhen: (prev, curr) => prev.window != curr.window,
        builder: (context, dashboard) =>
            BlocBuilder<FeesPaymentsCubit, FeesPaymentsState>(
              buildWhen: (prev, curr) =>
                  prev.filter != curr.filter ||
                  prev.pageIndex != curr.pageIndex,
              builder: (context, payments) => LocationParamsSync(
                current: FeesDashboardAddress(
                  window: dashboard.window,
                  filter: payments.filter,
                  pageIndex: payments.pageIndex,
                ).toParams(),
                // La page et la recherche s'écrivent sans entrée d'historique :
                // une page corrigée ou une pause de frappe ne doivent pas faire
                // tourner Précédent en boucle.
                quietKeys: const {
                  FeesDashboardAddress.pageParam,
                  FeesDashboardAddress.queryParam,
                },
                onLocation: (values) =>
                    ask(context, FeesDashboardAddress.fromParams(values)),
                child: child,
              ),
            ),
      );
}
