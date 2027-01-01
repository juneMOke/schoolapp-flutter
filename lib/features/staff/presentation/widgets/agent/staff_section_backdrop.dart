import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';

/// Le fond prend la teinte de la section ouverte (M2), en haut à droite.
class StaffSectionBackdrop extends StatelessWidget {
  final int step;

  /// Une teinte devinée, pas un aplat : les cartes restent devant.
  static const double _veil = 0.5;

  const StaffSectionBackdrop({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    final tint = StaffStepStyle.of(step).soft;
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedContainer(
          duration: etDuration(context, AppMotion.slideIn),
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topRight,
              radius: 1,
              colors: [
                tint.withValues(alpha: _veil),
                tint.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
