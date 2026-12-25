import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_count_up.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_tiles.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_register_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une tuile du bandeau (R2) : un compteur **et** un filtre. Active : fond
/// plus clair, bord or, coche ; au repos, une flèche.
class ExpenseHeroTile extends StatefulWidget {
  final ExpenseTile tile;
  final ExpenseTileTotals? totals;
  final String detail;
  final bool active;
  final VoidCallback? onTap;

  const ExpenseHeroTile({
    super.key,
    required this.tile,
    required this.totals,
    required this.detail,
    required this.active,
    required this.onTap,
  });

  static (IconData, Color) look(ExpenseTile tile) => switch (tile) {
    ExpenseTile.disbursed => (
      Icons.payments_outlined,
      AppColors.depTileDisbursed,
    ),
    ExpenseTile.toPay => (Icons.how_to_reg_outlined, AppColors.depTileToPay),
    ExpenseTile.pending => (Icons.schedule, AppColors.depTilePending),
    ExpenseTile.toVisa ||
    ExpenseTile.flagged => (Icons.approval_outlined, AppColors.depTileToVisa),
  };

  @override
  State<ExpenseHeroTile> createState() => _ExpenseHeroTileState();
}

class _ExpenseHeroTileState extends State<ExpenseHeroTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final still = MediaQuery.disableAnimationsOf(context);
    final (icon, edge) = ExpenseHeroTile.look(widget.tile);
    final label = ExpenseRegisterLabels.tile(l10n, widget.tile);
    final byCurrency = widget.totals?.byCurrency;
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.kubaBannerOnMuted,
    );
    final lifted = _hover && !still && widget.onTap != null;
    int cents(String currency) => byCurrency?[currency]?.amountInCents ?? 0;

    final face = AnimatedContainer(
      duration: still ? Duration.zero : AppMotion.standard,
      curve: AppMotion.outCurve,
      transform: Matrix4.translationValues(
        0,
        lifted ? -AppDimensions.depTileHoverRise : 0,
        0,
      ),
      constraints: const BoxConstraints(
        minHeight: AppDimensions.depTileMinHeight,
      ),
      decoration: BoxDecoration(
        color: widget.active
            ? AppColors.depTileActive
            : lifted
            ? AppColors.kubaBannerTileHover
            : AppColors.kubaBannerTile,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: widget.active
              ? AppColors.orDoux
              : AppColors.calendarBannerTileBorder,
        ),
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            top: AppSpacing.sm,
            bottom: AppSpacing.sm,
            child: Container(
              width: AppDimensions.depTileEdge,
              decoration: BoxDecoration(
                color: edge,
                borderRadius: AppRadius.brPill,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Icon(
                      icon,
                      size: AppDimensions.detailMiniIconSize,
                      color: edge,
                    ),
                    const SizedBox(width: AppSpacing.tight),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: muted.copyWith(color: AppColors.kubaBannerOn),
                      ),
                    ),
                    Icon(
                      widget.active
                          ? Icons.check_rounded
                          : Icons.arrow_forward_rounded,
                      size: AppDimensions.detailMiniIconSize,
                      color: widget.active
                          ? AppColors.orDoux
                          : AppColors.kubaBannerOnMuted,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                for (final (i, currency) in ExpenseTiles.currencies.indexed)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: EtCountUp(
                      value: cents(currency),
                      format: (v) =>
                          ExpenseRegisterLabels.amount(v.round(), currency),
                      style:
                          (i == 0
                                  ? AppTypography.titleLarge
                                  : AppTypography.titleSmall)
                              .copyWith(
                                color: AppColors.kubaBannerOn,
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xs),
                Text(widget.detail, style: muted),
              ],
            ),
          ),
        ],
      ),
    );
    return Semantics(
      selected: widget.active,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: EtPressable(
          onTap: widget.onTap,
          borderRadius: AppRadius.brMd,
          semanticLabel: l10n.depRegTileA11y(
            label,
            [
              for (final currency in ExpenseTiles.currencies)
                ExpenseRegisterLabels.amount(cents(currency), currency),
            ].join(' + '),
            widget.detail,
          ),
          child: ExcludeSemantics(child: face),
        ),
      ),
    );
  }
}
