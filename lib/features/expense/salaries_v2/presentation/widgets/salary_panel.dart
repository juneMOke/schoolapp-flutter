import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_panel.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Un cadre blanc de la page : médaillon, titre, une phrase, un filet, puis
/// son contenu.
class SalaryPanel extends StatelessWidget {
  final IconData icon;
  final Color ink;
  final Color soft;
  final String title;
  final String hint;
  final Widget child;

  const SalaryPanel({
    super.key,
    required this.icon,
    required this.ink,
    required this.soft,
    required this.title,
    required this.hint,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ResultsPanel.decoration(),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: AppDimensions.depRowActionFace,
                height: AppDimensions.depRowActionFace,
                decoration: BoxDecoration(
                  color: soft,
                  borderRadius: AppRadius.brSm,
                ),
                child: Icon(
                  icon,
                  size: AppDimensions.depRowActionIcon,
                  color: ink,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.titleSmall.copyWith(
                        color: AppColors.financeInk,
                      ),
                    ),
                    Text(
                      hint,
                      style: AppTypography.bodySmall.copyWith(
                        color: AppColors.textMutedAa,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: AppSpacing.lg, color: AppColors.border),
          child,
        ],
      ),
    ),
  );
}
