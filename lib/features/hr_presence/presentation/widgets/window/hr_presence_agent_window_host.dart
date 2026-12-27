import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/window/hr_presence_agent_window.dart';

/// Ouvre la fenêtre d'un agent ; `true` si une justification a été écrite.
typedef HrPresenceAgentOpener =
    Future<bool> Function(
      BuildContext context,
      HrPresenceAgentWindowRequest request,
    );

/// Tient la fenêtre d'un agent d'accord avec la page, donc avec l'adresse :
/// un lien `?agent=` l'ouvre, Précédent la ferme, un autre agent la remplace,
/// et quitter l'écran l'emporte.
class HrPresenceAgentWindowHost extends StatefulWidget {
  /// L'agent que la page demande ; `null` : pas de fenêtre.
  final String? agent;

  /// La page a de quoi l'ouvrir (la liste est lue).
  final bool ready;

  /// Le mois, l'ordre et la suite, pour cet agent. `onAgentChanged` y est
  /// remplacé par [onAgentChanged].
  final HrPresenceAgentWindowRequest Function(String agent) request;

  /// « Suivant » ou « Précédent » dans la fenêtre : la page suit.
  final ValueChanged<String> onAgentChanged;

  /// La fenêtre s'est fermée d'elle-même : la page oublie l'agent.
  final VoidCallback onClosed;

  /// Une justification a été écrite : la page relit ses chiffres.
  final VoidCallback onJustified;

  /// Remplaçable dans un test.
  final HrPresenceAgentOpener? open;
  final Widget child;

  const HrPresenceAgentWindowHost({
    super.key,
    required this.agent,
    required this.ready,
    required this.request,
    required this.onAgentChanged,
    required this.onClosed,
    required this.onJustified,
    required this.child,
    this.open,
  });

  @override
  State<HrPresenceAgentWindowHost> createState() =>
      _HrPresenceAgentWindowHostState();
}

class _HrPresenceAgentWindowHostState extends State<HrPresenceAgentWindowHost> {
  /// L'agent que la fenêtre montre, même en train de se fermer.
  String? _shown;

  /// La fenêtre vit au-dessus de la coquille, pas dans la page.
  late NavigatorState _root;

  @override
  void initState() {
    super.initState();
    _followSoon();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _root = Navigator.of(context, rootNavigator: true);
  }

  @override
  void didUpdateWidget(HrPresenceAgentWindowHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.agent != oldWidget.agent || widget.ready != oldWidget.ready) {
      _followSoon();
    }
  }

  @override
  void dispose() {
    if (_shown != null) _afterFrame(_dismiss);
    super.dispose();
  }

  void _afterFrame(VoidCallback run) =>
      WidgetsBinding.instance.addPostFrameCallback((_) => run());

  void _followSoon() => _afterFrame(() => unawaited(_follow()));

  Future<void> _follow() async {
    if (!mounted) return;
    final agent = widget.agent;
    if (_shown != null) {
      // La suivante attend que celle-ci soit partie.
      if (agent != _shown) _dismiss();
      return;
    }
    if (agent == null || !widget.ready) return;
    _shown = agent;
    final asked = widget.request(agent);
    final justified = await (widget.open ?? showHrPresenceAgentWindow)(
      context,
      HrPresenceAgentWindowRequest(
        staffMemberId: agent,
        month: asked.month,
        annual: asked.annual,
        order: asked.order,
        onScopeChanged: asked.onScopeChanged,
        onAgentChanged: (next) {
          _shown = next;
          if (mounted) widget.onAgentChanged(next);
        },
      ),
    );
    final left = _shown;
    _shown = null;
    if (!mounted) return;
    if (justified) widget.onJustified();
    if (widget.agent == left) {
      widget.onClosed();
    } else {
      await _follow();
    }
  }

  /// La fenêtre, et ce qui serait posé dessus.
  void _dismiss() {
    if (!_root.mounted) return;
    _root.popUntil((route) => route.isFirst || route.settings is Page<dynamic>);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
