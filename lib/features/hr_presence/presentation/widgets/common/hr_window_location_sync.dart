import 'package:flutter/widgets.dart';
import 'package:school_app_flutter/core/navigation/location_params_sync.dart';

/// [LocationParamsSync] d'une page qui ouvre la fenêtre d'un agent. Fenêtre
/// ouverte, passer d'un agent ou d'un mois à l'autre **remplace** l'adresse :
/// Précédent ferme la fenêtre, il ne la rembobine pas.
class HrWindowLocationSync extends StatefulWidget {
  final Map<String, String?> current;
  final ValueChanged<Map<String, String?>> onLocation;
  final String agentKey;
  final String monthKey;
  final Widget child;

  const HrWindowLocationSync({
    super.key,
    required this.current,
    required this.onLocation,
    required this.agentKey,
    required this.monthKey,
    required this.child,
  });

  @override
  State<HrWindowLocationSync> createState() => _HrWindowLocationSyncState();
}

class _HrWindowLocationSyncState extends State<HrWindowLocationSync> {
  bool _inWindow = false;

  @override
  void didUpdateWidget(covariant HrWindowLocationSync oldWidget) {
    super.didUpdateWidget(oldWidget);
    _inWindow =
        oldWidget.current[widget.agentKey] != null &&
        widget.current[widget.agentKey] != null;
  }

  @override
  Widget build(BuildContext context) => LocationParamsSync(
    current: widget.current,
    onLocation: widget.onLocation,
    quietKeys: _inWindow ? {widget.agentKey, widget.monthKey} : const {},
    child: widget.child,
  );
}
