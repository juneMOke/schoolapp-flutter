import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/finance/fees_v2/presentation/bloc/fin_fees_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// « Toutes / Échues / À venir » (I8) : la bascule crème de la maquette,
/// 34 dessinés dans une cible de 48.
class ScheduleFilterSwitch extends StatelessWidget {
  final ScheduleFilter value;
  final ValueChanged<ScheduleFilter> onChanged;

  const ScheduleFilterSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final options = [
      (ScheduleFilter.all, l10n.finFeesFilterAll),
      (ScheduleFilter.due, l10n.finFeesFilterDue),
      (ScheduleFilter.upcoming, l10n.finFeesFilterUpcoming),
    ];
    const outside =
        (AppDimensions.minTouchTarget - AppDimensions.finFeesPanelButton) / 2;
    return Stack(
      children: [
        Positioned.fill(
          top: outside,
          bottom: outside,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              border: Border.all(color: AppColors.border),
              borderRadius: AppRadius.brMd,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.finFeesSegmentInset,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (v, label) in options)
                Flexible(child: _segment(context, v, label)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _segment(BuildContext context, ScheduleFilter v, String label) {
    final on = v == value;
    return Semantics(
      button: true,
      selected: on,
      inMutuallyExclusiveGroup: true,
      child: InkWell(
        onTap: on ? null : () => onChanged(v),
        borderRadius: AppRadius.brMd,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppDimensions.minTouchTarget,
          ),
          child: Center(
            widthFactor: 1,
            child: AnimatedContainer(
              duration: etDuration(context, AppMotion.fast),
              curve: AppMotion.outCurve,
              height: AppDimensions.finFeesSegment,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(
                color: on
                    ? AppColors.surfaceRaised
                    : AppColors.surfaceRaised.withValues(alpha: 0),
                borderRadius: AppRadius.brSm,
                boxShadow: [
                  if (on)
                    const BoxShadow(
                      color: AppColors.rtbPanelShadow,
                      blurRadius: AppDimensions.rtbSegmentShadowBlur,
                      offset: Offset(0, AppDimensions.rtbSegmentShadowY),
                    ),
                ],
              ),
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.bodySmall.copyWith(
                    color: on ? AppColors.financeInk : AppColors.textSecondary,
                    fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
