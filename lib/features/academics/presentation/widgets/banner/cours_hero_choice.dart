import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/school_calendar/presentation/widgets/agenda/agenda_hero.dart';

/// Un choix du bandeau, en carte : la liste montrée, la période ouverte.
/// Choisie, la carte se remplit d'or ; [dashed] la dit sans contenu.
class CoursHeroChoice extends StatelessWidget {
  final bool selected;
  final bool dashed;
  final VoidCallback onTap;
  final String semantics;

  /// Le contenu, à peindre avec l'encre pleine et l'encre secondaire reçues.
  final Widget Function(BuildContext context, Color ink, Color muted) builder;

  const CoursHeroChoice({
    super.key,
    required this.selected,
    required this.onTap,
    required this.semantics,
    required this.builder,
    this.dashed = false,
  });

  static const _radius = BorderRadius.all(
    Radius.circular(AppDimensions.crsChoiceRadius),
  );

  @override
  Widget build(BuildContext context) {
    final ink = selected ? AppColors.bleuProfond : AppColors.kubaBannerOn;
    final muted = selected
        ? AppColors.crsOnGoldMuted
        : AppColors.kubaBannerOnMuted;
    final outline = dashed && !selected;
    return Semantics(
      button: true,
      selected: selected,
      label: semantics,
      onTap: onTap,
      excludeSemantics: true,
      child: EtPressable(
        onTap: onTap,
        borderRadius: _radius,
        child: CustomPaint(
          foregroundPainter: outline
              ? const DashedRRectPainter(
                  color: AppColors.kubaBannerOnFaint,
                  borderRadius: _radius,
                  strokeWidth: 1,
                )
              : null,
          child: AnimatedContainer(
            duration: etReduceMotion(context)
                ? Duration.zero
                : AppMotion.standard,
            curve: AppMotion.outCurve,
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: AgendaHero.isNarrow(context)
                  ? AppDimensions.agendaTilePadNarrow
                  : AppDimensions.agendaTilePad,
              vertical: AppDimensions.agendaTilePadV,
            ),
            decoration: BoxDecoration(
              color: selected ? AppColors.orDoux : AppColors.agendaHeroTile,
              borderRadius: _radius,
              border: Border.all(
                color: selected
                    ? AppColors.orDoux
                    : outline
                    ? Colors.transparent
                    : AppColors.calendarBannerTileBorder,
              ),
            ),
            child: builder(context, ink, muted),
          ),
        ),
      ),
    );
  }
}
