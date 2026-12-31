import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';

/// Une barre partagée entre des montants, chacun à sa couleur.
class PaymentSplitBar extends StatelessWidget {
  final List<(int, Color)> parts;

  const PaymentSplitBar({super.key, required this.parts});

  /// Des centimes vers un `flex` : au dollar près, jamais nul.
  static int _flex(int cents) => (cents / 100).ceil();

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final part in parts)
        if (part.$1 > 0) part,
    ];
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: AppRadius.brPill,
        child: SizedBox(
          height: AppDimensions.payGauge,
          child: shown.isEmpty
              ? const ColoredBox(color: AppColors.gestureNeutralSoft)
              : Row(
                  spacing: 2,
                  children: [
                    for (final (cents, color) in shown)
                      Expanded(
                        flex: _flex(cents),
                        child: ColoredBox(
                          color: color,
                          child: const SizedBox.expand(),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
