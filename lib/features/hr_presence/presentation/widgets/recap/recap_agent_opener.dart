import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/recap/hr_presence_recap_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window_host.dart';

/// Ouvre la fenêtre de l'agent que porte l'état — donc aussi celle d'une
/// adresse partagée, une fois le mois lu.
class RecapAgentOpener extends StatefulWidget {
  final HrPresenceAgentOpener? open;
  final Widget child;

  const RecapAgentOpener({super.key, required this.child, this.open});

  @override
  State<RecapAgentOpener> createState() => _RecapAgentOpenerState();
}

class _RecapAgentOpenerState extends State<RecapAgentOpener> {
  /// Ouverte, la fenêtre reste, même sur un mois d'avant l'embauche.
  bool _open = false;

  HrPresenceRecapCubit get _cubit => context.read<HrPresenceRecapCubit>();

  /// Une adresse d'un autre mois ou d'une autre école n'ouvre rien.
  void _dropUnknown(HrPresenceRecapState state) {
    if (state.openAgentId == null) {
      _open = false;
    } else if (!_open && state.recap != null && !_known(state)) {
      _cubit.setOpenAgent(null);
    }
  }

  HrPresenceAgentWindowRequest _request(String agent) {
    _open = true;
    final cubit = _cubit;
    return HrPresenceAgentWindowRequest(
      staffMemberId: agent,
      month: cubit.state.month,
      order: [
        for (final row in cubit.state.visibleRows) row.agent.staffMemberId,
      ],
      onScopeChanged: (month, {required annual}) {
        if (!annual) unawaited(cubit.showMonth(month));
      },
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<HrPresenceRecapCubit, HrPresenceRecapState>(
        listenWhen: _changed,
        listener: (_, state) => _dropUnknown(state),
        buildWhen: _changed,
        builder: (_, state) => HrPresenceAgentWindowHost(
          agent: state.openAgentId,
          ready: _known(state),
          open: widget.open,
          request: _request,
          onAgentChanged: _cubit.setOpenAgent,
          onClosed: () => _cubit.setOpenAgent(null),
          onJustified: () => unawaited(_cubit.refresh()),
          child: widget.child,
        ),
      );

  static bool _changed(HrPresenceRecapState before, HrPresenceRecapState now) =>
      before.openAgentId != now.openAgentId || before.status != now.status;

  static bool _known(HrPresenceRecapState state) =>
      state.recap?.staff.any(
        (row) => row.agent.staffMemberId == state.openAgentId,
      ) ??
      false;
}
