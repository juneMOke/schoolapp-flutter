import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_flash_halo.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';

/// Un élément que l'on peut « retrouver » (M3) : quand [haloId] change (et
/// n'est pas nul), la page y défile doucement puis il reçoit le halo terre
/// cuite deux fois. Mouvement réduit : saut direct, pas de halo.
class FinFeesFindTarget extends StatefulWidget {
  final Object? haloId;
  final BorderRadius borderRadius;
  final Widget child;

  const FinFeesFindTarget({
    super.key,
    required this.haloId,
    required this.borderRadius,
    required this.child,
  });

  @override
  State<FinFeesFindTarget> createState() => _FinFeesFindTargetState();
}

class _FinFeesFindTargetState extends State<FinFeesFindTarget> {
  @override
  void initState() {
    super.initState();
    if (widget.haloId != null) _reveal();
  }

  @override
  void didUpdateWidget(FinFeesFindTarget old) {
    super.didUpdateWidget(old);
    if (widget.haloId != null && widget.haloId != old.haloId) _reveal();
  }

  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduce = etReduceMotion(context);
      Scrollable.ensureVisible(
        context,
        alignment: AppDimensions.finFeesFindAlignment,
        duration: reduce ? Duration.zero : AppMotion.travel,
        curve: AppMotion.travelCurve,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    if (etReduceMotion(context)) return widget.child;
    return EtHalo(
      haloId: widget.haloId,
      borderRadius: widget.borderRadius,
      child: widget.child,
    );
  }
}
