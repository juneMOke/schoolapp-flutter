import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/presence/domain/presence_schedule.dart';
import 'package:school_app_flutter/core/presence/presentation/presence_labels.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/on_dark_ink_well.dart';
import 'package:school_app_flutter/core/widgets/touch_target.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un bouton d'icône du bandeau : flèche de jour (carré) ou « Marquer les
/// restants présents » (rond).
class RegisterBannerButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final bool round;

  const RegisterBannerButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.round = false,
  });

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: AppDimensions.minTouchTarget,
    child: IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      color: AppColors.kubaBannerOn,
      disabledColor: AppColors.kubaBannerOnFaint,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.kubaBannerTile,
        disabledBackgroundColor: Colors.transparent,
        side: const BorderSide(color: AppColors.kubaBannerOnFaint),
        shape: round
            ? const CircleBorder()
            : const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
      ),
    ),
  );
}

/// La date longue ; la toucher ouvre le calendrier.
class RegisterDayButton extends StatelessWidget {
  /// `YYYY-MM-DD`.
  final String day;

  /// `null` : le jour se lit seulement.
  final VoidCallback? onPick;

  const RegisterDayButton({super.key, required this.day, required this.onPick});

  @override
  Widget build(BuildContext context) {
    final text = PresenceLabels.longDay(MaterialLocalizations.of(context), day);
    return Semantics(
      button: onPick != null,
      child: Tooltip(
        message: AppLocalizations.of(context)!.presenceMarkPickDay,
        child: OnDarkInkWell(
          onTap: onPick,
          borderRadius: AppRadius.brSm,
          child: TouchTarget(
            child: Text(
              text.isEmpty ? text : text[0].toUpperCase() + text.substring(1),
              style: AppTypography.titleLarge.copyWith(
                fontSize: AppDimensions.hrPresRegDayFont,
                color: AppColors.kubaBannerOn,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// « Début 07:30 · tolérance 10 min ». Avec [onTap], la roue dit que les
/// réglages s'ouvrent ; sans, l'horaire se lit.
class RegisterSchedulePill extends StatelessWidget {
  final PresenceSchedule schedule;
  final VoidCallback? onTap;

  const RegisterSchedulePill({super.key, required this.schedule, this.onTap});

  @override
  Widget build(BuildContext context) {
    final onTap = this.onTap;
    final pill = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.kubaBannerTile,
        borderRadius: AppRadius.brPill,
        border: Border.all(color: AppColors.kubaBannerOnFaint),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.sm,
        children: [
          const Icon(
            Icons.wb_twilight,
            size: AppSpacing.lg,
            color: AppColors.orDoux,
          ),
          Flexible(
            child: Text(
              AppLocalizations.of(context)!.presenceMarkSettingsPill(
                schedule.start.wire,
                schedule.toleranceMinutes,
              ),
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.kubaBannerOn,
              ),
            ),
          ),
          if (onTap != null)
            const Icon(
              Icons.settings_outlined,
              size: AppSpacing.lg,
              color: AppColors.kubaBannerOn,
            ),
        ],
      ),
    );
    if (onTap == null) return pill;
    return OnDarkInkWell(
      onTap: onTap,
      borderRadius: AppRadius.brPill,
      child: TouchTarget(child: pill),
    );
  }
}
