import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/cotes/presentation/widgets/bulletin/cote_rank_text.dart';

/// Un chiffre clé de l'en-tête sombre : « 75 % · Provisoire », « 2ᵉ · sur 10 ».
class CoteHeaderKpi extends StatelessWidget {
  final String value;
  final String label;
  final int? rank;
  final Color valueColor;

  const CoteHeaderKpi({
    super.key,
    required this.value,
    required this.label,
    this.rank,
    this.valueColor = AppColors.textOnDark,
  });

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.coteHeaderKpi.copyWith(color: valueColor);
    final place = rank;
    return Container(
      constraints: const BoxConstraints(
        minWidth: AppDimensions.coteHeaderKpiMinWidth,
        minHeight: AppDimensions.coteHeaderKpiHeight,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.coteHeaderKpiPadding,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.coteHeaderKpiSurface,
        borderRadius: BorderRadius.circular(AppDimensions.coteHeaderKpiRadius),
        border: Border.all(color: AppColors.coteHeaderKpiBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (place == null)
            Text(value, maxLines: 1, style: style)
          else
            CoteRankText(place, style: style),
          const SizedBox(height: AppSpacing.xs / 2),
          Text(
            label,
            maxLines: 1,
            style: AppTypography.coteGridScale.copyWith(
              color: AppColors.textOnDark.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

/// ‹ › : un carré de 38 dp, dans une cible de 48 au doigt.
class CoteStepButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const CoteStepButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  static const _radius = BorderRadius.all(
    Radius.circular(AppDimensions.coteListControlRadius),
  );

  @override
  Widget build(BuildContext context) {
    final target = pointerTarget(context, AppDimensions.coteHeaderStep);
    return Opacity(
      opacity: onPressed == null ? 0.45 : 1,
      child: Tooltip(
        message: tooltip,
        child: Semantics(
          button: true,
          enabled: onPressed != null,
          label: tooltip,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onPressed,
              borderRadius: _radius,
              child: SizedBox.square(
                dimension: target,
                child: Center(
                  child: Container(
                    width: AppDimensions.coteHeaderStep,
                    height: AppDimensions.coteHeaderStep,
                    decoration: BoxDecoration(
                      color: AppColors.coteHeaderKpiSurface,
                      borderRadius: _radius,
                      border: Border.all(color: AppColors.coteHeaderKpiBorder),
                    ),
                    child: Icon(
                      icon,
                      size: AppDimensions.coteHeaderStepIcon,
                      color: AppColors.textOnDark,
                    ),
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
