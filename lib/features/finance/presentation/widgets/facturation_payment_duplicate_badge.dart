import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Doublon possible » (audit FAC-11) : le serveur a vu le même perçu, pour
/// le même élève et une rubrique commune, encaissé à moins de 30 min sur une
/// autre tablette. Il ne refuse rien : la caissière tranche en annulant l'un
/// des deux avec le motif « Doublon », et l'alerte tombe au pull suivant.
class FacturationPaymentDuplicateBadge extends StatelessWidget {
  const FacturationPaymentDuplicateBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      key: const ValueKey('payment-possible-duplicate'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingS,
        vertical: AppDimensions.spacingXS,
      ),
      decoration: const BoxDecoration(
        color: AppColors.feeStatusPartialSoft,
        borderRadius: AppRadius.brSm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.content_copy_rounded,
            size: AppDimensions.detailMiniIconSize,
            color: AppColors.warningInk,
          ),
          const SizedBox(width: AppDimensions.spacingXS),
          Flexible(
            child: Text(
              l10n.facturationPaymentPossibleDuplicate,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.badge.copyWith(color: AppColors.warningInk),
            ),
          ),
        ],
      ),
    );
  }
}
