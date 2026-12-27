import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/components/motion/dashboard_motion_scope.dart';
import 'package:school_app_flutter/core/components/motion/et_popin_route.dart';
import 'package:school_app_flutter/core/components/popins/kuba_popin_messages.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/dashboard/hr_attendance_report_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/bloc/fiche/hr_presence_fiche_cubit.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_context.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/common/hr_presence_justify.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/agent_window_frame.dart';

/// Ce qu'une page demande à la fenêtre d'un agent : qui, quel mois, et dans
/// quel ordre passer au suivant.
class HrPresenceAgentWindowRequest {
  final String staffMemberId;

  /// `AAAA-MM`.
  final String month;

  /// Ouvrir sur l'année plutôt que sur le mois.
  final bool annual;

  /// Les agents de la liste d'où l'on vient, filtrée et triée : « Précédent »
  /// et « Suivant » la parcourent. Vide : pas de voisins.
  final List<String> order;

  /// Le mois changé dans la fenêtre : la page derrière le suit (un seul mois).
  final ValueChanged<String>? onMonthChanged;

  /// L'agent changé dans la fenêtre : l'adresse de la page le suit.
  final ValueChanged<String>? onAgentChanged;

  const HrPresenceAgentWindowRequest({
    required this.staffMemberId,
    required this.month,
    this.annual = false,
    this.order = const [],
    this.onMonthChanged,
    this.onAgentChanged,
  });
}

/// Ouvre **la** fenêtre d'un agent, la même depuis les quatre écrans. Rend
/// `true` si une justification a été écrite : l'appelant relit alors ses
/// chiffres.
Future<bool> showHrPresenceAgentWindow(
  BuildContext context,
  HrPresenceAgentWindowRequest request,
) async {
  final yearStart = HrPresenceContext.yearStart(context);
  // Suivi hors du résultat de la route : Échap et l'appui dehors n'en rendent
  // pas.
  var changed = false;
  await etShowPopin<void>(
    context,
    (_) => MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<HrPresenceFicheCubit>(
            param1: (
              agentId: request.staffMemberId,
              yearly: request.annual,
              month: request.month,
              yearStart: yearStart,
            ),
          )..load(),
        ),
        BlocProvider(create: (_) => getIt<HrAttendanceReportCubit>()),
      ],
      child: HrPresenceAgentWindow(
        request: request,
        onChanged: () => changed = true,
      ),
    ),
    blurred: true,
    overShell: true,
  );
  return changed;
}

/// Ferme la fenêtre d'un agent, et ce qui serait posé dessus. Elle vit au-dessus
/// de la coquille : [root] est le navigateur racine, pas celui de la page.
void dismissHrPresenceAgentWindow(NavigatorState root) {
  if (!root.mounted) return;
  root.popUntil((route) => route.isFirst || route.settings is Page<dynamic>);
}

/// La fenêtre : le clavier (← → d'un agent à l'autre, Échap ferme), le mois et
/// l'agent annoncés à la page derrière.
class HrPresenceAgentWindow extends StatefulWidget {
  final HrPresenceAgentWindowRequest request;

  /// Une justification vient d'être écrite.
  final VoidCallback onChanged;

  const HrPresenceAgentWindow({
    super.key,
    required this.request,
    required this.onChanged,
  });

  @override
  State<HrPresenceAgentWindow> createState() => _HrPresenceAgentWindowState();
}

class _HrPresenceAgentWindowState extends State<HrPresenceAgentWindow> {
  bool _forward = true;

  HrPresenceFicheCubit get _cubit => context.read<HrPresenceFicheCubit>();

  void _step(int direction) {
    final order = widget.request.order;
    final index = order.indexOf(_cubit.state.agentId);
    final next = index + direction;
    if (index < 0 || next < 0 || next >= order.length) return;
    setState(() => _forward = direction > 0);
    unawaited(_cubit.openAgent(order[next]));
    widget.request.onAgentChanged?.call(order[next]);
  }

  Future<void> _justify(String day) async {
    final cubit = _cubit;
    final written = await justifyHrPresenceDay(
      context,
      staffMemberId: cubit.state.agentId,
      day: day,
    );
    if (!written) return;
    widget.onChanged();
    if (!cubit.isClosed) await cubit.justified(day);
  }

  @override
  Widget build(BuildContext context) => KubaPopinMessages(
    child: CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _step(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _step(1),
        // Le Scaffold des messages de la popin garde Échap pour lui (son
        // tiroir) : la route ne le reçoit pas.
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            unawaited(Navigator.of(context).maybePop()),
      },
      child: Focus(
        autofocus: true,
        child: BlocConsumer<HrPresenceFicheCubit, HrPresenceFicheState>(
          listenWhen: (previous, current) => previous.month != current.month,
          listener: (context, state) =>
              widget.request.onMonthChanged?.call(state.month),
          builder: (context, state) => DashboardMotionScope(
            motion: DashboardMotion.v21,
            child: AgentWindowFrame(
              state: state,
              order: widget.request.order,
              forward: _forward,
              onStep: _step,
              onJustify: (day) => unawaited(_justify(day)),
            ),
          ),
        ),
      ),
    ),
  );
}
