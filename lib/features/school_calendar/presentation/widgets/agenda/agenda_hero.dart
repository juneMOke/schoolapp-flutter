import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner.dart';
import 'package:school_app_flutter/core/components/motion/et_rise_in.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_elevation.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le bandeau des trois écrans d'Agenda & Horaires : sur-titre or, titre à
/// empattement et une phrase, l'action à droite (dessous au téléphone), un
/// trait, puis les blocs de la page (ligne d'état, tuiles).
class AgendaHero extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;

  /// L'action du haut : « Nouveau calendrier », « Tous les calendriers ».
  final Widget? action;
  final List<Widget> blocks;

  const AgendaHero({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.action,
    this.blocks = const [],
  });

  /// La disposition étroite se mesure sur la fenêtre, comme dans Résultats.
  static bool isNarrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width < AppBreakpoints.detailCompactMax;

  @override
  Widget build(BuildContext context) {
    final narrow = isNarrow(context);
    final side = narrow ? AppSpacing.lg : AppDimensions.agendaHeroSide;
    return EtRiseIn(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: AppRadius.brCard,
          boxShadow: AppElevation.shadowPop,
        ),
        child: KubaBanner(
          side: side,
          // La lueur passe sous le contenu : un bouton blanc reste blanc.
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                top: -AppSpacing.lg,
                end: -side,
                width: AppDimensions.agendaHeroGlow,
                height: AppDimensions.agendaHeroGlow,
                child: const _Glow(),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!narrow)
                    const SizedBox(height: AppDimensions.agendaHeroTop),
                  _top(context, narrow),
                  if (blocks.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    const Divider(height: 1, color: AppColors.agendaHeroRule),
                  ],
                  for (final block in blocks) ...[
                    const SizedBox(height: AppSpacing.lg - 1),
                    block,
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// L'action ne passe sous le titre qu'au téléphone : à 600, elle tient à
  /// côté.
  Widget _top(BuildContext context, bool narrow) {
    final head = _Head(
      eyebrow: eyebrow,
      title: title,
      subtitle: subtitle,
      narrow: narrow,
    );
    final action = this.action;
    if (action == null) return head;
    if (MediaQuery.sizeOf(context).width <
        AppBreakpoints.agendaHeroActionRowMin) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          head,
          const SizedBox(height: AppSpacing.md),
          action,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: head),
        const SizedBox(width: AppSpacing.lg),
        action,
      ],
    );
  }
}

class _Head extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;
  final bool narrow;

  const _Head({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.narrow,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow.toUpperCase(),
        style: AppTypography.eyebrow.copyWith(color: AppColors.orDoux),
      ),
      const SizedBox(height: AppSpacing.xs),
      Semantics(
        header: true,
        child: Text(
          title,
          style:
              (narrow
                      ? AppTypography.rdHeroTitleCompact
                      : AppTypography.rdHeroTitle)
                  .copyWith(color: AppColors.kubaBannerOn),
        ),
      ),
      if (subtitle case final text?) ...[
        const SizedBox(height: AppSpacing.sm - 1),
        Text(
          text,
          style: AppTypography.resultsBannerText.copyWith(
            color: AppColors.kubaBannerOnMuted,
          ),
        ),
      ],
    ],
  );
}

/// La lueur terre cuite du coin haut droit.
class _Glow extends StatelessWidget {
  const _Glow();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: Alignment(0.3, -0.5),
        radius: 0.6,
        colors: [AppColors.agendaHeroGlow, AppColors.agendaHeroGlowEnd],
      ),
    ),
  );
}
