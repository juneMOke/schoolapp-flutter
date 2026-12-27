import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sous le bandeau, sans réseau : de quand datent les chiffres, et ce que la
/// tablette n'a pas encore envoyé. Ces mouvements se disent, ils ne
/// s'ajoutent à aucun solde.
class TreasuryOfflineBand extends StatelessWidget {
  final DateTime readAt;
  final int pending;

  const TreasuryOfflineBand({
    super.key,
    required this.readAt,
    required this.pending,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = AppTypography.bodySmall.copyWith(
      color: AppColors.textSecondary,
    );
    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          border: Border.all(color: AppColors.border),
          borderRadius: AppRadius.brMd,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: AppDimensions.financeRowIconSize,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: TreasuryFormat.snapshotLead(l10n, readAt),
                        style: style.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(text: ' ${l10n.treasuryOfflineBody}'),
                      if (pending > 0)
                        TextSpan(
                          text: ' ${l10n.treasuryOfflinePending(pending)}',
                          style: style.copyWith(fontWeight: FontWeight.w600),
                        ),
                    ],
                  ),
                  style: style,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
