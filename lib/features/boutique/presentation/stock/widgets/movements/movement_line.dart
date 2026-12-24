import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_hover_lift.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_movement.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/stock_movement_text.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/widgets/stock_pill.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Un mouvement sur la frise : icône ronde, carte, quantité signée.
class MovementLine extends StatelessWidget {
  final StockMovement movement;
  final String currency;
  final Map<String, String> levelNames;
  final bool first;
  final bool last;

  const MovementLine({
    super.key,
    required this.movement,
    required this.currency,
    required this.levelNames,
    required this.first,
    required this.last,
  });

  @override
  Widget build(BuildContext context) {
    final (icon, tone) = StockMovementText.look(movement.kind);
    return Stack(
      children: [
        // Le trait relie les pastilles, sans dépasser la première ni la
        // dernière.
        if (!first || !last)
          PositionedDirectional(
            start: AppDimensions.boutiqueStockTimelineDot / 2,
            top: 0,
            bottom: 0,
            width: 1,
            child: Column(
              children: [
                for (final drawn in [!first, !last])
                  Expanded(
                    child: ColoredBox(
                      color: AppColors.border.withValues(alpha: drawn ? 1 : 0),
                      child: const SizedBox.expand(),
                    ),
                  ),
              ],
            ),
          ),
        Row(
          children: [
            Container(
              width: AppDimensions.boutiqueStockTimelineDot,
              height: AppDimensions.boutiqueStockTimelineDot,
              decoration: BoxDecoration(
                color: tone.soft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.surfaceRaised,
                  width: AppDimensions.boutiqueStockFieldRing,
                ),
              ),
              child: Icon(
                icon,
                size: AppDimensions.finFeesEditIcon,
                color: tone.strong,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: EtHoverLift(
                  borderRadius: AppRadius.brMd,
                  builder: (context, hovered) => _card(context, hovered),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _card(BuildContext context, bool hovered) {
    final l10n = AppLocalizations.of(context)!;
    final delta = movement.delta;
    final detail = StockMovementText.detail(
      movement,
      currency: currency,
      levelNames: levelNames,
      l10n: l10n,
    );
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppDimensions.finFeesMarkerGap,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: hovered ? AppColors.finFeesButtonBorder : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movement.label,
                  style: AppTypography.titleSmall.copyWith(
                    color: AppColors.financeInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: StockMovementText.kind(movement.kind, l10n),
                        style: TextStyle(
                          color: StockMovementText.look(
                            movement.kind,
                          ).$2.strong,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (detail.isNotEmpty) TextSpan(text: ' · $detail'),
                    ],
                  ),
                  style: AppTypography.finance.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                if (movement.anomaly != null)
                  Text(
                    l10n.boutiqueStockAnomaly,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.gestureWarn,
                    ),
                  ),
              ],
            ),
          ),
          if (delta != null) ...[
            const SizedBox(width: AppSpacing.sm),
            StockPill(
              label: delta == 0
                  ? l10n.boutiqueStockMatches
                  : BoutiqueStockText.signed(delta),
              tone: delta < 0 ? EtTone.danger : EtTone.ok,
            ),
          ],
        ],
      ),
    );
  }
}
