import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_tone.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fee_card_header.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fee_installment_line.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/class_view/fin_fees_find_target.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/widgets/fin_fees_filet_box.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// La carte d'un frais (fbm-card) : liseré de la teinte du frais, en-tête
/// repliable, ses échéances. Mise en avant (survol d'elle ou d'une de ses
/// échéances) : elle se soulève et prend le bord de sa couleur (M2) ;
/// retrouvée : défilement et halo (M3).
class FeeCard extends StatelessWidget {
  final ClassFee fee;
  final Color tone;
  final bool collapsed;
  final bool lifted;
  final DateTime today;
  final FinFeesHighlight? highlight;
  final VoidCallback onToggle;
  final VoidCallback? onEdit;
  final ValueChanged<bool> onHover;

  /// Retrouve l'échéance de ce rang dans l'échéancier.
  final ValueChanged<int> onFind;

  const FeeCard({
    super.key,
    required this.fee,
    required this.tone,
    required this.collapsed,
    required this.lifted,
    required this.today,
    required this.highlight,
    required this.onToggle,
    required this.onEdit,
    required this.onHover,
    required this.onFind,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final h = highlight;
    final mine = h != null && h.rank == null && h.feeItemId == fee.item.id;
    final total = fee.totalCents;
    final up = lifted && !etReduceMotion(context);
    // La zone de survol ne bouge pas, seul le dessin monte : la souris sur le
    // bord ne fait pas clignoter la carte.
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: AnimatedContainer(
        duration: etDuration(context, AppMotion.standard),
        curve: AppMotion.easeOut,
        transform: Matrix4.translationValues(
          0,
          up ? -AppDimensions.finFeesCardLift : 0,
          0,
        ),
        child: FinFeesFindTarget(
          haloId: mine ? h.seq : null,
          borderRadius: AppRadius.brLg,
          child: FinFeesFiletBox(
            color: AppColors.surfaceRaised,
            border: lifted ? tone : AppColors.finBillCardBorder,
            filet: tone,
            filetWidth: AppDimensions.finFeesCardFilet,
            radius: AppRadius.brLg,
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.tight,
              0,
              AppSpacing.sm,
            ),
            shadow: [
              BoxShadow(
                color: lifted
                    ? AppColors.motionLiftShadow
                    : AppColors.motionLiftShadowNone,
                blurRadius: AppDimensions.finFeesCardShadowBlur,
                offset: const Offset(0, AppDimensions.finFeesCardShadowY),
              ),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FeeCardHeader(
                  fee: fee,
                  amountInk: FinFeesTone.ofCurrency(fee.item.currency).$2,
                  collapsed: collapsed,
                  onToggle: onToggle,
                  onEdit: onEdit,
                ),
                if (!collapsed)
                  for (final i in fee.installments)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.md),
                      child: FeeInstallmentLine(
                        rank: i.rank,
                        day: i.dueDay == null
                            ? '—'
                            : FinFeesText.longDay(i.dueDay!, l10n),
                        due: FeeScheduleRules.isDue(i, today),
                        percent: total == 0
                            ? 0
                            : (i.amountInCents * 100 / total).round(),
                        amount: FinFeesText.money2(
                          i.amountInCents,
                          fee.item.currency,
                        ),
                        // Sans date, l'échéance n'est pas dans l'échéancier.
                        onTap: i.dueDay == null ? null : () => onFind(i.rank),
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
