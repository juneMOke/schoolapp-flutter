import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/results/results_ring.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/theme/tokens/app_typography.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/salary_advance.dart';

/// La part rendue d'une avance, en anneau, son pourcentage au milieu.
class PayrollLoanRing extends StatelessWidget {
  final SalaryAdvance advance;
  final double size;

  const PayrollLoanRing({
    super.key,
    required this.advance,
    this.size = AppDimensions.payrollRingSmall,
  });

  static double partOf(SalaryAdvance advance) {
    final total = advance.amount.amountInCents;
    return total <= 0 ? 0 : (total - advance.remainingInCents) / total;
  }

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        ResultsRing(
          fraction: partOf(advance),
          size: size,
          color: AppColors.gestureWarn,
          replayKey: advance.id,
        ),
        // Dans un cercle fixe : le texte agrandi y rétrécit.
        Padding(
          padding: EdgeInsets.all(size / 5),
          child: FittedBox(
            child: Text(
              '${(partOf(advance) * 100).round()} %',
              style: AppTypography.labelMedium.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
