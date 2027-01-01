import 'dart:async';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// M6 : la pastille « en retard ». Un halo rouge s'en échappe et s'efface,
/// encore et encore ; mouvement réduit : la pastille seule. Entre deux
/// halos, un simple minuteur : l'écran ne se redessine pas.
class AccountLateBadge extends StatefulWidget {
  final Widget child;

  const AccountLateBadge({super.key, required this.child});

  @override
  State<AccountLateBadge> createState() => _AccountLateBadgeState();
}

class _AccountLateBadgeState extends State<AccountLateBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _halo = AnimationController(
    vsync: this,
    duration: AppMotion.alertRing,
  )..addStatusListener(_onStatus);
  Timer? _rest;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (etReduceMotion(context)) {
      _rest?.cancel();
      _rest = null;
      _halo.value = 0;
    } else if (!_halo.isAnimating && _rest == null) {
      _halo.forward(from: 0);
    }
  }

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _rest = Timer(AppMotion.pulse - AppMotion.alertRing, () {
      _rest = null;
      if (mounted) _halo.forward(from: 0);
    });
  }

  @override
  void dispose() {
    _rest?.cancel();
    _halo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _halo,
    child: widget.child,
    builder: (context, child) {
      final t = AppMotion.outCurve.transform(_halo.value);
      final off = _halo.value == 0 || _halo.value == 1;
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.brMd,
          boxShadow: [
            if (!off)
              BoxShadow(
                color: AppColors.error.withValues(alpha: (1 - t) / 4),
                spreadRadius: AppSpacing.sm * t,
              ),
          ],
        ),
        child: child,
      );
    },
  );
}

/// La pastille d'état du compte : fond doux, glyphe de la couleur de l'état.
class AccountStateSquare extends StatelessWidget {
  final IconData icon;
  final Color ink;
  final Color soft;

  const AccountStateSquare({
    super.key,
    required this.icon,
    required this.ink,
    required this.soft,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: AppDimensions.finBillLateBadge,
    height: AppDimensions.finBillLateBadge,
    decoration: BoxDecoration(color: soft, borderRadius: AppRadius.brMd),
    child: Icon(icon, color: ink, size: AppDimensions.kubaBannerActionIcon),
  );
}
