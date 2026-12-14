import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';

/// Le sur-titre or, en capitales espacées.
class InsTdbOvertitle extends StatelessWidget {
  final String text;

  const InsTdbOvertitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: AppTextStyles.badge.copyWith(
      color: AppColors.orDoux,
      letterSpacing: AppDimensions.enrollmentBannerOvertitleSpacing,
    ),
  );
}

/// « 468 élèves inscrits » : le nombre en sans-serif tabulaire (une donnée,
/// pas un titre), l'unité en Lora, alignés sur la ligne de base.
class InsTdbHeadcount extends StatelessWidget {
  final int total;
  final String unit;
  final bool compact;

  const InsTdbHeadcount({
    super.key,
    required this.total,
    required this.unit,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.end,
    spacing: AppSpacing.md,
    children: [
      ResultsCount(
        value: total.toDouble(),
        format: (v) => formatCount(v),
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: compact
              ? AppDimensions.enrollmentBannerHeadcountCompact
              : AppDimensions.enrollmentBannerHeadcount,
          fontWeight: FontWeight.w700,
          height: 1,
          letterSpacing: -1,
          color: AppColors.kubaBannerOn,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      Padding(
        // L'unité s'assoit sur la ligne de base du nombre, pas sur son pied.
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Text(
          unit,
          style: AppTextStyles.totalAmountLora.copyWith(
            fontSize: compact
                ? AppDimensions.enrollmentBannerUnitCompact
                : AppDimensions.enrollmentBannerUnit,
            color: AppColors.kubaBannerOn,
          ),
        ),
      ),
    ],
  );
}

/// Une pastille claire du bandeau : « **+13** aujourd'hui », ou la date.
class InsTdbPill extends StatelessWidget {
  final String text;

  /// La partie en gras, au début du texte (« +13 »).
  final String? strong;
  final IconData? icon;

  const InsTdbPill({super.key, required this.text, this.strong, this.icon});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.caption.copyWith(color: AppColors.kubaBannerOn);
    final lead = strong;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.kubaBannerTile,
        border: Border.all(color: AppColors.calendarBannerTileBorder),
        borderRadius: AppRadius.brPill,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: AppDimensions.detailMiniIconSize,
                color: AppColors.orDoux,
              ),
              const SizedBox(width: AppSpacing.xs),
            ],
            Flexible(
              child: Text.rich(
                TextSpan(
                  children: [
                    if (lead != null)
                      TextSpan(
                        text: lead,
                        style: style.copyWith(fontWeight: FontWeight.w700),
                      ),
                    TextSpan(
                      text: lead != null && text.startsWith(lead)
                          ? text.substring(lead.length)
                          : text,
                    ),
                  ],
                ),
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Une jauge claire : libellé et pourcentage, barre, sous-titre.
class InsTdbGauge extends StatelessWidget {
  final String label;
  final int percent;

  /// Le pourcentage écrit, pour chaque valeur du compteur qui monte.
  final String Function(int value) percentText;
  final String detail;
  final Color color;

  /// Fenêtre basse : le sous-titre se tait.
  final bool dense;

  const InsTdbGauge({
    super.key,
    required this.label,
    required this.percent,
    required this.percentText,
    required this.detail,
    required this.color,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.kubaBannerTile,
      border: Border.all(color: AppColors.calendarBannerTileBorder),
      borderRadius: AppRadius.brCard,
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.body.copyWith(
                    fontSize: AppDimensions.enrollmentBannerGaugeLabel,
                    color: AppColors.kubaBannerOnMuted,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              ResultsCount(
                value: percent.toDouble(),
                format: (v) => percentText(v.round()),
                style: AppTextStyles.bodyStrong.copyWith(
                  fontSize: AppDimensions.enrollmentBannerPercent,
                  height: 1,
                  color: AppColors.kubaBannerOn,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ResultsGauge(
            percent: percent.toDouble(),
            color: color,
            track: AppColors.kubaBannerOnFaint,
            height: AppDimensions.enrollmentBannerGauge,
          ),
          if (!dense) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              detail,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.kubaBannerOnMuted,
              ),
            ),
          ],
        ],
      ),
    ),
  );
}
