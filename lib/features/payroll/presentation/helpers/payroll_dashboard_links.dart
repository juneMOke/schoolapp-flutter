import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_recap_page.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Où mènent les blocs du tableau de bord de la paie, toujours **dans la
/// coquille** : une route de sous-menu ouverte seule afficherait la page nue,
/// sans menu ni retour.
abstract final class PayrollDashboardLinks {
  /// Le mois d'un écran, dans son adresse.
  static const monthParam = 'mois';

  /// L'agent sur lequel un écran s'ouvre.
  static const agentParam = 'agent';

  /// L'adresse commune [route] (`/rh-paie/paie-paiements?…`), ramenée sous
  /// `/home`.
  static String inShell(String route) {
    final uri = Uri.parse(route);
    return Uri(
      path: AppRoutesNames.homeSubMenuPath(uri.pathSegments.last),
      queryParameters: uri.hasQuery ? uri.queryParameters : null,
    ).toString();
  }

  static String payments(String month) =>
      _with(inShell(AppRoutesNames.hrPayrollPayments), {monthParam: month});

  /// Arriérés, sur un agent quand on vient de sa fenêtre.
  static String arrears({String? staffMemberId}) => _with(
    inShell(AppRoutesNames.hrPayrollArrears),
    {agentParam: ?staffMemberId},
  );

  static String advances() => inShell(AppRoutesNames.hrPayrollAdvances);

  static String record(String staffMemberId, String month) => _with(
    inShell(AppRoutesNames.hrPayrollRecordPath(staffMemberId)),
    {monthParam: month},
  );

  static String presenceRecap(String month) => _with(
    AppRoutesNames.homeSubMenuPath(MenuConstants.hrPresenceRecapId),
    {HrPresenceRecapPage.monthParam: month},
  );

  static String staffFile() =>
      AppRoutesNames.homeSubMenuPath(MenuConstants.hrPersonnelFileId);

  static void go(BuildContext context, String address) =>
      GoRouter.maybeOf(context)?.go(address);

  static String _with(String address, Map<String, String> query) {
    final uri = Uri.parse(address);
    final all = {...uri.queryParameters, ...query};
    return uri.replace(queryParameters: all.isEmpty ? null : all).toString();
  }
}
