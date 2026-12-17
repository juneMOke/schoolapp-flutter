import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/core/widgets/eteelo_button.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_layout.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_look.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_texts.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/sections/dossier_fee_parts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Section 6 en lecture (R10, D6) : une bande par devise (payé, reste dû,
/// taux — jamais additionnées), puis une ligne par poste avec son état, et
/// les arriérés des années passées en rouge (I4).
class DossierFeesRead extends StatelessWidget {
  final DossierFees fees;

  /// « Réessayer » sous « Barème non disponible ».
  final VoidCallback? onRetry;

  const DossierFeesRead({super.key, required this.fees, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (!fees.available) return _Unavailable(onRetry: onRetry);
    return LayoutBuilder(
      builder: (context, box) {
        final wide = dossierWideCard(box.maxWidth);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final total in fees.totals) ...[
              DossierFeeBand(total: total, inline: wide),
              const SizedBox(height: AppSpacing.md),
            ],
            Container(
              decoration: BoxDecoration(
                borderRadius: AppRadius.brMd,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < fees.lines.length; i++)
                    DossierFeeLineRow(
                      line: fees.lines[i],
                      wide: wide,
                      divider: i > 0,
                    ),
                ],
              ),
            ),
            for (final arrear in fees.arrears)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.gestureDangerSoft,
                    borderRadius: AppRadius.brSm,
                  ),
                  child: Text(
                    l10n.pdArrears(
                      arrear.label,
                      DossierTexts.money(
                        arrear.remainingCents,
                        arrear.currency,
                      ),
                    ),
                    style: AppTypography.bodyMedium.copyWith(
                      color: AppColors.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Unavailable extends StatelessWidget {
  final VoidCallback? onRetry;

  const _Unavailable({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final retry = onRetry;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: PdTones.faint(DossierSection.fees.tone),
        borderRadius: AppRadius.brMd,
        border: Border.all(color: PdTones.line(DossierSection.fees.tone)),
      ),
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.sm,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: PdDim.sectionGlyph,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.pdFeesUnavailable,
                      style: AppTypography.bodyMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      l10n.pdFeesUnavailableHint,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (retry != null)
            EteeloButton.secondary(
              label: l10n.pdRetry,
              icon: Icons.refresh_rounded,
              size: EteeloButtonSize.compact,
              onPressed: retry,
            ),
        ],
      ),
    );
  }
}
