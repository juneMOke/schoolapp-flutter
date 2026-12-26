import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// La bulle sombre d'une barre.
class ExpenseBarTooltip extends StatelessWidget {
  final String title;
  final List<String> lines;
  final String? action;

  const ExpenseBarTooltip({
    super.key,
    required this.title,
    required this.lines,
    required this.action,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.labelSmall.copyWith(
      color: AppColors.kubaBannerOn,
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.financeInk,
        borderRadius: AppRadius.brSm,
        boxShadow: [
          BoxShadow(
            color: AppColors.rtbPanelShadow,
            blurRadius: AppDimensions.rtbPanelShadowBlur,
            offset: Offset(0, AppDimensions.rtbPanelShadowY),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: style.copyWith(fontWeight: FontWeight.w700)),
            for (final line in lines) Text(line, style: style),
            if (action case final action?)
              Text(action, style: style.copyWith(color: AppColors.orDoux)),
          ],
        ),
      ),
    );
  }
}
