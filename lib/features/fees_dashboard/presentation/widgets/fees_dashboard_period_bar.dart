import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/formatters/long_date_format.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_dashboard_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/bloc/fees_payments_cubit.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_dashboard_address.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/helpers/fees_labels.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/fees_dashboard_location.dart';
import 'package:school_app_flutter/features/fees_dashboard/presentation/widgets/fees_period_filter.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le sélecteur de période, et sa légende **lue sur la réponse** : pendant un
/// changement, l'onglet a déjà bougé alors que les chiffres affichés sont
/// encore ceux d'avant — la légende ne date que ce qui est à l'écran.
class FeesDashboardPeriodBar extends StatelessWidget {
  const FeesDashboardPeriodBar({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocBuilder<FeesDashboardCubit, FeesDashboardState>(
      buildWhen: (p, c) => p.window != c.window || p.dashboard != c.dashboard,
      builder: (context, state) {
        final dashboard = state.dashboard;
        String? counted;
        if (dashboard != null) {
          final start = dashboard.context.periodStart;
          final end = dashboard.context.periodEnd;
          counted = start == end
              ? MaterialLocalizations.of(context).formatFullDate(start)
              : l10n.feesPeriodRange(
                  formatLongDay(start, l10n),
                  formatLongDay(end, l10n),
                );
        }
        return Align(
          alignment: Alignment.centerLeft,
          child: FeesPeriodFilter(
            window: state.window,
            countedLabel: counted,
            comparedLabel: dashboard == null
                ? null
                : FeesLabels.comparedTo(dashboard, context),
            onChanged: (window) => FeesDashboardLocation.ask(
              context,
              FeesDashboardAddress(
                window: window,
                filter: context.read<FeesPaymentsCubit>().state.filter,
              ),
            ),
          ),
        );
      },
    );
  }
}
