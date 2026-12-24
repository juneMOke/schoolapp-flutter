import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/boutique_article.dart';
import 'package:school_app_flutter/features/boutique/domain/entities/stock_level.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une pastille d'état : fond doux, encre pleine.
class StockPill extends StatelessWidget {
  final String label;
  final IconData? icon;
  final EtTone tone;

  const StockPill({
    super.key,
    required this.label,
    this.icon,
    required this.tone,
  });

  /// La teinte d'une taille selon son état (R3).
  static EtTone toneOf(StockState state) => switch (state) {
    StockState.outOfStock => EtTone.danger,
    StockState.low => EtTone.warn,
    StockState.available => EtTone.ok,
    StockState.notOpened => EtTone.neutral,
  };

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.sm,
      vertical: AppDimensions.finFeesPillPadV,
    ),
    decoration: BoxDecoration(color: tone.soft, borderRadius: AppRadius.brPill),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon case final i?) ...[
          Icon(i, size: AppDimensions.finFeesMarkerIcon, color: tone.strong),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Text(
            label,
            style: AppTypography.labelMedium.copyWith(
              color: tone.strong,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
}

/// Les pastilles d'un article suivi : ce qui est réservé, puis son état.
/// « n ruptures » prime sur « n tailles basses », sinon « Stock correct »
/// (R3).
List<Widget> stockPillsOf(
  BoutiqueArticle a,
  StockShelf shelf,
  AppLocalizations l10n,
) {
  final reserved = shelf.stock.reservedOf(a);
  final outs = shelf.stock.countOf(a, StockState.outOfStock);
  final lows = shelf.stock.countOf(a, StockState.low);
  final sized = a.sizeScheme.hasSizes;
  return [
    if (reserved > 0)
      StockPill(
        label: l10n.boutiqueStockReserved(reserved),
        icon: Icons.back_hand_outlined,
        tone: EtTone.warn,
      ),
    if (outs > 0)
      StockPill(
        label: sized
            ? l10n.boutiqueStockOuts(outs)
            : l10n.boutiqueStockOutSingle,
        icon: Icons.warning_amber_rounded,
        tone: EtTone.danger,
      )
    else if (lows > 0)
      StockPill(
        label: sized
            ? l10n.boutiqueStockLows(lows)
            : l10n.boutiqueStockLowSingle,
        icon: Icons.schedule_rounded,
        tone: EtTone.warn,
      )
    else
      StockPill(
        label: l10n.boutiqueStockCorrect,
        icon: Icons.check_rounded,
        tone: EtTone.ok,
      ),
  ];
}

/// Un encart : une icône, une phrase, un fond doux.
class StockNote extends StatelessWidget {
  final String text;

  /// En gras, avant le texte.
  final String? lead;
  final IconData icon;
  final Color fill;
  final Color ink;
  final Color? border;

  const StockNote({
    super.key,
    required this.text,
    this.lead,
    this.icon = Icons.info_outline_rounded,
    this.fill = AppColors.finCollectNextWash,
    this.ink = AppColors.finCollectNextInk,
    this.border,
  });

  StockNote.tone(
    EtTone tone, {
    super.key,
    required this.text,
    this.lead,
    this.icon = Icons.error_outline_rounded,
  }) : fill = tone.soft,
       ink = tone.strong,
       border = null;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.finance.copyWith(color: ink);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppDimensions.finFeesMarkerGap,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: AppRadius.brMd,
        border: border == null ? null : Border.all(color: border!),
      ),
      child: Row(
        children: [
          Icon(icon, size: AppDimensions.finFeesEditIcon, color: ink),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  if (lead case final l?)
                    TextSpan(
                      text: '$l ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  TextSpan(text: text),
                ],
              ),
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}
