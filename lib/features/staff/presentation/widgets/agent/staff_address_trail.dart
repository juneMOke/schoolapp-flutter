import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le code postal déduit du quartier, et le chemin choisi : « Kinshasa ›
/// Funa › Kalamu › Matonge ».
class StaffAddressTrail extends StatelessWidget {
  /// « Matonge (1014070) », tel que le référentiel l'écrit.
  final String neighborhoodDisplay;
  final List<String> parts;

  const StaffAddressTrail({
    super.key,
    required this.neighborhoodDisplay,
    required this.parts,
  });

  static final RegExp _code = RegExp(r'\((\d+)\)\s*$');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final code = _code.firstMatch(neighborhoodDisplay)?.group(1);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Wrap(
        spacing: AppSpacing.gridGap,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: const BoxDecoration(
              color: AppColors.bleuArdoiseSoft,
              borderRadius: AppRadius.brPill,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.place_outlined,
                  size: 14,
                  color: AppColors.bleuArdoise,
                ),
                const SizedBox(width: AppSpacing.tight),
                Flexible(
                  child: Text(
                    code == null
                        ? l10n.hrAgentPostalCodeNone
                        : l10n.hrAgentPostalCode(code),
                    style: AppTypography.labelMedium.copyWith(
                      color: AppColors.bleuArdoise,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Text(
            parts.where((part) => part.isNotEmpty).join(' › '),
            style: AppTypography.bodySmall.copyWith(
              color: AppColors.textMutedAa,
            ),
          ),
        ],
      ),
    );
  }
}
