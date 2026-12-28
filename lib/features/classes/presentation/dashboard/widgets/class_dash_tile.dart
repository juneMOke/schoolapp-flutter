import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un chiffre du bandeau : icône et libellé en capitales, valeur qui compte
/// jusqu'à elle, note. [lead] : la première, plus grande et cerclée d'or.
class ClassDashTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final int value;
  final String? note;
  final Color ink;
  final bool lead;

  /// Une tuile qui mène quelque part porte une flèche.
  final VoidCallback? onTap;

  const ClassDashTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.note,
    this.ink = AppColors.kubaBannerOn,
    this.lead = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: lead ? AppColors.clsDashBannerLead : AppColors.kubaBannerTile,
        borderRadius: AppRadius.brLg,
        border: Border.all(
          color: lead
              ? AppColors.clsDashBannerLeadEdge
              : AppColors.calendarBannerTileBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            spacing: AppSpacing.tight,
            children: [
              Icon(
                icon,
                size: AppDimensions.clsDashIcon,
                color: ink == AppColors.kubaBannerOn ? AppColors.orDoux : ink,
              ),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelCaps.copyWith(
                    color: AppColors.kubaBannerOn,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (onTap != null)
                const Icon(
                  Icons.arrow_forward,
                  size: AppDimensions.clsDashIcon,
                  color: AppColors.kubaBannerOnMuted,
                ),
            ],
          ),
          EtCountUp(
            value: value,
            format: formatCount,
            style: AppTypography.headlineLarge.copyWith(
              color: ink,
              fontSize: lead
                  ? AppDimensions.clsDashTileFigureLead
                  : AppDimensions.clsDashTileFigure,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (note case final text?)
            Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.kubaBannerOnMuted,
              ),
            ),
        ],
      ),
    );
    if (onTap == null) return MergeSemantics(child: tile);
    return EtPressable(
      onTap: onTap,
      borderRadius: AppRadius.brLg,
      semanticLabel: [label, formatCount(value), ?note].join(', '),
      child: tile,
    );
  }
}
