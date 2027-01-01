import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/avatars/person_avatar.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_labels.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// L'éclat d'une ligne à la fermeture de son reçu (M6) : bleu, ou rouge si
/// le versement vient d'y être annulé (M8). Chaque éclat est un nouvel
/// objet : il sert lui-même de déclencheur.
class FinLineFlash {
  final String paymentId;
  final bool cancelled;

  FinLineFlash({required this.paymentId, required this.cancelled});

  Color get color => cancelled ? AppColors.finDashCancel : AppColors.info;

  /// La couleur pour [line], `null` si l'éclat n'est pas le sien.
  Color? colorFor(FinJournalLine line) =>
      line.paymentId == paymentId ? color : null;
}

/// « Inscription · soldé » / « Fournitures · acompte » (D4) : le fond et
/// l'encre disent le statut, la pastille carrée la rubrique.
class FinFeePill extends StatelessWidget {
  final FinJournalFeeItem item;

  /// La couleur de la rubrique ; `null` : l'encre du statut.
  final Color? dot;

  const FinFeePill({super.key, required this.item, this.dot});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = item.name ?? l10n.finDashFeeItemUnnamed;
    final paid = item.statusAfter == FinFeeStatusAfter.paid;
    final partial = item.statusAfter == FinFeeStatusAfter.partial;
    final ink = paid
        ? AppColors.finDashFeePaidInk
        : partial
        ? AppColors.finDashFeePartialInk
        : AppColors.textSecondary;
    final fill = paid
        ? AppColors.finDashFeePaidFill
        : partial
        ? AppColors.finDashFeePartialFill
        : AppColors.surfaceAlt;
    final text = paid
        ? l10n.finDashFeePaid(name)
        : partial
        ? l10n.finDashFeePartial(name)
        : name;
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
            Container(
              width: AppDimensions.finDashPillDot,
              height: AppDimensions.finDashPillDot,
              decoration: BoxDecoration(
                color: dot ?? ink,
                borderRadius: BorderRadius.circular(
                  AppDimensions.finDashPillDotRadius,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.tight),
            Flexible(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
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

/// Les étiquettes « Réglé » d'une ligne, côte à côte tant qu'elles tiennent.
class FinFeePills extends StatelessWidget {
  final FinJournalLine line;
  final WrapAlignment alignment;

  /// La couleur de chaque rubrique ([FinDashLook.feeItemColors]).
  final Map<String, Color> colors;

  const FinFeePills({
    super.key,
    required this.line,
    this.alignment = WrapAlignment.start,
    this.colors = const {},
  });

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: alignment,
    spacing: AppSpacing.tight,
    runSpacing: AppSpacing.xs,
    children: [
      for (final f in line.feeItems)
        FinFeePill(item: f, dot: colors[f.feeItemId]),
    ],
  );
}

/// L'avatar d'un élève : sa teinte d'identité, comme partout (PersonAvatar).
class FinLineAvatar extends StatelessWidget {
  final FinJournalLine line;
  final double size;

  const FinLineAvatar({
    super.key,
    required this.line,
    this.size = AppDimensions.finDashRowAvatar,
  });

  @override
  Widget build(BuildContext context) {
    final first = line.firstName;
    final last = line.lastName;
    final named = (first?.isNotEmpty ?? false) || (last?.isNotEmpty ?? false);
    return PersonAvatar(
      firstName: named ? first ?? '' : '',
      lastName: named ? last ?? '' : line.displayName,
      personId: line.studentId ?? line.displayName,
      studentPhotoOf: line.studentId,
      size: size,
    );
  }
}

/// Le montant perçu, barré si le reçu est annulé ; dessous, le moyen quand
/// ce n'est pas des espèces (téléphone, violet), la conversion (ocre) ou
/// « Annulé ».
class FinLineAmount extends StatelessWidget {
  final FinJournalLine line;
  final CrossAxisAlignment alignment;

  const FinLineAmount({
    super.key,
    required this.line,
    this.alignment = CrossAxisAlignment.end,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cancelled = line.isCancelled;
    final op = line.mobileMoneyOperator;
    final small = AppTypography.labelSmall.copyWith(
      fontWeight: FontWeight.w600,
    );
    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Un montant ne se coupe jamais : serré, il rapetisse.
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            MoneyFormat.compact(line.amount),
            style: AppTypography.titleSmall.copyWith(
              color: cancelled
                  ? AppColors.textMuted
                  : FinDashLook.ink(line.amount.currency),
              fontWeight: FontWeight.w700,
              decoration: cancelled ? TextDecoration.lineThrough : null,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        if (line.method == FinPaymentMethod.mobileMoney)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.phone_android_rounded,
                size: AppDimensions.finDashMethodIcon,
                color: AppColors.finDashMm,
              ),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  l10n.finDashOperatorName(op?.wire ?? ''),
                  overflow: TextOverflow.ellipsis,
                  style: small.copyWith(color: AppColors.finDashMm),
                ),
              ),
            ],
          ),
        if (line.isConverted && line.rate != null)
          Text(
            l10n.finDashConverted(FinDashLabels.rate(line.rate!)),
            textAlign: TextAlign.end,
            style: small.copyWith(color: AppColors.finDashPartialInk),
          ),
        if (cancelled)
          Text(
            l10n.finDashCancelledTag,
            style: small.copyWith(color: AppColors.finDashCancel),
          ),
      ],
    );
  }
}
