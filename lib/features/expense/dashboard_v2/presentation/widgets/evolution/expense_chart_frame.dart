import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_overview_labels.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_chart_scale.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Le fond commun des deux graphiques : l'axe, ses deux repères et la place
/// du tracé.
class ExpenseChartFrame extends StatelessWidget {
  final ExpenseChartScale scale;

  /// Le tracé, dans [AppDimensions.depTdbChartHeight] moins les libellés.
  final Widget child;

  const ExpenseChartFrame({
    super.key,
    required this.scale,
    required this.child,
  });

  static const double plotHeight =
      AppDimensions.depTdbChartHeight -
      AppDimensions.depTdbChartHeadroom -
      AppDimensions.depTdbLabelRow;

  @override
  Widget build(BuildContext context) {
    final style = AppTypography.labelSmall.copyWith(
      color: AppColors.textMutedAa,
    );
    double topOf(int value) =>
        AppDimensions.depTdbChartHeadroom +
        plotHeight * (1 - scale.fraction(value));
    return SizedBox(
      height: AppDimensions.depTdbChartHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (final value in [0, scale.step, scale.top])
            Positioned(
              left: AppDimensions.depTdbAxisWidth,
              right: 0,
              top: topOf(value),
              child: const Divider(height: 1, color: AppColors.border),
            ),
          for (final value in [scale.step, scale.top])
            Positioned(
              left: 0,
              width: AppDimensions.depTdbAxisWidth - AppSpacing.xs,
              top: topOf(value) - AppSpacing.sm,
              child: ExcludeSemantics(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    ExpenseOverviewLabels.short(context, value),
                    style: style,
                  ),
                ),
              ),
            ),
          Positioned.fill(left: AppDimensions.depTdbAxisWidth, child: child),
        ],
      ),
    );
  }
}
