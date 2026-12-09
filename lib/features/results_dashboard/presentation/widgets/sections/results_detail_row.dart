import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/results_dashboard/domain/entities/results_blocks.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_hover.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/widgets/common/results_bits.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une ligne du détail : libellé (taux de réussite dessous), jauge avec le
/// repère du seuil, valeur et chevron quand la ligne mène plus bas.
class ResultsDetailRow extends StatelessWidget {
  final ResultsDetailLine line;
  final double? value;
  final int seuil;
  final bool course;

  /// Libellé, jauge et valeur sur une ligne (maquette) ; sinon la jauge
  /// passe sous le libellé.
  final bool inline;
  final VoidCallback? onTap;

  const ResultsDetailRow({
    super.key,
    required this.line,
    required this.value,
    required this.seuil,
    required this.course,
    required this.inline,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = ResultsFormat.tone(value, seuil);
    final sub = course
        ? (line.tauxReussite == null
              ? null
              : l10n.rtbDetailPassRate(ResultsFormat.whole(line.tauxReussite)))
        : l10n.rtbDetailRankedRate(
            line.elevesClasses,
            ResultsFormat.whole(line.tauxReussite),
          );
    final gauge = _ThresholdGauge(value: value, seuil: seuil, color: color);
    final motion = resultsMotion(context);
    return ResultsHover(
      builder: (context, hovered) => InkWell(
        onTap: onTap,
        hoverColor: AppColors.rtbHoverWash,
        borderRadius: BorderRadius.circular(AppDimensions.rtbCellRadius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.spacingS - AppDimensions.spacingXS / 2,
              horizontal: AppDimensions.spacingXS,
            ),
            child: Row(
              children: [
                if (inline) ...[
                  SizedBox(
                    width: AppDimensions.rtbDetailLabelWidth,
                    child: _label(l10n, sub),
                  ),
                  const SizedBox(width: AppDimensions.spacingM),
                  Expanded(child: gauge),
                ] else
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _label(l10n, sub),
                        const SizedBox(height: AppDimensions.spacingXS),
                        gauge,
                      ],
                    ),
                  ),
                const SizedBox(width: AppDimensions.spacingM),
                Text(
                  value == null ? '—' : '${ResultsFormat.whole(value)} %',
                  style: AppTextStyles.bodyStrong.copyWith(
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (onTap != null)
                  AnimatedSlide(
                    offset: Offset(
                      hovered && motion
                          ? AppDimensions.rtbChevronSlide /
                                AppDimensions.rtbChevronSize
                          : 0,
                      0,
                    ),
                    duration: motion ? AppMotion.fast : Duration.zero,
                    child: Icon(
                      Icons.chevron_right,
                      size: AppDimensions.rtbChevronSize,
                      color: hovered
                          ? AppColors.bleuProfond
                          : AppColors.textMuted,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension on ResultsDetailRow {
  Widget _label(AppLocalizations l10n, String? sub) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Flexible(
            child: Text(
              line.libelle,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyStrong.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
          if (line.meilleure) ...[
            const SizedBox(width: AppDimensions.spacingXS),
            Tooltip(
              message: l10n.rtbDetailBest,
              child: const Icon(
                Icons.circle,
                size: AppDimensions.rtbBestDot,
                color: AppColors.rtbGold,
              ),
            ),
          ],
        ],
      ),
      if (sub != null)
        Text(
          sub,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.caption.copyWith(color: AppColors.textMuted),
        ),
    ],
  );
}

/// Une jauge avec le repère du seuil (un trait vertical gris, maquette).
class _ThresholdGauge extends StatelessWidget {
  final double? value;
  final int seuil;
  final Color color;

  const _ThresholdGauge({
    required this.value,
    required this.seuil,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppDimensions.rtbRankBar,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          ResultsGauge(
            percent: value,
            color: color,
            track: AppColors.surfaceAlt,
            height: AppDimensions.rtbRankBar,
          ),
          // Le repère du seuil, placé en fraction de la largeur : pas de
          // LayoutBuilder (le panneau peut être mesuré par IntrinsicHeight).
          Align(
            alignment: Alignment(2 * seuil / 100 - 1, 0),
            child: const SizedBox(
              width: AppDimensions.rtbRankMarker,
              height: AppDimensions.rtbRankBar,
              child: ColoredBox(color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
