import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/dashboard_tones.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_look.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Masquer les désactivés ({n}) » (v2.2, R16, img20-22) : une pilule avec
/// son interrupteur. Activé, le curseur glisse à droite et la piste passe au
/// bleu ardoise (M10, 200 ms) ; mouvement réduit : bascule immédiate.
class FeHideDeactivatedToggle extends StatelessWidget {
  final bool value;

  /// Le nombre de désactivés, rappelé entre parenthèses.
  final int count;
  final ValueChanged<bool> onChanged;

  /// Téléphone : toute la largeur (img22).
  final bool expand;

  const FeHideDeactivatedToggle({
    super.key,
    required this.value,
    required this.count,
    required this.onChanged,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final duration = resultsMotion(context)
        ? AppMotion.standard
        : Duration.zero;
    final ink = value ? AppColors.bleuArdoise : AppColors.border;
    const inset =
        (AppDimensions.feToggleTrackHeight - AppDimensions.feToggleThumb) / 2;
    final track = AnimatedContainer(
      duration: duration,
      curve: AppMotion.outCurve,
      width: AppDimensions.feToggleTrackWidth,
      height: AppDimensions.feToggleTrackHeight,
      padding: const EdgeInsets.all(inset),
      decoration: BoxDecoration(
        color: value ? AppColors.bleuArdoise : AppColors.surfaceAlt,
        borderRadius: AppRadius.brPill,
        border: Border.all(color: ink),
      ),
      child: AnimatedAlign(
        duration: duration,
        curve: AppMotion.outCurve,
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Container(
          width: AppDimensions.feToggleThumb,
          height: AppDimensions.feToggleThumb,
          decoration: const BoxDecoration(
            color: AppColors.surfaceRaised,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
    final label = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: l10n.feHideDeactivated,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const TextSpan(text: ' '),
          TextSpan(
            text: l10n.feHideDeactivatedCount(count),
            style: const TextStyle(color: AppColors.textMuted),
          ),
        ],
      ),
      style: AppTypography.bodySmall.copyWith(color: AppColors.textPrimary),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    return Semantics(
      toggled: value,
      button: true,
      child: Material(
        color: value
            ? DashboardTones.teinte(AppColors.bleuArdoise, feSoftPercent ~/ 2)
            : AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brPill,
          side: BorderSide(color: ink),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onChanged(!value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  track,
                  const SizedBox(width: AppSpacing.sm),
                  const Icon(
                    Icons.person_remove_outlined,
                    size: AppDimensions.feToggleTrackHeight,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Flexible(child: label),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
