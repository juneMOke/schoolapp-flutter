import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/layout/leading_trailing_row.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/formatters/count_format.dart';
import 'package:school_app_flutter/core/formatters/dash_labels.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_sale_sheet.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/overview/shop_families_panel.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/widgets/sale/shop_sale_parts.dart';
import 'package:school_app_flutter/features/boutique/presentation/v2/article_size_text.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les articles de la vente, chacun avec sa remise (R11).
class ShopSaleLines extends StatelessWidget {
  final ShopSaleSheet sheet;
  final String? delivering;
  final bool canDeliver;
  final bool enabled;
  final ValueChanged<ShopSheetLine> onDeliver;

  const ShopSaleLines({
    super.key,
    required this.sheet,
    required this.delivering,
    required this.canDeliver,
    required this.enabled,
    required this.onDeliver,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ShopSaleCard(
      icon: Icons.shopping_bag_outlined,
      title: l10n.shopSaleItems(formatCount(sheet.articleCount)),
      children: [
        for (final (i, line) in sheet.lines.indexed) ...[
          if (i > 0) const Divider(height: 1, color: AppColors.border),
          _line(context, line, l10n),
        ],
      ],
    );
  }

  Widget _line(
    BuildContext context,
    ShopSheetLine line,
    AppLocalizations l10n,
  ) {
    final muted = AppTypography.bodySmall.copyWith(
      color: AppColors.textMutedAa,
    );
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.tight,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              line.label,
              style: AppTypography.labelLarge.copyWith(
                color: AppColors.financeInk,
                fontWeight: FontWeight.w600,
              ),
            ),
            if (line.size case final size?) _size(articleSizeText(l10n, size)),
          ],
        ),
        Text.rich(
          TextSpan(
            text: [
              ?line.studentName,
              ?line.classLabel,
              '${formatCount(line.quantity)} × '
                  '${MoneyFormat.compact(Money(line.unitPriceInCents, line.currency))} = ',
            ].join(' · '),
            children: [
              TextSpan(
                text: MoneyFormat.compact(
                  Money(line.lineTotalInCents, line.currency),
                ),
                style: const TextStyle(
                  color: AppColors.financeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          style: muted,
        ),
      ],
    );
    final delivery = _delivery(line, l10n);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: LayoutBuilder(
        builder: (context, box) {
          final narrow = box.maxWidth < AppDimensions.shopSalePairMin;
          return Row(
            children: [
              ShopFamilyBadge(
                family: line.family,
                size: AppDimensions.finDashRowAvatar,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: delivery == null
                    ? texts
                    : narrow
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.xs,
                        children: [texts, delivery],
                      )
                    // La remise garde sa largeur, les textes le reste.
                    : LeadingTrailingRow(
                        gap: AppSpacing.md,
                        leading: texts,
                        trailing: delivery,
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _size(String text) => DecoratedBox(
    decoration: const BoxDecoration(
      color: AppColors.finDashUsdWash,
      borderRadius: AppRadius.brPill,
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.tight,
        vertical: AppDimensions.finFeesPillPadV,
      ),
      child: Text(
        text,
        style: AppTypography.labelSmall.copyWith(color: AppColors.bleuArdoise),
      ),
    ),
  );

  /// Annulée, une vente ne doit plus rien.
  Widget? _delivery(ShopSheetLine line, AppLocalizations l10n) {
    if (sheet.isCancelled) return null;
    if (line.remaining == 0) {
      final at = line.deliveredAt;
      return _mark(
        Icons.check_rounded,
        at == null
            ? l10n.shopJournalTagDelivered
            : l10n.shopSaleDeliveredOn(DashLabels.shortDay(at)),
        AppColors.finDashPaidInk,
      );
    }
    if (line.deliverable && canDeliver) {
      return KubaButton(
        label: line.remaining == 1
            ? l10n.shopSaleDeliver
            : l10n.shopSaleDeliverN(formatCount(line.deliverableQuantity)),
        icon: Icons.back_hand_outlined,
        tone: KubaButtonTone.secondary,
        busy: delivering == line.id,
        onPressed: enabled ? () => onDeliver(line) : null,
      );
    }
    return line.deliverable
        ? _mark(
            Icons.schedule_rounded,
            l10n.shopJournalTagLeft(
              line.remaining,
              formatCount(line.remaining),
            ),
            AppColors.finDashFeePartialInk,
          )
        : _mark(
            Icons.schedule_rounded,
            l10n.shopSaleWaiting,
            AppColors.finDashCancel,
          );
  }

  Widget _mark(IconData icon, String text, Color ink) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: AppDimensions.detailMiniIconSize, color: ink),
      const SizedBox(width: AppSpacing.xs),
      Flexible(
        child: Text(text, style: AppTypography.bodySmall.copyWith(color: ink)),
      ),
    ],
  );
}
