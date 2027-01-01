import 'package:school_app_flutter/features/payroll/domain/entities/dashboard/payroll_dashboard.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_month_view.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payroll_month.dart';
import 'package:school_app_flutter/features/payroll/presentation/bloc/dashboard/payroll_dashboard_state.dart';

/// Les mois du tableau de bord, lus sur la réponse du serveur : la fenêtre
/// glissante de 12 mois jusqu'au mois affiché.
abstract final class PayrollDashboardMonths {
  static const int window = 12;

  /// Les douze mois qui finissent au mois en cours, ou, pour un mois plus
  /// ancien atteint aux flèches, ceux qui partent de lui.
  static String firstPickable(PayrollDashboardState state) {
    final first = PayrollMonth.add(state.currentMonth, 1 - window);
    return state.month.compareTo(first) < 0 ? state.month : first;
  }

  /// La teinte d'un mois servi : « versée » quand plus rien du net n'est dû.
  static PayrollPhase? phaseOf(PayrollDashboardMonth? month) =>
      switch (month?.status) {
        null || PayrollMonthStatus.none => null,
        PayrollMonthStatus.draft => PayrollPhase.draft,
        PayrollMonthStatus.submitted => PayrollPhase.submitted,
        PayrollMonthStatus.validated =>
          month!.isFullyPaid ? PayrollPhase.paid : PayrollPhase.validated,
      };

  /// Le statut du mois affiché, en phase de pastille.
  static PayrollPhase? phaseOfShown(PayrollDashboard dashboard) {
    for (final month in dashboard.months) {
      if (month.month == dashboard.month) return phaseOf(month);
    }
    return phaseOf(
      PayrollDashboardMonth(month: dashboard.month, status: dashboard.status),
    );
  }
}
