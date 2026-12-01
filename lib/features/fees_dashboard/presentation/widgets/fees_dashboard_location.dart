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

  /// Pose toute la question : chiffres et liste sur la même fenêtre.
  static void ask(BuildContext context, FeesDashboardAddress address) {
    context.read<FeesDashboardCubit>().load(address.window);
    context.read<FeesPaymentsCubit>().apply(
      window: address.window,
      filter: address.filter,
      pageIndex: address.pageIndex,
    );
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
                onLocation: (values) =>
                    ask(context, FeesDashboardAddress.fromParams(values)),
                child: child,
              ),
            ),
      );
}
