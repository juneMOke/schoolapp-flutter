import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// D'un écran de la trésorerie à l'autre, comme un choix du menu, avec ce que
/// l'arrivée doit montrer.
///
/// L'intention sert **une fois**, à l'écran qui s'ouvre, puis s'oublie : elle
/// ne va pas dans l'adresse, et un F5 ne la rejoue pas.
abstract final class TreasuryNavigation {
  static String? _register;
  static bool _reports = false;

  /// La caisse à amener à l'écran, posée par une tuile ou par Configuration.
  static String? takeRegister() {
    final id = _register;
    _register = null;
    return id;
  }

  /// La tuile « Rapports provisoires » d'un autre écran : le tableau de bord
  /// s'ouvre sur ses rapports.
  static bool takeReports() {
    final reports = _reports;
    _reports = false;
    return reports;
  }

  static void openClosing(BuildContext context, {String? registerId}) {
    _register = registerId;
    _open(
      context,
      MenuConstants.treasuryClosingId,
      AppLocalizations.of(context)!.subMenuTreasuryClosing,
    );
  }

  static void openReports(BuildContext context) {
    _reports = true;
    _open(
      context,
      MenuConstants.treasuryDashboardId,
      AppLocalizations.of(context)!.subMenuTreasuryDashboard,
    );
  }

  static void openConfiguration(BuildContext context) => _open(
    context,
    MenuConstants.treasuryConfigId,
    AppLocalizations.of(context)!.subMenuTreasuryConfig,
  );

  static void _open(BuildContext context, String subMenuId, String title) =>
      context.read<NavigationBloc>().add(
        SubMenuItemSelected(
          menuId: MenuConstants.treasuryMenuId,
          subMenuId: subMenuId,
          title: title,
        ),
      );
}
