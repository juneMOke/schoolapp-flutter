import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_attachment.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Les pièces facultatives : celles qui sont là, et celle qu'on peut encore
/// joindre — un devis avant le paiement, la facture après.
class ExpenseSheetFiles extends StatelessWidget {
  final Expense expense;
  final List<ExpenseAttachment> attachments;
  final ValueChanged<ExpenseAttachment> onOpen;

  /// `null` : la session ne peut pas joindre.
  final ValueChanged<ExpenseAttachmentKind>? onAttach;

  const ExpenseSheetFiles({
    super.key,
    required this.expense,
    required this.attachments,
    required this.onOpen,
    this.onAttach,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final kind = expense.isPaid
        ? ExpenseAttachmentKind.invoice
        : ExpenseAttachmentKind.supporting;
    final onAttach = this.onAttach;
    final missing =
        onAttach != null &&
        !expense.isWithdrawn &&
        !attachments.any((a) => a.kind == kind);
    final button = missing
        ? EteeloButton.secondary(
            label: kind == ExpenseAttachmentKind.invoice
                ? l10n.depSheetAddInvoice
                : l10n.depSheetAddQuote,
            icon: Icons.photo_camera_outlined,
            onPressed: () => onAttach(kind),
            fullWidth: false,
          )
        : null;
    // Une déclaration porte la photo de son bon : l'absence d'une pièce en
    // plus n'a pas à s'y annoncer.
    if (attachments.isEmpty && expense.isDeclaration) {
      return const SizedBox.shrink();
    }
    return ExpenseSheetCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (attachments.isEmpty)
            _Line(
              icon: Icons.no_photography_outlined,
              title: l10n.depSheetNoFile,
              hint: l10n.depSheetNoFileHint,
              action: button,
            )
          else ...[
            for (final attachment in attachments)
              _Line(
                icon: attachment.isImage
                    ? Icons.image_outlined
                    : Icons.picture_as_pdf_outlined,
                title: attachment.kind == ExpenseAttachmentKind.invoice
                    ? l10n.depSheetFileInvoice
                    : l10n.depSheetFileSupporting,
                hint: l10n.depSheetFileKept,
                action: EteeloButton.secondary(
                  label: l10n.depSheetFileOpen,
                  icon: Icons.visibility_outlined,
                  onPressed: () => onOpen(attachment),
                  fullWidth: false,
                ),
              ),
            if (button != null)
              Align(alignment: Alignment.centerRight, child: button),
          ],
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final IconData icon;
  final String title;
  final String hint;
  final Widget? action;

  const _Line({
    required this.icon,
    required this.title,
    required this.hint,
    this.action,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: AppSpacing.md,
    runSpacing: AppSpacing.sm,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.depFilterMenuMaxHeight,
        ),
        child: Row(
          children: [
            Container(
              width: AppDimensions.depSheetThumb,
              height: AppDimensions.depSheetThumb,
              decoration: const BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: AppRadius.brMd,
              ),
              child: Icon(icon, color: AppColors.textMuted),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.labelLarge),
                  Text(
                    hint,
                    style: AppTypography.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ?action,
    ],
  );
}
