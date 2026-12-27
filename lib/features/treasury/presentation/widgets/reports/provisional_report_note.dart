import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le bandeau ocre d'un rapport dont la caisse n'est pas encore clôturée,
/// au-dessus du document.
class ProvisionalReportNote extends StatelessWidget {
  const ProvisionalReportNote({super.key});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.md,
      0,
    ),
    padding: const EdgeInsets.all(AppSpacing.sm),
    decoration: BoxDecoration(
      color: AppColors.treasuryPendingSoft,
      border: Border.all(color: AppColors.treasuryPendingBorder),
      borderRadius: BorderRadius.circular(
        AppDimensions.treasuryFormatButtonRadius,
      ),
    ),
    child: Text(
      AppLocalizations.of(context)!.treasuryViewerProvisional,
      style: AppTypography.bodySmall.copyWith(
        color: AppColors.treasuryPendingInk,
      ),
    ),
  );
}
