import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un chiffre du bandeau, le même sur les trois onglets : icône et libellé en
/// capitales, valeur qui compte jusqu'à elle, note.
class ClassBannerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final num value;
  final String Function(num value) format;
  final String? note;

  /// L'encre du chiffre ; `null` : celle du bandeau, icône dorée.
  final Color? ink;

  /// La première : plus grande et cerclée d'or.
  final bool lead;

  /// Une tuile qui mène quelque part porte une flèche.
  final VoidCallback? onTap;

  /// Elle filtre en ce moment ; `null` : elle ne filtre pas.
  final bool? selected;

  const ClassBannerTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.format = formatCount,
    this.note,
    this.ink,
    this.lead = false,
    this.onTap,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    final chosen = selected ?? false;
    final tile = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: lead || chosen
            ? AppColors.clsDashBannerLead
            : AppColors.kubaBannerTile,
        borderRadius: AppRadius.brLg,
        border: Border.all(
          color: lead || chosen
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
                color: ink ?? AppColors.orDoux,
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
                Icon(
                  chosen ? Icons.check_rounded : Icons.arrow_forward,
                  size: AppDimensions.clsDashIcon,
                  color: chosen
                      ? AppColors.orDoux
                      : AppColors.kubaBannerOnMuted,
                ),
            ],
          ),
          EtCountUp(
            value: value,
            format: format,
            style: AppTypography.headlineLarge.copyWith(
              color: ink ?? AppColors.kubaBannerOn,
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
    final spoken = [label, format(value), ?note].join(', ');
    if (onTap == null) {
      return Semantics(label: spoken, excludeSemantics: true, child: tile);
    }
    return Semantics(
      button: true,
      selected: selected,
      label: spoken,
      onTap: onTap,
      excludeSemantics: true,
      child: EtPressable(
        onTap: onTap,
        borderRadius: AppRadius.brLg,
        child: tile,
      ),
    );
  }
}
