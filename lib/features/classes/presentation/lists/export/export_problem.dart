import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Pourquoi le document n'est pas parti ; dit aussi au lecteur d'écran.
class ExportProblem extends StatelessWidget {
  final String text;

  const ExportProblem(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.clsListWaitingFill,
        borderRadius: AppRadius.brMd,
        border: Border.all(color: AppColors.orDoux),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          const Icon(
            Icons.info_outline,
            size: AppDimensions.hrInsightIconSize,
            color: AppColors.clsListWaitingInk,
          ),
          Expanded(
            child: Text(
              text,
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.financeInk,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
