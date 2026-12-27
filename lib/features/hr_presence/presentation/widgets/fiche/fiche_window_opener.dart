import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/profiles/hr_presence_profiles_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window_host.dart';

/// La fenêtre de l'agent que porte l'état de la Fiche, donc son adresse.
class FicheWindowOpener extends StatelessWidget {
  final Widget child;

  const FicheWindowOpener({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HrPresenceProfilesCubit>();
    return BlocBuilder<HrPresenceProfilesCubit, HrPresenceProfilesState>(
      buildWhen: (before, now) =>
          before.openAgent != now.openAgent || before.status != now.status,
      builder: (_, state) => HrPresenceAgentWindowHost(
        agent: state.openAgent?.id,
        // La liste d'abord : « Suivant » la parcourt.
        ready: state.status != HrPresenceProfilesStatus.loading,
        request: (agent) => HrPresenceAgentWindowRequest(
          staffMemberId: agent,
          month: cubit.state.month,
          annual: cubit.state.openAgent?.annual ?? false,
          order: [
            for (final row in cubit.state.visibleRows) row.agent.staffMemberId,
          ],
          onScopeChanged: (month, {required annual}) =>
              unawaited(cubit.followScope(month, annual: annual)),
        ),
        onAgentChanged: cubit.followAgent,
        onClosed: cubit.closeAgent,
        onJustified: () => unawaited(cubit.refresh()),
        child: child,
      ),
    );
  }
}
