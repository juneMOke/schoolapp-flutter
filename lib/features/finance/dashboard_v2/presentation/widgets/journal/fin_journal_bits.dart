import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_journal_line.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_look.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Inscription · soldé » / « Fournitures · acompte » (D4).
class FinFeePill extends StatelessWidget {
  final FinJournalFeeItem item;

  const FinFeePill({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final name = item.name ?? l10n.finDashFeeItemUnnamed;
    final paid = item.statusAfter == FinFeeStatusAfter.paid;
    final partial = item.statusAfter == FinFeeStatusAfter.partial;
    final ink = paid
        ? AppColors.finDashPaidInk
        : partial
        ? AppColors.finDashPartialInk
        : AppColors.textSecondary;
    final fill = paid
        ? AppColors.finDashPaidFill
        : partial
        ? AppColors.finDashPartialFill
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
              width: AppSpacing.tight,
              height: AppSpacing.tight,
              decoration: BoxDecoration(
                color: ink,
                borderRadius: AppRadius.brSm,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.labelSmall.copyWith(color: ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Les étiquettes « Réglé » d'une ligne.
class FinFeePills extends StatelessWidget {
  final FinJournalLine line;
  final WrapAlignment alignment;

  const FinFeePills({
    super.key,
    required this.line,
    this.alignment = WrapAlignment.start,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: alignment,
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [for (final f in line.feeItems) FinFeePill(item: f)],
  );
}

/// L'initiale ronde d'un élève.
class FinAvatar extends StatelessWidget {
  final String name;

  const FinAvatar({super.key, required this.name});

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: AppDimensions.finDashAvatar / 2,
    backgroundColor: FinDashLook.avatar(name),
    child: Text(
      FinDashLook.initials(name),
      style: AppTypography.labelLarge.copyWith(color: AppColors.blancCasse),
    ),
  );
}

/// Le montant perçu, barré si le reçu est annulé ; le moyen dessous quand ce
/// n'est pas des espèces.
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
    return Column(
      crossAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          MoneyFormat.compact(line.amount),
          style: AppTypography.titleSmall.copyWith(
            color: cancelled
                ? AppColors.textMuted
                : FinDashLook.ink(line.amount.currency),
            decoration: cancelled ? TextDecoration.lineThrough : null,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        if (line.method == FinPaymentMethod.mobileMoney)
          Text(
            l10n.finDashOperatorName(op?.wire ?? ''),
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.finDashMm,
            ),
          ),
        if (cancelled)
          Text(
            l10n.finDashCancelledTag,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.finDashCancel,
            ),
          ),
      ],
    );
  }
}

/// L'œil qui ouvre la fiche (I6) ; il s'emplit de bleu au survol (M9).
class FinEyeButton extends StatelessWidget {
  final String tooltip;
  final VoidCallback? onPressed;

  const FinEyeButton({super.key, required this.tooltip, this.onPressed});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      backgroundColor: AppColors.finDashUsdWash,
      foregroundColor: AppColors.bleuArdoise,
      hoverColor: AppColors.bleuArdoise.withValues(alpha: 0.9),
      highlightColor: AppColors.bleuArdoise,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
      minimumSize: const Size.square(AppDimensions.minTouchTarget),
    ),
    icon: const Icon(Icons.visibility_outlined),
  );
}
