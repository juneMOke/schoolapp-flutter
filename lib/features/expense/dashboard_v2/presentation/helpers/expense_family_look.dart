import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';

/// Une famille = une couleur et un signe, partout dans le Tableau de bord.
abstract final class ExpenseFamilyLook {
  static Color ink(String code) => switch (code) {
    ExpenseOverviewFamily.salariesCode => AppColors.terreCuite,
    'PURCHASES' => AppColors.bleuArdoise,
    'SERVICES' => AppColors.feeStatusPaid,
    _ => AppColors.feeStatusPartialInk,
  };

  static IconData icon(String code) => switch (code) {
    ExpenseOverviewFamily.salariesCode => Icons.groups_outlined,
    'PURCHASES' => Icons.shopping_bag_outlined,
    'SERVICES' => Icons.settings_outlined,
    _ => Icons.auto_awesome_outlined,
  };
}
