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
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';

/// Le bandeau des écrans d'évaluation : retour, tuile (classe ou type), titre,
/// une ligne de repères, l'action à droite, puis les choix de la page.
class CoursHero extends StatelessWidget {
  /// Le retour à l'écran d'avant ; nul : la page est la première.
  final (String, VoidCallback)? back;
  final Widget? leading;
  final String eyebrow;
  final String title;

  /// Des [CoursHeroMeta] et [CoursHeroBadge].
  final List<Widget> meta;
  final Widget? action;
  final List<Widget> blocks;

  const CoursHero({
    super.key,
    required this.eyebrow,
    required this.title,
    this.back,
    this.leading,
    this.meta = const [],
    this.action,
    this.blocks = const [],
  });

  @override
  Widget build(BuildContext context) {
    final narrow = AgendaHero.isNarrow(context);
    final stacked =
        MediaQuery.sizeOf(context).width <
        MediaQuery.textScalerOf(
          context,
        ).scale(AppBreakpoints.agendaHeroActionRowMin);
    return EtRiseIn(
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: AppRadius.brCard,
          boxShadow: AppElevation.shadowPop,
        ),
        child: KubaBanner(
          goldFilet: true,
          stripe: false,
          side: narrow ? AppSpacing.lg : AppDimensions.agendaHeroSide,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (back case (final label, final onTap))
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: onTap,
                    icon: const Icon(
                      Icons.arrow_back_rounded,
                      size: AppDimensions.agendaActionIcon,
                    ),
                    label: Text(label),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.kubaBannerOn,
                      textStyle: AppTypography.resultsBannerControl,
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.md,
                      ),
                      minimumSize: const Size(0, AppDimensions.minTouchTarget),
                    ),
                  ),
                )
              else
                const SizedBox(height: AppSpacing.xs),
              if (stacked && leading != null) ...[
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: leading,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!stacked && leading != null) ...[
                    leading!,
                    const SizedBox(width: AppSpacing.md),
                  ],
                  Expanded(child: _head(narrow)),
                  if (!stacked && action != null) ...[
                    const SizedBox(width: AppSpacing.lg),
                    action!,
                  ],
                ],
              ),
              if (stacked && action != null) ...[
                const SizedBox(height: AppSpacing.md),
                action!,
              ],
              for (final block in blocks) ...[
                const SizedBox(height: AppSpacing.lg - 2),
                block,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _head(bool narrow) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        eyebrow,
        style: AppTypography.resultsBannerControl.copyWith(
          color: AppColors.orDoux,
        ),
      ),
      const SizedBox(height: AppSpacing.xs / 2),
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
      if (meta.isNotEmpty) ...[
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.lg - 2,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: meta,
        ),
      ],
    ],
  );
}

/// Un repère du bandeau : une icône et quelques mots.
class CoursHeroMeta extends StatelessWidget {
  final IconData icon;
  final String text;

  const CoursHeroMeta(this.icon, this.text, {super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.tight,
    children: [
      Icon(
        icon,
        size: AppDimensions.crsMetaIcon,
        color: AppColors.kubaBannerOnMuted,
      ),
      Flexible(
        child: Text(
          text,
          style: AppTypography.resultsBannerText.copyWith(
            color: AppColors.kubaBannerOn,
          ),
        ),
      ),
    ],
  );
}
