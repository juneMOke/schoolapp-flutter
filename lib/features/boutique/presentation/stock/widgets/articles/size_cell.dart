import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une taille sur la carte : son nom, ce qui est disponible, une jauge (pleine
/// à quatre fois le seuil d'alerte) et ce qui est réservé. Sous la souris,
/// elle monte de 2 dp (M3).
class SizeCell extends StatefulWidget {
  final BoutiqueArticle article;

  /// `null` : l'article n'a pas de tailles.
  final String? size;
  final StockLevel level;

  const SizeCell({
    super.key,
    required this.article,
    required this.size,
    required this.level,
  });

  @override
  State<SizeCell> createState() => _SizeCellState();
}

class _SizeCellState extends State<SizeCell> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final level = widget.level;
    final threshold = widget.article.alertThreshold;
    final state = level.stateFor(threshold);
    final tone = StockPill.toneOf(state);
    final alert = state == StockState.outOfStock || state == StockState.low;
    final size = widget.size;
    final up = _hover && !etReduceMotion(context);
    final full =
        (threshold < 1 ? 1 : threshold) *
        AppDimensions.boutiqueStockGaugeFloors;
    Widget line(String text, TextStyle style) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1, style: style),
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: etDuration(context, AppMotion.fast),
        curve: AppMotion.easeOut,
        transform: Matrix4.translationValues(
          0,
          up ? -AppDimensions.boutiqueStockCellLift : 0,
          0,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.boutiqueStockCellPad,
          vertical: AppSpacing.tight,
        ),
        decoration: BoxDecoration(
          color: alert ? tone.soft : AppColors.finBillCostWash,
          borderRadius: AppRadius.brSm,
          border: Border.all(
            color: alert ? tone.soft : AppColors.finBillCardBorder,
          ),
          boxShadow: [
            BoxShadow(
              color: _hover
                  ? AppColors.motionLiftShadow
                  : AppColors.motionLiftShadowNone,
              blurRadius: AppSpacing.sm,
              offset: const Offset(0, AppDimensions.boutiqueStockCellLift),
            ),
          ],
        ),
        child: Column(
          children: [
            if (size != null)
              line(
                articleSizeText(l10n, size),
                AppTypography.labelSmall.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            line(
              '${level.available}',
              AppTypography.titleMedium.copyWith(
                color: tone.strong,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            const SizedBox(height: AppDimensions.finFeesPillPadV),
            _Gauge(
              part: (level.available / full).clamp(0, 1).toDouble(),
              color: tone.strong,
            ),
            if (level.reserved > 0) ...[
              const SizedBox(height: AppDimensions.finFeesPillPadV),
              line(
                l10n.boutiqueStockCellReserved(level.reserved),
                AppTypography.labelSmall.copyWith(
                  color: AppColors.gestureWarn,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// La jauge se remplit de gauche à droite à l'arrivée (M1).
class _Gauge extends StatelessWidget {
  final double part;
  final Color color;

  const _Gauge({required this.part, required this.color});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: AppRadius.brPill,
    child: SizedBox(
      height: AppDimensions.boutiqueStockGauge,
      width: double.infinity,
      child: ColoredBox(
        color: AppColors.finFeesTrack,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: part),
          duration: etDuration(context, AppMotion.emphasis),
          curve: AppMotion.easeOut,
          builder: (context, value, _) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: value,
            child: ColoredBox(color: color),
          ),
        ),
      ),
    ),
  );
}
