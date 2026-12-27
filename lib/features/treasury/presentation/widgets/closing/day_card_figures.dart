import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_figure.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_movement.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_day.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_motion.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les trois cases chiffrées d'une carte du jour : Ouverture (fixe), Entrées
/// et Sorties (chacune ouvre sa liste). Le signe dit le sens, la couleur ne le
/// dit jamais seule.
class DayCardFigures extends StatelessWidget {
  final CashDaySummary summary;
  final MovementDirection? open;
  final ValueChanged<MovementDirection> onToggle;

  const DayCardFigures({
    super.key,
    required this.summary,
    required this.open,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currency = summary.register.currency;
    final figures = [
      _Figure(
        label: l10n.treasuryOpening,
        icon: Icons.calendar_today_outlined,
        cents: summary.openingInCents,
        currency: currency,
        tone: TreasuryTones.opening,
      ),
      _Figure(
        label: l10n.treasuryInflows,
        icon: Icons.download_outlined,
        count: summary.inflowsCount,
        cents: summary.inflowsInCents,
        currency: currency,
        signed: true,
        tone: TreasuryTones.inflow,
        expanded: open == MovementDirection.inflow,
        onTap: () => onToggle(MovementDirection.inflow),
      ),
      _Figure(
        label: l10n.treasuryOutflows,
        icon: Icons.upload_outlined,
        count: summary.outflowsCount,
        cents: -summary.outflowsInCents,
        currency: currency,
        signed: true,
        tone: TreasuryTones.outflow,
        expanded: open == MovementDirection.outflow,
        onTap: () => onToggle(MovementDirection.outflow),
      ),
    ];
    return TreasuryFigureGrid(fillLastRow: true, children: figures);
  }
}

class _Figure extends StatelessWidget {
  final String label;
  final IconData icon;
  final int cents;
  final TreasuryCurrency currency;
  final bool signed;
  final TreasuryTone tone;
  final int? count;
  final bool expanded;
  final VoidCallback? onTap;

  const _Figure({
    required this.label,
    required this.icon,
    required this.cents,
    required this.currency,
    required this.tone,
    this.signed = false,
    this.count,
    this.expanded = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tap = onTap;
    final ink = tone.ink;
    final content = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: AppSpacing.md, color: ink),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  label.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.labelCaps.copyWith(color: ink),
                ),
              ),
              if (count != null) Text('$count', style: AppTextStyles.codeMuted),
            ],
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: TreasuryRollingAmount(
              cents: cents,
              currency: currency,
              signed: signed,
              style: AppTextStyles.moneyTabular.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
          ),
          if (tap != null)
            Row(
              children: [
                Flexible(
                  child: Text(
                    expanded ? l10n.treasuryHideDetail : l10n.treasurySeeDetail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSmall.copyWith(
                      color: ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  size: AppSpacing.lg,
                  color: ink,
                ),
              ],
            ),
        ],
      ),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minWidth: AppDimensions.treasuryFigureMinWidth,
        minHeight: AppDimensions.minTouchTarget,
      ),
      child: Semantics(
        button: tap != null,
        expanded: tap == null ? null : expanded,
        child: Material(
          color: tone.soft,
          elevation: expanded ? 2 : 0,
          shadowColor: ink.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.brMd,
            side: BorderSide(
              color: expanded ? ink : tone.border,
              width: expanded ? 2 : 1,
            ),
          ),
          child: tap == null
              ? content
              : InkWell(
                  borderRadius: AppRadius.brMd,
                  onTap: tap,
                  child: content,
                ),
        ),
      ),
    );
  }
}
