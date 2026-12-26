import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/helpers/expense_chart_scale.dart';
import 'package:school_app_flutter/core/components/cards/eteelo_dashed_border.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_chart_frame.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

/// Une colonne du graphique, touchable sur toute sa hauteur.
class ExpenseBarColumn extends StatelessWidget {
  final ExpenseOverviewBucket bucket;
  final ExpenseChartScale scale;

  /// De 0 à 1 pendant l'entrée.
  final double grown;
  final Color ink;
  final bool active;
  final String label;
  final String? value;
  final String semanticLabel;
  final ValueChanged<bool> onHover;
  final VoidCallback onTap;

  const ExpenseBarColumn({
    super.key,
    required this.bucket,
    required this.scale,
    required this.grown,
    required this.ink,
    required this.active,
    required this.label,
    required this.value,
    required this.semanticLabel,
    required this.onHover,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const plot = ExpenseChartFrame.plotHeight;
    final b = bucket;
    final out = plot * scale.fraction(b.disbursed) * grown;
    final committed = plot * scale.fraction(b.committed) * grown;
    final ghost = plot * scale.fraction(b.previousYear ?? 0);
    final current = b.current;
    final text = AppTypography.labelSmall;
    return Semantics(
      button: true,
      label: semanticLabel,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        onHover: onHover,
        onFocusChange: onHover,
        borderRadius: AppRadius.brSm,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: active
                ? AppColors.depDayOpen
                : current
                ? AppColors.finDashPointRedSoft.withValues(alpha: 0.45)
                : null,
            borderRadius: AppRadius.brSm,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.bottomCenter,
            children: [
              if (ghost > 0)
                Positioned(
                  bottom: AppDimensions.depTdbLabelRow,
                  left: 0,
                  right: 0,
                  height: ghost,
                  child: const FractionallySizedBox(
                    widthFactor: AppDimensions.depTdbGhostFill,
                    child: CustomPaint(
                      painter: DashedRRectPainter(
                        color: AppColors.textMuted,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(AppDimensions.depTdbBarRadius),
                        ),
                        strokeWidth: 1,
                        dash: 3,
                        gap: 3,
                      ),
                    ),
                  ),
                ),
              Positioned(
                bottom: AppDimensions.depTdbLabelRow,
                left: 0,
                right: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (value case final value?)
                      Opacity(
                        opacity: grown.clamp(0, 1),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            value,
                            maxLines: 1,
                            style: text.copyWith(
                              color: AppColors.financeInk,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    if (committed > 0) _bar(committed, AppColors.orDoux),
                    if (committed > 0 && out > 0)
                      const SizedBox(height: AppSpacing.xs / 2),
                    if (out > 0) _bar(out, ink),
                  ],
                ),
              ),
              SizedBox(
                height: AppDimensions.depTdbLabelRow,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      style: text.copyWith(
                        color: current
                            ? AppColors.terreCuite
                            : AppColors.textMutedAa,
                        fontWeight: current ? FontWeight.w700 : null,
                        decoration: current ? TextDecoration.underline : null,
                        decorationColor: AppColors.terreCuite,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bar(double height, Color color) => FractionallySizedBox(
    widthFactor: AppDimensions.depTdbBarFill,
    child: Container(
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppDimensions.depTdbBarRadius),
      ),
    ),
  );
}
