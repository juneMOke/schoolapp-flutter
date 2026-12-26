import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_pill_button.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_paper_line.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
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
        ? ExpensePillButton.dialog(
            label: kind == ExpenseAttachmentKind.invoice
                ? l10n.depSheetAddInvoice
                : l10n.depSheetAddQuote,
            icon: Icons.photo_camera_outlined,
            onPressed: () => onAttach(kind),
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
            ExpensePaperLine(
              thumb: const ExpensePaperThumb(
                icon: Icons.no_photography_outlined,
              ),
              title: TextSpan(text: l10n.depSheetNoFile),
              hint: l10n.depSheetNoFileHint,
              action: button,
            )
          else ...[
            for (final attachment in attachments)
              ExpensePaperLine(
                thumb: ExpensePaperThumb(
                  icon: attachment.isImage
                      ? Icons.image_outlined
                      : Icons.picture_as_pdf_outlined,
                ),
                title: TextSpan(
                  text: attachment.kind == ExpenseAttachmentKind.invoice
                      ? l10n.depSheetFileInvoice
                      : l10n.depSheetFileSupporting,
                ),
                hint: l10n.depSheetFileKept,
                action: ExpensePillButton.dialog(
                  label: l10n.depSheetFileOpen,
                  icon: Icons.visibility_outlined,
                  onPressed: () => onOpen(attachment),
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
