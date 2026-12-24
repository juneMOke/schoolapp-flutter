import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « PROVISOIRE », en travers de la liste : le même filigrane que sur le
/// papier (R5). Décoratif : l'état est déjà écrit dans le bandeau.
class PalmaresWatermark extends StatelessWidget {
  const PalmaresWatermark({super.key});

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: ExcludeSemantics(
      child: IgnorePointer(
        child: ClipRect(
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Transform.rotate(
                angle: AppDimensions.rpvWatermarkAngle,
                child: Text(
                  AppLocalizations.of(context)!.rpvWatermark,
                  textScaler: TextScaler.noScaling,
                  style: AppTypography.rdRateFigure.copyWith(
                    fontSize: AppDimensions.rpvWatermark,
                    letterSpacing: AppDimensions.rpvWatermarkSpacing,
                    color: AppColors.rpvWatermark,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
