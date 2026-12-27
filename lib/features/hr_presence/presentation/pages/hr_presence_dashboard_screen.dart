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
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Ouvre la fenêtre d'un agent ; `true` si une justification a été écrite.
typedef HrPresenceAgentOpener =
    Future<bool> Function(
      BuildContext context,
      HrPresenceAgentWindowRequest request,
    );

class HrPresenceDashboardScreen extends StatefulWidget {
  final HrPresenceAgentOpener openAgent;

  const HrPresenceDashboardScreen({
    super.key,
    this.openAgent = showHrPresenceAgentWindow,
  });

  @override
  State<HrPresenceDashboardScreen> createState() =>
      _HrPresenceDashboardScreenState();
}

class _HrPresenceDashboardScreenState extends State<HrPresenceDashboardScreen> {
  bool _agentsShown = false;

  /// L'agent dont la fenêtre est ouverte, que l'adresse suit.
  String? _agent;

  /// L'agent demandé par l'adresse, que rien ne montre encore : les chiffres
  /// se lisent, ou la fenêtre d'avant se ferme.
  String? _wanted;

  /// Une fenêtre est posée sur l'écran, même en train de se fermer.
  bool _showing = false;
  late NavigatorState _root;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _root = Navigator.of(context, rootNavigator: true);
  }

  @override
  void dispose() {
    // L'écran quitté par l'adresse : sa fenêtre part avec lui.
    if (_showing) {
      final root = _root;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => dismissHrPresenceAgentWindow(root),
      );
    }
    super.dispose();
  }

  HrPresenceDashboardCubit get _period =>
      context.read<HrPresenceDashboardCubit>();
  HrPresenceTodayCubit get _today => context.read<HrPresenceTodayCubit>();

  Future<void> _reload() => Future.wait([_period.reload(), _today.reload()]);

  void _showTab(bool agents) {
    if (agents != _agentsShown) setState(() => _agentsShown = agents);
  }

  void _onLocation({required bool agentsShown, String? agent}) {
    _showTab(agentsShown);
    if (agent == (_agent ?? _wanted)) return;
    _wanted = agent;
    // Précédent, ou un autre agent dans l'adresse : la fenêtre se ferme, et
    // la suivante attend qu'elle soit partie.
    if (_agent != null) {
      setState(() => _agent = null);
      dismissHrPresenceAgentWindow(_root);
    }
    _openWanted();
  }

  void _openWanted() {
    final agent = _wanted;
    final state = _period.state;
    if (agent == null || _showing || !state.opened) return;
    _wanted = null;
    unawaited(
      _open(agent, [
        for (final row in state.visibleStaff) row.agent.staffMemberId,
      ]),
    );
  }

  Future<void> _open(
    String agent,
    List<String> order, {
    bool currentMonth = false,
  }) async {
    final end = _period.state.window?.to;
    final day = currentMonth || end == null
        ? _today.state.today
        : SchoolDayCalendar.dayOf(end);
    if (day.isEmpty) return;
    _showing = true;
    setState(() => _agent = agent);
    final changed = await widget.openAgent(
      context,
      HrPresenceAgentWindowRequest(
        staffMemberId: agent,
        month: SchoolDayCalendar.monthOf(day),
        order: order,
        onAgentChanged: (next) {
          if (mounted) setState(() => _agent = next);
        },
      ),
    );
    _showing = false;
    if (!mounted) return;
    setState(() => _agent = null);
    if (changed) unawaited(_reload());
    _openWanted();
  }

  DashActions _actions(BuildContext context) => DashActions(
    onRegister: () => HrPresenceNavigation.openRegister(context),
    onRegisterDay: (day) =>
        HrPresenceNavigation.openRegister(context, day: day),
    onRecap: () => HrPresenceNavigation.openRecap(context),
    onStaffFile: () => HrPresenceNavigation.openStaffFile(context),
    onAgent: (agent, order, {currentMonth = false}) =>
        unawaited(_open(agent, order, currentMonth: currentMonth)),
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
              BlocConsumer<HrPresenceDashboardCubit, HrPresenceDashboardState>(
                listenWhen: (previous, current) =>
                    !previous.opened && current.opened,
                listener: (_, _) => _openWanted(),
                // La recherche ne reconstruit que la liste.
                buildWhen: (previous, current) =>
                    previous.copyWith(text: current.text) != current,
                builder: (context, state) => HrDashboardLocation(
                  state: state,
                  cubit: _period,
                  agentsShown: _agentsShown,
                  agent: _agent ?? _wanted,
                  onView: _onLocation,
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
    );
  }
}
