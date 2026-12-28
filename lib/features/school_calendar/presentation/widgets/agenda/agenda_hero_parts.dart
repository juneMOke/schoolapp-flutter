import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// L'anneau du bandeau : l'avancement de l'année, ou les heures placées. Or
/// tant que ce n'est pas fini, vert une fois plein.
class AgendaRing extends StatelessWidget {
  /// De 0 à 100.
  final int percent;
  final String label;
  final String semantics;

  const AgendaRing({
    super.key,
    required this.percent,
    required this.label,
    required this.semantics,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    label: semantics,
    excludeSemantics: true,
    child: Stack(
      alignment: Alignment.center,
      children: [
        ResultsRing(
          fraction: percent / 100,
          size: AppDimensions.agendaRing,
          stroke: AppDimensions.agendaRingStroke,
          color: AppColors.agendaHeroRing,
          completeColor: AppColors.agendaHeroRingDone,
          track: AppColors.agendaHeroTrack,
        ),
        SizedBox(
          width: AppDimensions.agendaRing - 2 * AppDimensions.agendaRingStroke,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.kubaBannerOn,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

/// Le ton d'une pastille d'état du bandeau.
enum AgendaPillTone { live, draft, neutral }

/// « En vigueur », « Publié », « Brouillon », « Cadre national intégré ».
class AgendaHeroPill extends StatelessWidget {
  final String label;
  final AgendaPillTone tone;
  final IconData? icon;

  const AgendaHeroPill(
    this.label, {
    super.key,
    this.tone = AgendaPillTone.neutral,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final (fill, border) = switch (tone) {
      AgendaPillTone.live => (
        AppColors.calendarHeroLiveFill,
        AppColors.calendarHeroLiveBorder,
      ),
      AgendaPillTone.draft => (
        AppColors.agendaHeroLead,
        AppColors.agendaHeroLeadBorder,
      ),
      AgendaPillTone.neutral => (
        AppColors.agendaHeroTile,
        AppColors.agendaHeroTile,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md - AppSpacing.xs / 2,
        vertical: AppSpacing.xs / 2 + 1,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: AppRadius.brPill,
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.tight,
        children: [
          if (icon case final icon?)
            Icon(
              icon,
              size: AppDimensions.agendaTileIcon,
              color: AppColors.orDoux,
            ),
          Flexible(
            child: Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.kubaBannerOn,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Un bouton du bandeau : blanc (« Nouveau calendrier », « Tous les
/// calendriers ») ou voilé (« Ouvrir le calendrier »), coins doux.
class AgendaHeroAction extends StatelessWidget {
  final String label;
  final IconData? icon;

  /// Une icône après le libellé (la flèche de « Ouvrir le calendrier »).
  final IconData? trailing;

  /// Grisé quand `null`.
  final VoidCallback? onPressed;
  final bool veiled;

  const AgendaHeroAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailing,
    this.veiled = false,
  });

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      backgroundColor: veiled
          ? AppColors.calendarBannerVeil
          : AppColors.surfaceRaised,
      foregroundColor: veiled ? AppColors.kubaBannerOn : AppColors.bleuProfond,
      disabledBackgroundColor: AppColors.calendarBannerVeil,
      disabledForegroundColor: AppColors.kubaBannerOnFaint,
      minimumSize: const Size(0, AppDimensions.agendaActionHeight),
      tapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.brMd,
        side: veiled
            ? const BorderSide(color: AppColors.calendarBannerVeilBorder)
            : BorderSide.none,
      ),
      textStyle: AppTypography.resultsBannerControl,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.sm,
      children: [
        if (icon case final icon?)
          Icon(icon, size: AppDimensions.agendaActionIcon),
        Flexible(child: Text(label)),
        if (trailing case final icon?)
          Icon(icon, size: AppDimensions.agendaActionIcon),
      ],
    ),
  );
}
