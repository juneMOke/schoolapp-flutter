import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un bandeau doré au-dessus d'un calcul.
class PlanNotice extends StatelessWidget {
  final IconData icon;
  final String text;

  const PlanNotice({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.gestureWarnSoft,
        borderRadius: AppRadius.brLg,
        border: Border.all(color: AppColors.orDoux),
      ),
      child: Row(
        spacing: AppSpacing.sm,
        children: [
          Icon(icon, size: AppSpacing.lg, color: AppColors.gestureWarn),
          Expanded(
            child: Text(
              text,
              style: AppTypography.finance.copyWith(
                color: AppColors.gestureWarn,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
