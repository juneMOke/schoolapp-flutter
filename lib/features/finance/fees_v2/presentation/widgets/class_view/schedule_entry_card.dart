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
    final (dateBg, dateInk) = due
        ? (AppColors.finFeesDueSoft, AppColors.finFeesDueInk)
        : next
        ? (AppColors.finFeesNextSoft, AppColors.terreCuite)
        : (AppColors.finFeesRow, AppColors.bleuProfond);
    final card = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: due ? AppColors.finFeesDueRow : AppColors.surfaceRaised,
        borderRadius: AppRadius.brMd,
        border: Border.all(
          color: due
              ? AppColors.finFeesDueBorder
              : next
              ? AppColors.finFeesNextBorder
              : AppColors.border,
        ),
      ),
      child: Builder(
        builder: (context) {
          final amount = Text(
            FinFeesText.money(entry.amount),
            style: AppTypography.labelLarge.copyWith(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          );
          return Row(
            children: [
              Container(
                width: AppDimensions.finFeesDateTile,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                decoration: BoxDecoration(
                  color: dateBg,
                  borderRadius: AppRadius.brSm,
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
                      style: AppTypography.labelSmall.copyWith(color: dateInk),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Container(
                width: AppDimensions.finFeesFeeDot,
                height: AppDimensions.finFeesFeeDot,
                decoration: BoxDecoration(
                  color: FinFeesTone.ofFee(data, entry.fee.item.id),
                  borderRadius: AppRadius.brSm,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.fee.item.name,
                      style: AppTypography.labelLarge.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      detail,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    if (stacked) amount,
                  ],
                ),
              ),
              if (!stacked) ...[const SizedBox(width: AppSpacing.sm), amount],
            ],
          );
        },
      ),
    );
    return AnimatedOpacity(
      opacity: faded ? AppDimensions.finFeesFadedOpacity : 1,
      duration: etDuration(context, AppMotion.standard),
      child: EtPressable(
        onTap: onTap,
        borderRadius: AppRadius.brMd,
        semanticLabel:
            '${entry.fee.item.name}, $detail, ${FinFeesText.longDay(day, l10n)}, '
            '${FinFeesText.money(entry.amount)}',
        child: card,
      ),
    );
  }
}
