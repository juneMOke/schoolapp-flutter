import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/my_schools/domain/schools_dashboard.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Où mène un chiffre ou un point, DANS l'école. Les droits de cette école s'y
/// vérifient à l'arrivée, comme pour toute adresse.
abstract final class SchoolLinks {
  static String _page(String subMenuId) =>
      AppRoutesNames.homeSubMenuPath(subMenuId);

  static final students = _page(MenuConstants.inscriptionsDashboardId);
  static final recovery = _page(MenuConstants.recouvrementDashboardId);
  static final collected = _page(MenuConstants.financesDashboardId);
  static final registers = _page(MenuConstants.treasuryDashboardId);
  static final expenses = _page(MenuConstants.expenseDashboardId);
  static final staff = _page(MenuConstants.hrPresenceDashboardId);
  static final payroll = _page(MenuConstants.hrPayrollDashboardId);
  static final attendance = _page(MenuConstants.presencesId);
  static final grades = _page(MenuConstants.resultatsTableauId);
  static final incidents = _page(MenuConstants.disciplinesListId);

  static String? issue(SchoolIssue issue) => switch (issue.target?.page) {
    IssuePage.discipline => incidents,
    IssuePage.payroll => _page(MenuConstants.hrPayrollPaymentsId),
    IssuePage.recovery => recovery,
    IssuePage.expenses => _page(MenuConstants.expenseQueueId),
    IssuePage.reportCards => _page(MenuConstants.resultatsBulletinsId),
    IssuePage.gradeEntry => _page(MenuConstants.resultatsSaisieId),
    null => null,
  };
}
