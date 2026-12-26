import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_pill_button.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_paper_line.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/common/expense_sheet_card.dart';

/// Une pièce facultative à joindre : vignette, pourquoi elle sert, un bouton.
/// Sert à la facture du paiement comme à la pièce de la demande.
class ExpenseAttachmentPicker extends StatelessWidget {
  final String title;
  final String hint;
  final String addLabel;
  final String replaceLabel;
  final CapturedDocument? document;

  /// Une pièce obligatoire manquante.
  final String? error;
  final VoidCallback onCapture;

  /// Sous la pièce, dans le même cadre : ce qui l'accompagne.
  final Widget? below;

  const ExpenseAttachmentPicker({
    super.key,
    required this.title,
    required this.hint,
    required this.addLabel,
    required this.replaceLabel,
    required this.document,
    required this.onCapture,
    this.error,
    this.below,
  });

  @override
  Widget build(BuildContext context) {
    final document = this.document;
    final error = this.error;
    final line = ExpensePaperLine(
      thumb: ExpensePaperThumb(
        size: AppDimensions.depFormThumb,
        icon: document == null
            ? Icons.no_photography_outlined
            : Icons.picture_as_pdf_outlined,
        image: document != null && document.mimeType.isImage
            ? Image.memory(
                document.bytes,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(Icons.image_outlined),
              )
            : null,
      ),
      title: TextSpan(text: title),
      hint: error ?? hint,
      hintColor: error == null ? null : AppColors.error,
      action: ExpensePillButton.dialog(
        label: document == null ? addLabel : replaceLabel,
        icon: Icons.photo_camera_outlined,
        onPressed: onCapture,
      ),
    );
    final below = this.below;
    return ExpenseSheetCard(
      alert: error != null,
      fill: below == null ? AppColors.depDialogBody : AppColors.depPaper,
      child: below == null
          ? line
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [line, below],
            ),
    );
  }
}
