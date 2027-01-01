import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/helpers/pointer_target.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une bascule or à deux choix, sur le fond sombre de la cérémonie.
class PalmaresCeremonyChoice extends StatelessWidget {
  final bool value;
  final String yes;
  final String no;
  final ValueChanged<bool> onChanged;

  const PalmaresCeremonyChoice({
    super.key,
    required this.value,
    required this.yes,
    required this.no,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.kubaBannerTile,
      borderRadius: AppRadius.brMd,
      border: Border.all(color: AppColors.resultsBannerLine),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpacing.xs),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [_item(context, true, yes), _item(context, false, no)],
      ),
    ),
  );

  Widget _item(BuildContext context, bool v, String label) {
    final on = v == value;
    return Flexible(
      child: Semantics(
        button: true,
        selected: on,
        inMutuallyExclusiveGroup: true,
        child: Material(
          color: on ? AppColors.orDoux : Colors.transparent,
          borderRadius: AppRadius.brMd,
          child: InkWell(
            borderRadius: AppRadius.brMd,
            onTap: () => onChanged(v),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: pointerTarget(context, AppSpacing.xxl + 1),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.rdTilePad,
                  vertical: AppSpacing.xs,
                ),
                child: Center(
                  widthFactor: 1,
                  heightFactor: 1,
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppTypography.titleSmall.copyWith(
                      letterSpacing: 0,
                      color: on
                          ? AppColors.bleuProfond
                          : AppColors.kubaBannerOn,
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
