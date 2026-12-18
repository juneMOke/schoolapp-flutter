import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_feedback.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le bandeau rouge d'un refus (R3) : il tremble à chaque essai (M5) et
/// s'annonce aux lecteurs d'écran.
class FeeEditorAlert extends StatelessWidget {
  final String message;
  final String? incident;
  final int attempt;

  const FeeEditorAlert({
    super.key,
    required this.message,
    required this.attempt,
    this.incident,
  });

  @override
  Widget build(BuildContext context) {
    final incident = this.incident;
    return EtShake(
      attempt: attempt,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.finFeesDueSoft,
            borderRadius: AppRadius.brMd,
            border: Border.all(color: AppColors.finFeesDueBorder),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: AppDimensions.finFeesMarkerIcon,
                color: AppColors.finFeesDueInk,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message,
                      style: AppTypography.bodyMedium.copyWith(
                        color: AppColors.finFeesDueInk,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (incident != null)
                      Text(
                        incident,
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.finFeesDueInk,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
