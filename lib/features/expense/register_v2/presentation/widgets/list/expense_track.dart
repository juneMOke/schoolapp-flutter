import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';

/// La frise du circuit : demandée, décidée, payée. Décorative — le badge dit
/// l'état en toutes lettres.
class ExpenseTrack extends StatelessWidget {
  final Expense expense;

  const ExpenseTrack({super.key, required this.expense});

  int get _done => switch (expense.status) {
    ExpenseStatus.pending => 1,
    ExpenseStatus.approved || ExpenseStatus.refused => 2,
    ExpenseStatus.retracted => 1,
    ExpenseStatus.paid => 3,
  };

  @override
  Widget build(BuildContext context) {
    final stopped =
        expense.isWithdrawn ||
        expense.status == ExpenseStatus.refused ||
        expense.status == ExpenseStatus.retracted;
    Color ink(int step) => step >= _done
        ? AppColors.borderStrong
        : stopped && step == _done - 1
        ? AppColors.feeStatusDue
        : AppColors.bleuArdoise;
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0)
              Container(
                width: AppDimensions.depTrackLink,
                height: 1.5,
                color: i < _done ? ink(i) : AppColors.border,
              ),
            Container(
              width: AppDimensions.depTrackDot,
              height: AppDimensions.depTrackDot,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < _done ? ink(i) : AppColors.surfaceRaised,
                border: Border.all(color: ink(i)),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
