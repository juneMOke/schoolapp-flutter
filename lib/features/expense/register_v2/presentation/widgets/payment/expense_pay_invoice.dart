import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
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

  const ExpenseAttachmentPicker({
    super.key,
    required this.title,
    required this.hint,
    required this.addLabel,
    required this.replaceLabel,
    required this.document,
    required this.onCapture,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    final document = this.document;
    final error = this.error;
    return ExpenseSheetCard(
      alert: error != null,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.sm,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.depFilterMenuWideWidth,
            ),
            child: Row(
              children: [
                _Thumb(document: document),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: AppTypography.labelLarge),
                      Text(
                        error ?? hint,
                        style: AppTypography.bodySmall.copyWith(
                          color: error != null
                              ? AppColors.error
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          EteeloButton.secondary(
            label: document == null ? addLabel : replaceLabel,
            icon: Icons.photo_camera_outlined,
            onPressed: onCapture,
            fullWidth: false,
          ),
        ],
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  final CapturedDocument? document;

  const _Thumb({required this.document});

  @override
  Widget build(BuildContext context) {
    final document = this.document;
    final icon = Icon(
      document == null
          ? Icons.no_photography_outlined
          : Icons.picture_as_pdf_outlined,
      color: AppColors.textMuted,
    );
    return ClipRRect(
      borderRadius: AppRadius.brMd,
      child: ColoredBox(
        color: AppColors.surfaceAlt,
        child: SizedBox.square(
          dimension: AppDimensions.depSheetThumb,
          child: document != null && document.mimeType.isImage
              ? Image.memory(
                  document.bytes,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(Icons.image_outlined),
                )
              : icon,
        ),
      ),
    );
  }
}
