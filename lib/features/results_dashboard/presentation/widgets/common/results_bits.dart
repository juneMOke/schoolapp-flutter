import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/constants/app_text_styles.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_format.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « +2 pts vs P3 » : vert en hausse, rouge en baisse, neutre « stable ».
class ResultsDeltaChip extends StatelessWidget {
  final double delta;
  final String? versus;

  const ResultsDeltaChip({super.key, required this.delta, this.versus});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final points = ResultsFormat.deltaPoints(delta);
    final (Color ink, Color soft, IconData? icon) = switch (points.sign) {
      1 => (AppColors.rtbUpInk, AppColors.rtbClosedSoft, Icons.trending_up),
      -1 => (AppColors.rtbDownInk, AppColors.rtbDownSoft, Icons.trending_down),
      _ => (AppColors.textSecondary, AppColors.surfaceAlt, null),
    };
    final text = ResultsFormat.delta(l10n, delta);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingS,
        vertical: AppDimensions.spacingXS,
      ),
      decoration: BoxDecoration(
        color: soft,
        borderRadius: BorderRadius.circular(AppDimensions.rtbChipRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: AppDimensions.rtbStatusIcon, color: ink),
            const SizedBox(width: AppDimensions.spacingXS),
          ],
          Flexible(
            child: Text(
              versus == null ? text : l10n.rtbVersus(text, versus!),
              style: AppTextStyles.caption.copyWith(
                color: ink,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
