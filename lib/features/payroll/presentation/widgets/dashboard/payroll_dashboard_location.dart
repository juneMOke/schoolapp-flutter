import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_cubit.dart';

typedef _Values = (String?, String?, String?, String?);

/// Le mois, le filtre, la recherche et la devise du tableau de bord dans
/// l'adresse : `?mois=2026-09&filtre=reste&q=kal&devise=USD` (une valeur par
/// défaut laisse sa clé absente). F5 rouvre le même écran — et la même
/// requête, donc le même PDF. La recherche **remplace** l'entrée
/// d'historique : Précédent ne rejoue pas chaque mot.
class PayrollDashboardLocation extends StatelessWidget {
  static const monthParam = 'mois';
  static const filterParam = 'filtre';
  static const searchParam = 'q';
  static const currencyParam = 'devise';

  final Widget child;

  const PayrollDashboardLocation({super.key, required this.child});

  static _Values _values(PayrollDashboardState state) {
    final search = state.askedSearch.trim();
    return (
      state.isCurrentMonth ? null : state.month,
      state.filter.address,
      search.isEmpty ? null : search,
      _currencyOf(state),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocSelector<PayrollDashboardCubit, PayrollDashboardState, _Values>(
        selector: _values,
        builder: (context, values) => LocationParamsSync(
          current: {
            monthParam: values.$1,
            filterParam: values.$2,
            searchParam: values.$3,
            currencyParam: values.$4,
          },
          quietKeys: const {searchParam},
          onLocation: (read) =>
              context.read<PayrollDashboardCubit>().applyLocation(
                month: read[monthParam],
                filter: PayrollDashboardFilter.fromAddress(read[filterParam]),
                search: read[searchParam] ?? '',
                currency: read[currencyParam],
              ),
          child: child,
        ),
      );

  /// La devise choisie, sauf la première servie — le défaut. Tant que le
  /// mois n'est pas lu, la devise demandée reste telle quelle.
  static String? _currencyOf(PayrollDashboardState state) {
    final currencies = state.dashboard?.currencies;
    if (currencies == null) return state.currency;
    return currencies.isNotEmpty && currencies.first.currency == state.currency
        ? null
        : state.currency;
  }
}
