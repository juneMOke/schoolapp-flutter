import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/review_note.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Pastille « À vérifier » d'un dossier accepté par le serveur avec une
/// réserve (Q2) ; les raisons sont au survol. Ne passe pas à la ligne.
class DossierReviewBadge extends StatelessWidget {
  final List<ReviewNoteItem> items;

  const DossierReviewBadge({super.key, required this.items});

  static String reasonOf(AppLocalizations l10n, ReviewNoteItem item) =>
      switch (item.code) {
        ReviewNoteItem.phoneOwnedByOtherParent => l10n.dossierReviewPhoneOwned(
          item.phone ?? '',
          item.ownerName ?? l10n.dossierReviewUnknownOwner,
        ),
        ReviewNoteItem.duplicateStudent => l10n.remapTitle,
        _ => item.code,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Tooltip(
      message: items.map((item) => reasonOf(l10n, item)).join('\n'),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs / 2,
        ),
        decoration: BoxDecoration(
          color: AppColors.feeStatusDueSoft,
          borderRadius: AppRadius.brPill,
          border: Border.all(color: AppColors.error),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.flag_outlined, size: 14, color: AppColors.error),
            const SizedBox(width: AppSpacing.xs),
            Text(
              l10n.dossierReviewBadge,
              maxLines: 1,
              softWrap: false,
              style: AppTypography.labelSmall.copyWith(
                color: AppColors.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
