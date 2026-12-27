import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';

/// Tient la fenêtre d'un agent d'accord avec l'état de la page — donc avec
/// l'adresse : un lien `?agent=` l'ouvre, Précédent la ferme.
class FicheWindowOpener extends StatefulWidget {
  final Widget child;

  const FicheWindowOpener({super.key, required this.child});

  @override
  State<FicheWindowOpener> createState() => _FicheWindowOpenerState();
}

class _FicheWindowOpenerState extends State<FicheWindowOpener> {
  /// L'agent que la fenêtre montre ; `null` : fermée.
  String? _shown;
  late NavigatorState _navigator;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _navigator = Navigator.of(context, rootNavigator: true);
  }

  @override
  void dispose() {
    // L'écran quitté par l'adresse : sa fenêtre part avec lui.
    if (_shown != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _dismiss());
    }
    super.dispose();
  }

  Future<void> _follow(HrPresenceProfilesState state) async {
    final agent = state.openAgent;
    if (_shown != null) {
      // L'adresse a quitté cet agent : on ferme, puis on rouvre sur l'autre.
      if (agent?.id != _shown) _dismiss();
      return;
    }
    // La liste d'abord : « Suivant » la parcourt.
    if (agent == null || state.status == HrPresenceProfilesStatus.loading) {
      return;
    }
    _shown = agent.id;
    final cubit = context.read<HrPresenceProfilesCubit>();
    final changed = await showHrPresenceAgentWindow(
      context,
      HrPresenceAgentWindowRequest(
        staffMemberId: agent.id,
        month: state.month,
        annual: agent.annual,
        order: [for (final row in state.visibleRows) row.agent.staffMemberId],
        onMonthChanged: (month) => unawaited(cubit.followMonth(month)),
        onAgentChanged: (id) {
          _shown = id;
          cubit.followAgent(id);
        },
      ),
    );
    final left = _shown;
    _shown = null;
    if (!mounted || cubit.isClosed) return;
    if (changed) unawaited(cubit.refresh());
    final asked = cubit.state.openAgent;
    if (asked != null && asked.id != left) return _follow(cubit.state);
    cubit.closeAgent();
  }

  /// La fenêtre, et ce qui serait posé dessus.
  void _dismiss() {
    if (!_navigator.mounted) return;
    _navigator.popUntil(
      (route) => route.isFirst || route.settings is Page<dynamic>,
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<HrPresenceProfilesCubit, HrPresenceProfilesState>(
        listenWhen: (previous, current) =>
            previous.openAgent != current.openAgent ||
            previous.status != current.status,
        listener: (context, state) => unawaited(_follow(state)),
        child: widget.child,
      );
}
