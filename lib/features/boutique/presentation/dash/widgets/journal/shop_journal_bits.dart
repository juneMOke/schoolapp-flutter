import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/rules/sale_status.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'éclat de la ligne dont on ferme la fiche (M6) : bleu, rouge si la vente
/// vient d'y être annulée. Chaque éclat est un nouvel objet : il sert
/// lui-même de déclencheur.
class ShopRowFlash {
  final String saleId;
  final bool cancelled;

  ShopRowFlash({required this.saleId, required this.cancelled});

  Color? colorFor(String? id) => id != saleId
      ? null
      : cancelled
      ? AppColors.finDashCancel
      : AppColors.info;
}

/// « Remis », « 2 à remettre », « Annulée ».
class ShopStatusPill extends StatelessWidget {
  final SaleStatus status;
  final int remaining;

  /// « Tout remis », dans la vue par élève.
  final bool whole;

  const ShopStatusPill({
    super.key,
    required this.status,
    required this.remaining,
    this.whole = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (icon, label, ink, fill) = switch (status) {
      SaleStatus.delivered => (
        Icons.check_rounded,
        whole ? l10n.shopJournalTagAllDelivered : l10n.shopJournalTagDelivered,
        AppColors.finDashFeePaidInk,
        AppColors.finDashFeePaidFill,
      ),
      SaleStatus.toDeliver => (
        Icons.schedule_rounded,
        l10n.shopJournalTagLeft(remaining, formatCount(remaining)),
        AppColors.finDashFeePartialInk,
        AppColors.finDashFeePartialFill,
      ),
      SaleStatus.cancelled => (
        Icons.block_rounded,
        l10n.shopJournalTagCancelled,
        AppColors.finDashCancel,
        AppColors.finDashCancelSoft,
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: AppRadius.brPill),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: AppDimensions.finDashMethodIcon, color: ink),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                label,
                style: AppTypography.labelSmall.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Les montants d'une vente, chacun dans la couleur de sa caisse ; barrés si
/// elle est annulée.
class ShopAmounts extends StatelessWidget {
  final List<Money> amounts;
  final bool struck;

  /// La monnaie rendue en francs, sous ce qui a été reçu.
  final Money? changeGiven;

  const ShopAmounts({
    super.key,
    required this.amounts,
    required this.struck,
    this.changeGiven,
  });

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.end,
    children: [
      for (final amount in amounts)
        // Un montant ne se coupe jamais : serré, il rapetisse.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            MoneyFormat.compact(amount),
            style: AppTypography.titleSmall.copyWith(
              color: struck
                  ? AppColors.textMuted
                  : amount.currency == 'USD'
                  ? AppColors.finDashUsd
                  : AppColors.finDashCdf,
              fontWeight: FontWeight.w700,
              decoration: struck ? TextDecoration.lineThrough : null,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      if (changeGiven case final change?)
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            AppLocalizations.of(
              context,
            )!.shopJournalChange(MoneyFormat.compact(change)),
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.textMutedAa,
              decoration: struck ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
    ],
  );
}

/// L'avatar et le nom d'une ligne. Le serveur ne rend qu'un nom entier : le
/// premier et le dernier mot font les initiales, comme la maquette.
class ShopPerson extends StatelessWidget {
  final String name;
  final String? subtitle;

  /// `null` : pas de fiche d'élève derrière ce nom.
  final String? studentId;

  /// « Client de passage » : gris, sans identité.
  final bool faded;
  final bool struck;

  const ShopPerson({
    super.key,
    required this.name,
    this.subtitle,
    this.studentId,
    this.faded = false,
    this.struck = false,
  });

  @override
  Widget build(BuildContext context) {
    final words = name.trim().split(RegExp(r'\s+'));
    return Row(
      children: [
        if (faded)
          const CircleAvatar(
            radius: AppDimensions.finDashRowAvatar / 2,
            backgroundColor: AppColors.surfaceAlt,
            child: Icon(
              Icons.person_outline_rounded,
              size: AppDimensions.finFeesEditIcon,
              color: AppColors.textMutedAa,
            ),
          )
        else
          PersonAvatar(
            firstName: words.first,
            lastName: words.length > 1 ? words.last : '',
            personId: studentId ?? name,
            studentPhotoOf: studentId,
            size: AppDimensions.finDashRowAvatar,
          ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: AppTypography.labelLarge.copyWith(
                  color: faded || struck
                      ? AppColors.textMutedAa
                      : AppColors.financeInk,
                  fontWeight: FontWeight.w600,
                  decoration: struck ? TextDecoration.lineThrough : null,
                ),
              ),
              if (subtitle case final s? when s.isNotEmpty)
                Text(
                  s,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.textMutedAa,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
