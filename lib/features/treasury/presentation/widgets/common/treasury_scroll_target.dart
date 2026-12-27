import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un bloc que l'écran amène en vue dès qu'il devient la cible (la caisse
/// qu'on a touchée au tableau de bord). Une fois : [onReached] la retire.
class TreasuryScrollTarget extends StatefulWidget {
  final bool active;
  final VoidCallback onReached;
  final Widget child;

  const TreasuryScrollTarget({
    super.key,
    required this.active,
    required this.onReached,
    required this.child,
  });

  @override
  State<TreasuryScrollTarget> createState() => _TreasuryScrollTargetState();
}

class _TreasuryScrollTargetState extends State<TreasuryScrollTarget> {
  @override
  void initState() {
    super.initState();
    if (widget.active) _reach();
  }

  @override
  void didUpdateWidget(TreasuryScrollTarget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) _reach();
  }

  void _reach() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    if (Scrollable.maybeOf(context) != null) {
      Scrollable.ensureVisible(
        context,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.layout,
        curve: AppMotion.glide,
      );
    }
    widget.onReached();
  });

  @override
  Widget build(BuildContext context) => widget.child;
}
