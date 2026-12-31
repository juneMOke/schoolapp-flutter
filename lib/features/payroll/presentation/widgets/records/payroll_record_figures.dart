import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_breakpoints.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_radius.dart';
import 'package:school_app_flutter/core/theme/tokens/app_spacing.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';

class PayrollRecordFigure {
  final String label;

  /// Un montant par devise, déjà mis en forme.
  final List<String> amounts;
  final Color ink;
  final Color soft;

  const PayrollRecordFigure({
    required this.label,
    required this.amounts,
    required this.ink,
    required this.soft,
  });
}

/// Quatre chiffres sur fond doux : sur un rang, ou deux par deux. [signs] se
/// pose entre eux quand ils se lisent comme un calcul (« brut − retenues =
/// net »).
class PayrollRecordFigures extends StatelessWidget {
  final List<PayrollRecordFigure> figures;
  final List<String> signs;

  const PayrollRecordFigures({
    super.key,
    required this.figures,
    this.signs = const [],
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final perRow = box.maxWidth >= AppBreakpoints.dataTableCardsMax
          ? figures.length
          : 2;
      final inline = perRow == figures.length && signs.isNotEmpty;
      return Column(
        spacing: AppSpacing.sm,
        children: [
          for (var i = 0; i < figures.length; i += perRow)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (
                    var j = i;
                    j < i + perRow && j < figures.length;
                    j++
                  ) ...[
                    if (j > i)
                      inline
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.sm,
                              ),
                              child: Center(
                                child: Text(
                                  signs[j - 1],
                                  style: AppTypography.titleMedium.copyWith(
                                    color: AppColors.terreCuite,
                                  ),
                                ),
                              ),
                            )
                          : const SizedBox(width: AppSpacing.sm),
                    Expanded(child: _figure(figures[j])),
                  ],
                ],
              ),
            ),
        ],
      );
    },
  );

  Widget _figure(PayrollRecordFigure figure) => Container(
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(color: figure.soft, borderRadius: AppRadius.brMd),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          figure.label,
          style: AppTypography.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        for (final amount in figure.amounts)
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              amount,
              style: AppTypography.titleMedium.copyWith(
                color: figure.ink,
                fontWeight: FontWeight.w700,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    ),
  );
}
