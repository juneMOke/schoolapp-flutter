import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un refus dit dans l'aperçu, avec le geste qui le résout.
class DocumentsNotice extends StatelessWidget {
  final String text;
  final VoidCallback? action;
  final String? actionLabel;

  const DocumentsNotice({
    super.key,
    required this.text,
    this.action,
    this.actionLabel,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.rdAlertRed,
        borderRadius: BorderRadius.circular(AppDimensions.docCtaRadius),
        border: Border.all(color: AppColors.rdAlertRedLine),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: AppTypography.resultsBannerText.copyWith(
              color: AppColors.rdLateInk,
            ),
          ),
          if (action != null && actionLabel != null)
            TextButton.icon(
              onPressed: action,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.rdLateInk,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, AppDimensions.minTouchTarget),
              ),
              icon: const Icon(
                Icons.refresh_rounded,
                size: AppDimensions.rdTabIcon,
              ),
              label: Text(actionLabel!),
            ),
        ],
      ),
    ),
  );
}
