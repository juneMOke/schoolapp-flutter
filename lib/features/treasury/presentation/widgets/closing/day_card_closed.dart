import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_closure.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_tones.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une caisse clôturée : quand, par qui, et la réouverture au promoteur ;
/// puis son écart, s'il y en a un.
class DayCardClosed extends StatelessWidget {
  final CashClosure closure;
  final VoidCallback? onReopen;

  const DayCardClosed({super.key, required this.closure, this.onReopen});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final time = TreasuryFormat.time(closure.closedAt);
    final by = closure.closedByTeam
        ? l10n.treasuryClosedBy(
            time,
            l10n.treasuryTeamName(closure.closedByName),
          )
        : closure.closedByCashier
        ? l10n.treasuryClosedBy(time, closure.closedByName)
        : l10n.treasuryClosedByPromoter(time, closure.closedByName);
    final head = l10n.treasuryEveningClosedTip(time);
    final reopen = onReopen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TreasuryNote(
          icon: Icons.lock_outline,
          tone: TreasuryTones.inflow,
          lead: by.startsWith(head) ? head : null,
          text:
              '${by.startsWith(head) ? by.substring(head.length).trimLeft() : by}'
              ' · ${closure.hasGap ? l10n.treasuryClosedWithGap : l10n.treasuryClosedMatched}',
          action: reopen == null
              ? null
              : KubaButton(
                  label: l10n.treasuryReopenButton,
                  icon: Icons.restart_alt,
                  tone: KubaButtonTone.outline,
                  onPressed: reopen,
                ),
        ),
        if (closure.hasGap) ...[
          const SizedBox(height: AppSpacing.md),
          _Gap(closure: closure),
        ],
      ],
    );
  }
}

/// L'écart de clôture, tel qu'il reste lisible sur toute journée consultée
/// (R16) : montant signé, manquant ou excédent, attendu et déclaré, la
/// justification citée et son auteur.
class _Gap extends StatelessWidget {
  final CashClosure closure;

  const _Gap({required this.closure});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currency = closure.currency;
    const tone = TreasuryTones.outflow;
    final justification = closure.justification;
    final way = closure.gapInCents < 0
        ? l10n.treasuryGapMissing
        : l10n.treasuryGapSurplus;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: tone.soft,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: tone.border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: AppDimensions.financeRowIconSize,
            color: tone.ink,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text.rich(
                  TextSpan(
                    text: l10n.treasuryGapTitle(
                      TreasuryFormat.signedMoney(closure.gapInCents, currency),
                    ),
                    style: AppTypography.titleSmall.copyWith(color: tone.ink),
                    children: [
                      TextSpan(
                        text:
                            ' · $way · ${l10n.treasuryExpectedDeclared(TreasuryFormat.money(closure.expectedInCents, currency), TreasuryFormat.money(closure.declaredInCents, currency))}',
                        style: AppTypography.bodySmall.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                if (justification != null && justification.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceRaised.withValues(alpha: 0.6),
                      border: BorderDirectional(
                        start: BorderSide(color: tone.ink, width: 3),
                      ),
                    ),
                    child: Text(
                      '« $justification »',
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textPrimary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.treasuryGapAuthor(
                    closure.closedByCashier
                        ? closure.closedByName
                        : closure.closedByTeam
                        ? l10n.treasuryTeamName(closure.closedByName)
                        : l10n.treasuryPromoterName(closure.closedByName),
                    TreasuryFormat.time(closure.closedAt),
                  ),
                  style: AppTypography.labelSmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
