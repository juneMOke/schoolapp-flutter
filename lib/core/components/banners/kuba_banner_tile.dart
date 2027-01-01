import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un chiffre d'un `KubaBanner` : son libellé, une valeur par ligne (une
/// devise par ligne), et une ligne de détail facultative.
class KubaBannerTile extends StatelessWidget {
  final String label;
  final List<String> values;

  /// `null` : pas de ligne de détail.
  final String? detail;
  final Color valueColor;

  /// Une tuile de texte plutôt que de chiffre (le calendrier scolaire :
  /// « P4 · 2e semestre », « Examens du 2e semestre ») : libellé en
  /// petites capitales, valeur à 14 qui passe à la ligne, détail en petit.
  /// Faux par défaut.
  final bool dense;

  /// Options du compte de l'Encaissement v2, désactivées par défaut :
  /// une bande colorée à gauche ([edge]), une icône et une couleur devant le
  /// libellé ([icon], [labelColor]), et une valeur dessinée par l'appelant
  /// ([valueBuilder] : un montant qui défile, une devise nulle estompée).
  final Color? edge;
  final IconData? icon;
  final Color? labelColor;
  final Widget Function(int index, TextStyle style)? valueBuilder;

  /// Libellé et détail à 11, marges serrées (compte de l'élève). Faux par
  /// défaut.
  final bool compact;

  const KubaBannerTile({
    super.key,
    required this.label,
    required this.values,
    this.detail,
    this.valueColor = AppColors.kubaBannerOn,
    this.dense = false,
    this.edge,
    this.icon,
    this.labelColor,
    this.valueBuilder,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (dense) return _dense();
    final muted = (compact ? AppTypography.labelSmall : AppTypography.bodySmall)
        .copyWith(
          fontWeight: FontWeight.w400,
          color: AppColors.kubaBannerOnMuted,
        );
    final labelStyle = labelColor == null
        ? muted
        : muted.copyWith(color: labelColor, fontWeight: FontWeight.w600);
    final valueStyle = AppTypography.titleLarge.copyWith(
      color: valueColor,
      fontWeight: FontWeight.w800,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final body = Padding(
      padding: compact
          ? const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + AppSpacing.xs / 2,
            )
          : const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon case final icon?) ...[
                Icon(
                  icon,
                  size: AppTypography.bodySmall.fontSize,
                  color: labelStyle.color,
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: labelStyle,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? AppSpacing.xs / 2 : AppSpacing.xs),
          for (var i = 0; i < values.length; i++)
            // Un montant ne se coupe jamais : il rétrécit plutôt.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child:
                  valueBuilder?.call(i, valueStyle) ??
                  Text(values[i], style: valueStyle),
            ),
          if (detail case final detail?)
            Text(
              detail,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: muted,
            ),
        ],
      ),
    );
    return Container(
      decoration: BoxDecoration(
        color: AppColors.kubaBannerTile,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.kubaBannerOnFaint),
      ),
      child: edge == null
          ? body
          // La bande se peint dans le contenu rogné : un bord de couleurs
          // différentes ne se combine pas avec un rayon.
          : ClipRRect(
              borderRadius: AppRadius.brMd,
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: compact
                            ? AppDimensions.finFeesMarkerFiletInset
                            : 0,
                      ),
                      child: ColoredBox(
                        color: edge!,
                        child: const SizedBox(
                          width: AppDimensions.kubaBannerTileEdge,
                        ),
                      ),
                    ),
                    Expanded(child: body),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _dense() => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.md,
      vertical: AppSpacing.md - AppSpacing.xs / 2,
    ),
    decoration: BoxDecoration(
      color: AppColors.kubaBannerTile,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.kubaBannerOnFaint),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.labelCaps.copyWith(
            color: AppColors.kubaBannerOnMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final value in values)
          Text(
            value,
            style: AppTypography.titleSmall.copyWith(color: valueColor),
          ),
        if (detail case final detail?) ...[
          const SizedBox(height: AppSpacing.xs / 2),
          Text(
            detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.kubaBannerOnMuted,
            ),
          ),
        ],
      ],
    ),
  );
}
