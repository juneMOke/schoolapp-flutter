import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';

typedef RecapAgentWindow =
    Future<bool> Function(
      BuildContext context,
      HrPresenceAgentWindowRequest request,
    );

/// Ouvre la fenêtre de l'agent que porte l'état — donc aussi celle d'une
/// adresse partagée, une fois le mois lu —, et la referme quand l'adresse
/// l'oublie (Précédent).
class RecapAgentOpener extends StatefulWidget {
  final RecapAgentWindow? open;
  final Widget child;

  const RecapAgentOpener({super.key, required this.child, this.open});

  @override
  State<RecapAgentOpener> createState() => _RecapAgentOpenerState();
}

class _RecapAgentOpenerState extends State<RecapAgentOpener> {
  bool _open = false;

  @override
  Widget build(BuildContext context) =>
      BlocListener<HrPresenceRecapCubit, HrPresenceRecapState>(
        listenWhen: (before, now) =>
            before.openAgentId != now.openAgentId ||
            before.status != now.status,
        listener: (context, state) => _follow(state),
        child: widget.child,
      );

  void _follow(HrPresenceRecapState state) {
    final agent = state.openAgentId;
    if (_open) {
      if (agent == null) {
        unawaited(Navigator.of(context, rootNavigator: true).maybePop());
      }
      return;
    }
    final recap = state.recap;
    if (agent == null || recap == null) return;
    if (!recap.staff.any((row) => row.agent.staffMemberId == agent)) {
      // Une adresse d'un autre mois ou d'une autre école.
      context.read<HrPresenceRecapCubit>().setOpenAgent(null);
      return;
    }
    unawaited(_show(state, agent));
  }

  Future<void> _show(HrPresenceRecapState state, String agent) async {
    final cubit = context.read<HrPresenceRecapCubit>();
    _open = true;
    final justified = await (widget.open ?? showHrPresenceAgentWindow)(
      context,
      HrPresenceAgentWindowRequest(
        staffMemberId: agent,
        month: state.month,
        order: [for (final row in state.visibleRows) row.agent.staffMemberId],
        onMonthChanged: (month) => unawaited(cubit.showMonth(month)),
        onAgentChanged: cubit.setOpenAgent,
      ),
    );
    _open = false;
    if (cubit.isClosed) return;
    cubit.setOpenAgent(null);
    if (justified) unawaited(cubit.refresh());
  }
}
