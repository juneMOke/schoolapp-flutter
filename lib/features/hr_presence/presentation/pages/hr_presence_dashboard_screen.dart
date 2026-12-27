import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/app_bars/module_top_bar.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/refresh/page_refresh_scope.dart';
import 'package:school_app_flutter/core/layout/page_content_width.dart';
import 'package:school_app_flutter/core/layout/shell_chrome.dart';
import 'package:school_app_flutter/core/presence/domain/school_day_calendar.dart';
import 'package:school_app_flutter/core/widgets/app_page_background.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_dashboard_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_presence_today_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_navigation.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_actions.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/dashboard/dash_view.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/hr_dashboard_location.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window_host.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class HrPresenceDashboardScreen extends StatefulWidget {
  /// La fenêtre d'un agent, remplaçable dans un test.
  final HrPresenceAgentOpener? openAgent;

  const HrPresenceDashboardScreen({super.key, this.openAgent});

  @override
  State<HrPresenceDashboardScreen> createState() =>
      _HrPresenceDashboardScreenState();
}

class _HrPresenceDashboardScreenState extends State<HrPresenceDashboardScreen> {
  bool _agentsShown = false;

  /// L'agent dont la fenêtre est ouverte, ou demandée par l'adresse.
  String? _agent;

  /// La liste d'où l'agent a été ouvert ; vide : celle de la période.
  List<String> _order = const [];

  /// Le mois que montre la fenêtre (`AAAA-MM`) ; `null` : celui de la fin de
  /// période.
  String? _month;

  HrPresenceDashboardCubit get _period =>
      context.read<HrPresenceDashboardCubit>();
  HrPresenceTodayCubit get _today => context.read<HrPresenceTodayCubit>();

  Future<void> _reload() => Future.wait([_period.reload(), _today.reload()]);

  void _showTab(bool agents) {
    if (agents != _agentsShown) setState(() => _agentsShown = agents);
  }

  void _onLocation({required bool agentsShown, String? agent, String? month}) {
    _showTab(agentsShown);
    if (agent != _agent) {
      _ask(agent, month: _isReadable(month) ? month : null);
    }
  }

  bool _isReadable(String? month) =>
      month != null &&
      SchoolDayCalendar.isDay('$month-01') &&
      '$month-01'.compareTo(_today.state.today) <= 0;

  void _ask(String? agent, {List<String> order = const [], String? month}) =>
      setState(() {
        _agent = agent;
        _order = order;
        _month = month;
      });

  String get _shownMonth {
    final end = _period.state.window?.to;
    return _month ??
        SchoolDayCalendar.monthOf(
          end == null ? _today.state.today : SchoolDayCalendar.dayOf(end),
        );
  }

  HrPresenceAgentWindowRequest _request(String agent) {
    final state = _period.state;
    return HrPresenceAgentWindowRequest(
      staffMemberId: agent,
      month: _shownMonth,
      onScopeChanged: (month, {required annual}) =>
          setState(() => _month = month),
      order: _order.isNotEmpty
          ? _order
          : [for (final row in state.visibleStaff) row.agent.staffMemberId],
    );
  }

  DashActions _actions(BuildContext context) => DashActions(
    onRegister: () => HrPresenceNavigation.openRegister(context),
    onRegisterDay: (day) =>
        HrPresenceNavigation.openRegister(context, day: day),
    onRecap: () => HrPresenceNavigation.openRecap(context),
    onStaffFile: () => HrPresenceNavigation.openStaffFile(context),
    onAgent: (agent, order, {currentMonth = false}) => _ask(
      agent,
      order: order,
      month: currentMonth
          ? SchoolDayCalendar.monthOf(_today.state.today)
          : null,
    ),
    onRetry: () => unawaited(_reload()),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PageRefreshScope(
      onRefresh: _reload,
      child: DashboardMotionScope(
        motion: DashboardMotion.v21,
        child: AppPageBackground(
          width: PageContentWidth.wide,
          scrollable: true,
          // Dans la coquille, sa barre d'en-tête nomme déjà l'écran.
          appBar: ShellChrome.wraps(context)
              ? null
              : ModuleTopBar(
                  eyebrow: l10n.hrPresenceEyebrow,
                  title: l10n.subMenuDashboard,
                ),
          child:
              BlocBuilder<HrPresenceDashboardCubit, HrPresenceDashboardState>(
                // La recherche ne reconstruit que la liste.
                buildWhen: (previous, current) =>
                    previous.copyWith(text: current.text) != current,
                builder: (context, state) => HrDashboardLocation(
                  state: state,
                  cubit: _period,
                  agentsShown: _agentsShown,
                  agent: _agent,
                  month: _month,
                  onView: _onLocation,
                  child: HrPresenceAgentWindowHost(
                    agent: _agent,
                    ready: state.opened,
                    open: widget.openAgent,
                    request: _request,
                    onAgentChanged: (next) => setState(() => _agent = next),
                    onClosed: () => _ask(null),
                    onJustified: () => unawaited(_reload()),
                    child: DashView(
                      state: state,
                      agentsShown: _agentsShown,
                      onTab: _showTab,
                      actions: _actions(context),
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }
}
