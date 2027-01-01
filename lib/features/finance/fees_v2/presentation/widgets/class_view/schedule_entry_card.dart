import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/components/motion/et_pressable.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/entities/fee_schedule_data.dart';
import 'package:school_app_flutter/features/finance/fees_v2/domain/rules/fee_schedule_rules.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_text.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_tone.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/helpers/fin_fees_type.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Une échéance de l'échéancier : pavé de date, puce du frais, nom,
/// « Échéance i sur n » ou « Paiement unique » (« · exigible » si échue),
/// montant. Échue : rosé ; prochaine : liseré terre cuite.
class ScheduleEntryCard extends StatelessWidget {
  final FeeScheduleData data;
  final ScheduleEntry entry;
  final bool due;
  final bool next;
  final bool faded;

  /// Son frais est survolé : bord de sa couleur, ombre, léger décalage (M2).
  final bool linked;
  final ValueChanged<bool> onHover;

  /// Le montant passe sous le libellé (largeur étroite, texte ×1,3). Décidé
  /// par le panneau : la carte vit sous un `IntrinsicHeight`, où un
  /// `LayoutBuilder` est interdit.
  final bool stacked;
  final VoidCallback onTap;

  const ScheduleEntryCard({
    super.key,
    required this.data,
    required this.entry,
    required this.due,
    required this.next,
    required this.faded,
    required this.linked,
    required this.onHover,
    this.stacked = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final day = entry.installment.dueDay!;
    final count = entry.fee.installments.length;
    final kind = count <= 1
        ? l10n.finFeesSinglePayment
        : l10n.finFeesInstallmentOf(entry.installment.rank, count);
    final detail = due ? '$kind · ${l10n.finFeesPayable}' : kind;
    final dateInk = due ? AppColors.finFeesDueInk : AppColors.bleuArdoise;
    final ink = FinFeesTone.ofCurrency(entry.fee.item.currency).$2;
    final tone = FinFeesTone.ofFee(data, entry.fee.item.id);
    final motion = etDuration(context, AppMotion.standard);
    final amount = Text(
      FinFeesText.money(entry.amount),
      style: FinFeesType.title.copyWith(
        color: ink,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final card = AnimatedContainer(
      duration: motion,
      curve: AppMotion.easeOut,
      transform: Matrix4.translationValues(
        linked && !etReduceMotion(context)
            ? AppDimensions.finFeesEntryShift
            : 0,
        0,
        0,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: due ? AppColors.finFeesDueRow : AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: linked
              ? tone
              : due
              ? AppColors.finFeesDueBorder
              : next
              ? AppColors.finFeesNextBorder
              : AppColors.finBillCardBorder,
        ),
        boxShadow: [
          BoxShadow(
            color: linked
                ? AppColors.motionLiftShadow
                : AppColors.motionLiftShadowNone,
            blurRadius: AppDimensions.finFeesCardShadowBlur,
            offset: const Offset(0, AppDimensions.finFeesCardShadowY),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: AppDimensions.finFeesDateTile,
            padding: const EdgeInsets.symmetric(
              vertical: AppDimensions.finFeesTabInset,
            ),
            decoration: BoxDecoration(
              color: due ? AppColors.finFeesDueSoft : AppColors.finFeesDateSoft,
              borderRadius: AppRadius.brMd,
            ),
            child: Column(
              children: [
                Text(
                  '${day.day}',
                  style: AppTypography.titleMedium.copyWith(
                    color: dateInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  FinFeesText.monthShort(day, l10n),
                  style: AppTypography.calendarCount.copyWith(
                    color: dateInk,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimensions.finFeesMarkerGap),
          Container(
            width: AppDimensions.finFeesFeeDot,
            height: AppDimensions.finFeesFeeDot,
            decoration: BoxDecoration(
              color: tone,
              borderRadius: const BorderRadius.all(
                Radius.circular(AppDimensions.finFeesFeeDotRadius),
              ),
            ),
          ),
          const SizedBox(width: AppDimensions.finFeesMarkerGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.fee.item.name,
                  style: FinFeesType.strong.copyWith(
                    fontSize: AppDimensions.finFeesEntryName,
                  ),
                ),
                const SizedBox(height: AppDimensions.finFeesPillPadV),
                Text(detail, style: FinFeesType.note),
                if (stacked) amount,
              ],
            ),
          ),
          if (!stacked) ...[const SizedBox(width: AppSpacing.sm), amount],
        ],
      ),
    );
    // La zone de survol reste en place, seul le dessin glisse.
    return MouseRegion(
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: AnimatedOpacity(
        opacity: faded ? AppDimensions.finFeesFadedOpacity : 1,
        duration: motion,
        child: EtPressable(
          onTap: onTap,
          borderRadius: AppRadius.brMd,
          semanticLabel:
              '${entry.fee.item.name}, $detail, '
              '${FinFeesText.longDay(day, l10n)}, '
              '${FinFeesText.money(entry.amount)}',
          child: card,
        ),
      ),
    );
  }
}
