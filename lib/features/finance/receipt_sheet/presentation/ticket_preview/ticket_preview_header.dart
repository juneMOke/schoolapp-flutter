import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/finance/receipt_sheet/presentation/widgets/receipt_square_close.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Reçu de paiement ✓ Original », le numéro et l'élève, le × carré.
class TicketPreviewHeader extends StatelessWidget {
  final TicketReceiptModel model;
  final VoidCallback onClose;

  const TicketPreviewHeader({
    super.key,
    required this.model,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ConstrainedBox(
      constraints: const BoxConstraints(
        minHeight: AppDimensions.finReceiptPreviewHead,
      ),
      child: Padding(
        padding: const EdgeInsets.only(
          left: AppDimensions.finReceiptHeadH,
          right: AppSpacing.md,
          top: AppSpacing.xs,
          bottom: AppSpacing.xs,
        ),
        child: Row(
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.kubaBannerStart,
                borderRadius: AppRadius.brSm,
              ),
              child: SizedBox.square(
                dimension: AppDimensions.finReceiptPreviewIcon,
                child: Icon(
                  Icons.description_outlined,
                  size: AppDimensions.finReceiptHeadH,
                  color: AppColors.orDoux,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        l10n.finReceiptPreviewTitle,
                        style: AppTypography.serifTitle.copyWith(
                          fontSize: AppTypography.titleMedium.fontSize,
                          fontWeight: FontWeight.w700,
                          color: AppColors.financeInk,
                        ),
                      ),
                      if (model.printMention case final mention?)
                        TicketMentionPill(mention: mention),
                    ],
                  ),
                  Text(
                    l10n.finReceiptNumberOf(
                      model.reference,
                      model.studentFullName,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.labelSmall.copyWith(
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            ReceiptSquareClose(
              onClose: onClose,
              fill: AppColors.surfaceRaised,
              ink: AppColors.financeBodyInk,
              border: AppColors.finReceiptButtonBorder,
              size: AppDimensions.finReceiptSmallButton,
            ),
          ],
        ),
      ),
    );
  }
}

/// Le premier papier (vert) ou un nouveau tirage (ocre).
class TicketMentionPill extends StatelessWidget {
  final TicketPrintMention mention;

  const TicketMentionPill({super.key, required this.mention});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (ink, fill, icon, label) = switch (mention) {
      TicketPrintMention.original => (
        AppColors.finReceiptSwitchOn,
        AppColors.finReceiptOriginalFill,
        Icons.check_circle_outline_rounded,
        l10n.finReceiptOriginal,
      ),
      TicketPrintMention.duplicate => (
        AppColors.finDashFeePartialInk,
        AppColors.finDashFeePartialFill,
        Icons.copy_rounded,
        l10n.finReceiptDuplicate,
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
            Text(
              label,
              style: AppTypography.labelSmall.copyWith(
                fontWeight: FontWeight.w600,
                color: ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
