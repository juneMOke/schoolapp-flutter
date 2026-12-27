import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/widgets/hr_register_location.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Les sorties du tableau de bord, dans la coquille, comme un choix du menu :
/// une route seule afficherait la page nue, sans barre ni retour.
abstract final class HrPresenceNavigation {
  /// Le registre du jour, ou celui de [day] (`AAAA-MM-JJ`), par son adresse.
  static void openRegister(BuildContext context, {String? day}) {
    final router = day == null ? null : GoRouter.maybeOf(context);
    if (router == null) {
      _open(
        context,
        MenuConstants.hrPresenceMenuId,
        MenuConstants.hrPresenceRegisterId,
        AppLocalizations.of(context)!.subMenuHrPresenceRegister,
      );
      return;
    }
    router.go(
      Uri(
        path: AppRoutesNames.homeSubMenuPath(
          MenuConstants.hrPresenceRegisterId,
        ),
        queryParameters: {HrRegisterLocation.dayParam: day},
      ).toString(),
    );
  }

  static void openRecap(BuildContext context) => _open(
    context,
    MenuConstants.hrPresenceMenuId,
    MenuConstants.hrPresenceRecapId,
    AppLocalizations.of(context)!.hrPresDashPayRecap,
  );

  static void openStaffFile(BuildContext context) => _open(
    context,
    MenuConstants.hrPersonnelMenuId,
    MenuConstants.hrPersonnelFileId,
    AppLocalizations.of(context)!.subMenuHrPersonnelFile,
  );

  static void _open(
    BuildContext context,
    String menuId,
    String subMenuId,
    String title,
  ) => context.read<NavigationBloc>().add(
    SubMenuItemSelected(menuId: menuId, subMenuId: subMenuId, title: title),
  );
}
