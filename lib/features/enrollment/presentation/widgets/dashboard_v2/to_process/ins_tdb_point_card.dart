import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/to_process/ins_tdb_pulse.dart';

/// Une carte à liseré de couleur (R4) : pastille d'icône, phrase en gras,
/// détail, « Voir … » + flèche. Toute la carte se touche.
///
/// [compact] : la flèche seule, sans libellé (sous 760). [footer] : le pli
/// « Ce qui manque » des dossiers à compléter.
/// La part de la carte que l'action peut prendre au plus.
const double insTdbLinkShare = 0.45;

class InsTdbPointCard extends StatelessWidget {
  final Color tone;
  final Color toneSoft;
  final IconData icon;
  final String title;
  final String detail;
  final String action;
  final bool compact;
  final bool pulse;
  final VoidCallback onTap;
  final Widget? footer;

  /// La largeur de la carte, connue de la grille : l'action en dépend.
  final double width;

  const InsTdbPointCard({
    super.key,
    required this.tone,
    required this.toneSoft,
    required this.icon,
    required this.title,
    required this.detail,
    required this.action,
    required this.compact,
    required this.onTap,
    required this.width,
    this.pulse = false,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final medallion = InsTdbPulse(
      active: pulse,
      color: tone,
      child: Container(
        width: AppDimensions.insTdbPointIcon,
        height: AppDimensions.insTdbPointIcon,
        decoration: BoxDecoration(
          color: toneSoft,
          borderRadius: AppRadius.brSm,
        ),
        child: Icon(icon, size: AppDimensions.insTdbPointGlyph, color: tone),
      ),
    );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: AppTextStyles.bodyStrong.copyWith(
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs / 2),
        Text(
          detail,
          style: AppTextStyles.body.copyWith(
            fontSize: AppDimensions.insTdbPointText,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
    final link = compact
        ? const Icon(
            Icons.arrow_forward,
            size: AppDimensions.insTdbPointGlyph,
            color: AppColors.bleuProfond,
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  action,
                  textAlign: TextAlign.end,
                  style: AppTextStyles.bodyStrong.copyWith(
                    fontSize: AppDimensions.insTdbPointText,
                    color: AppColors.bleuProfond,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(
                Icons.arrow_forward,
                size: AppDimensions.insTdbPointGlyph - 4,
                color: AppColors.bleuProfond,
              ),
            ],
          );
    final body = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md + AppDimensions.insTdbPointAccent,
        AppSpacing.md,
        AppSpacing.md,
        AppSpacing.md,
      ),
      // L'action ne prend jamais plus de 45 % de la carte : sur
      // une carte étroite, son libellé passe à la ligne plutôt que d'écraser
      // la phrase.
      child: Row(
        children: [
          medallion,
          const SizedBox(width: AppSpacing.md),
          Expanded(child: texts),
          const SizedBox(width: AppSpacing.sm),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width * insTdbLinkShare),
            child: link,
          ),
        ],
      ),
    );
    final tappable = Semantics(
      button: true,
      label: '$title. $detail',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTarget,
            ),
            child: body,
          ),
        ),
      ),
    );
    return ResultsLift(
      radius: AppRadius.md.x,
      child: Material(
        color: AppColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.brMd,
          side: BorderSide(
            color: footer == null
                ? AppColors.border
                : tone.withValues(alpha: AppDimensions.insTdbFoldBorderAlpha),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          // La carte prend la hauteur de sa voisine : le survol la couvre toute.
          fit: StackFit.passthrough,
          children: [
            if (footer case final footer?)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [tappable, footer],
              )
            else
              tappable,
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: AppDimensions.insTdbPointAccent,
              child: ColoredBox(color: tone),
            ),
          ],
        ),
      ),
    );
  }
}
