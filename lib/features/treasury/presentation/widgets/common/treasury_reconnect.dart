import 'package:flutter/widgets.dart';

/// Relit l'écran quand la tablette revient en ligne : hors ligne, il montre la
/// dernière photo du serveur et des envois en attente comptés au chargement.
class TreasuryReconnect extends StatefulWidget {
  final bool online;
  final VoidCallback onReconnect;
  final Widget child;

  const TreasuryReconnect({
    super.key,
    required this.online,
    required this.onReconnect,
    required this.child,
  });

  @override
  State<TreasuryReconnect> createState() => _TreasuryReconnectState();
}

class _TreasuryReconnectState extends State<TreasuryReconnect> {
  @override
  void didUpdateWidget(TreasuryReconnect oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.online && widget.online) widget.onReconnect();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
