import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_action.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le haut de la cérémonie : ce qu'on proclame, « 3 / 11 », « Quitter ».
class PalmaresCeremonyTop extends StatelessWidget {
  final String title;
  final String? position;
  final VoidCallback onQuit;

  const PalmaresCeremonyTop({
    super.key,
    required this.title,
    required this.position,
    required this.onQuit,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppDimensions.rdPanelPad,
      vertical: AppDimensions.rdFriseGap,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.orDoux,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.3,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        if (position case final position?) ...[
          Text(
            position,
            style: AppTypography.finance.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
        ],
        KubaBannerAction(
          label: AppLocalizations.of(context)!.rplCeremonyQuit,
          icon: Icons.close_rounded,
          height: pointerTarget(context, AppDimensions.rcvAvatar),
          onPressed: onQuit,
        ),
      ],
    ),
  );
}

/// Le bas : ← , la barre d'avancement qui s'allonge, → en or.
class PalmaresCeremonyBottom extends StatelessWidget {
  final double progress;
  final VoidCallback? onBack;
  final VoidCallback? onNext;

  const PalmaresCeremonyBottom({
    super.key,
    required this.progress,
    required this.onBack,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.all(AppDimensions.rdPanelPad),
      child: Row(
        children: [
          _round(Icons.chevron_left_rounded, l10n.rplCeremonyBack, onBack),
          const SizedBox(width: AppDimensions.rdTilePad),
          Expanded(
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: progress),
              duration: resultsMotion(context)
                  ? AppMotion.standard
                  : Duration.zero,
              curve: AppMotion.outCurve,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: AppDimensions.rpvCeremonyTrack,
                borderRadius: AppRadius.brPill,
                color: AppColors.orDoux,
                backgroundColor: AppColors.rdTileTrack,
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.rdTilePad),
          _round(
            Icons.chevron_right_rounded,
            l10n.rplCeremonyNext,
            onNext,
            gold: true,
          ),
        ],
      ),
    );
  }

  static Widget _round(
    IconData icon,
    String tooltip,
    VoidCallback? onPressed, {
    bool gold = false,
  }) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon, size: AppDimensions.rpvStateIcon),
    style: IconButton.styleFrom(
      fixedSize: const Size.square(AppDimensions.minTouchTarget),
      foregroundColor: gold ? AppColors.bleuProfond : AppColors.kubaBannerOn,
      disabledForegroundColor: AppColors.kubaBannerOnFaint,
      backgroundColor: gold ? AppColors.orDoux : Colors.transparent,
      disabledBackgroundColor: Colors.transparent,
      shape: CircleBorder(
        side: gold && onPressed != null
            ? BorderSide.none
            : const BorderSide(color: AppColors.resultsBannerLine),
      ),
    ),
  );
}
