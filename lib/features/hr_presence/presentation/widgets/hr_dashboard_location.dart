import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/entities/dashboard_period.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_window_location_sync.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_dashboard_cubit.dart';

/// La période, l'onglet et l'agent ouvert, tenus dans l'adresse :
/// `?periode=week`, ou `?periode=custom&du=2026-10-09&au=2026-10-23`,
/// `&vue=agents`, `&agent=…&mois=2026-10`. F5 les retrouve, un lien les partage, Précédent
/// revient au réglage d'avant.
///
/// « Ce mois » et la vue d'ensemble, les défauts, laissent l'adresse nue ; la
/// recherche n'y va pas : c'est un nom.
class HrDashboardLocation extends StatelessWidget {
  static const periodParam = 'periode';
  static const fromParam = 'du';
  static const toParam = 'au';
  static const tabParam = 'vue';
  static const agentsTab = 'agents';
  static const agentParam = 'agent';
  static const monthParam = 'mois';

  final HrPresenceDashboardState state;
  final HrPresenceDashboardCubit cubit;
  final bool agentsShown;

  /// L'agent dont la fenêtre est ouverte.
  final String? agent;

  /// Le mois que montre cette fenêtre ; `null` : celui de la fin de période.
  final String? month;
  final void Function({required bool agentsShown, String? agent, String? month})
  onView;
  final Widget child;

  const HrDashboardLocation({
    super.key,
    required this.state,
    required this.cubit,
    required this.agentsShown,
    required this.agent,
    required this.month,
    required this.onView,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final custom = state.period == DashboardPeriod.custom;
    final window = state.window;
    return HrWindowLocationSync(
      agentKey: agentParam,
      monthKey: monthParam,
      current: {
        periodParam: state.period == HrPresenceDashboardState.defaultPeriod
            ? null
            : state.period.name,
        fromParam: custom && window != null
            ? SchoolDayCalendar.dayOf(window.from)
            : null,
        toParam: custom && window != null
            ? SchoolDayCalendar.dayOf(window.to)
            : null,
        tabParam: agentsShown ? agentsTab : null,
        agentParam: agent,
        monthParam: agent == null ? null : month,
      },
      onLocation: (values) {
        unawaited(
          cubit.applyLocation(
            period:
                DashboardPeriod.values
                    .where((p) => p.name == values[periodParam])
                    .firstOrNull ??
                HrPresenceDashboardState.defaultPeriod,
            range: _range(values[fromParam], values[toParam]),
          ),
        );
        onView(
          agentsShown: values[tabParam] == agentsTab,
          agent: values[agentParam],
          month: values[monthParam],
        );
      },
      child: child,
    );
  }

  /// Des bornes lisibles, dans l'ordre, et que le serveur accepte ; sinon
  /// `null` — la période précise s'ouvre sur sa fenêtre par défaut.
  static DashboardWindow? _range(String? from, String? to) {
    if (from == null || to == null) return null;
    if (!SchoolDayCalendar.isDay(from) || !SchoolDayCalendar.isDay(to)) {
      return null;
    }
    var start = DateTime.parse(from);
    var end = DateTime.parse(to);
    // Du > Au : inversés, comme à la saisie (spec §1).
    if (start.isAfter(end)) (start, end) = (end, start);
    final window = DashboardWindow(from: start, to: end);
    return window.dayCount > DashboardWindow.maxDayCount ? null : window;
  }
}
