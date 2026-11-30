import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dossier_completeness_view.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Pastille « Inscrit — à compléter » (ou « À compléter » en [compact]).
/// Ambre, encre assombrie ; ne passe jamais à la ligne (§4.7).
class DossierIncompletePill extends StatelessWidget {
  final bool compact;

  const DossierIncompletePill({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs / 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.feeStatusPartialSoft,
        borderRadius: AppRadius.brPill,
        border: Border.all(color: AppColors.warning),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline,
            size: 14,
            color: AppColors.warningInk,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            compact
                ? l10n.dossierIncompleteShort
                : l10n.dossierIncompleteStatus,
            maxLines: 1,
            softWrap: false,
            style: AppTypography.labelSmall.copyWith(
              color: AppColors.warningInk,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Note « Inscrit — à compléter » du résumé et de l'écran de succès : la
/// pastille, la liste des manques, puis sans tuteur l'avertissement R5.
class DossierIncompleteNote extends StatelessWidget {
  final List<DossierGap> gaps;

  /// Ajoute « La fiche imprimée invitera le parent… » (résumé).
  final bool mentionPrintedSheet;

  const DossierIncompleteNote({
    super.key,
    required this.gaps,
    this.mentionPrintedSheet = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final text = AppTypography.bodySmall.copyWith(color: AppColors.warningInk);
    final noGuardian = gaps.contains(DossierGap.guardian);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.feeStatusPartialSoft,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.warning),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              const DossierIncompletePill(),
              Text(
                l10n.dossierMissingSentence(DossierGapLabels.join(l10n, gaps)),
                style: text,
              ),
            ],
          ),
          if (noGuardian) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.warning_amber_rounded,
                  size: 16,
                  color: AppColors.warningInk,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    mentionPrintedSheet
                        ? '${l10n.dossierNoGuardianWarning} '
                              '${l10n.dossierPrintedSheetInvites}'
                        : l10n.dossierNoGuardianWarning,
                    style: text,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
