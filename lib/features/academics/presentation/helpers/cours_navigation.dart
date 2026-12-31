import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/navigation/location_query.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/features/school_calendar/domain/services/calendar_days.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// D'un écran du module Cours à l'autre, dans la coquille, comme un choix du
/// menu. L'adresse dit ce que l'arrivée montre.
abstract final class CoursNavigation {
  static const dayParam = 'jour';

  /// Le journal ouvert sur un jour ; `null` si le compte n'y a pas accès.
  static ValueChanged<DateTime>? journalOpener(BuildContext context) {
    if (!canAccessSubMenu(
      MenuConstants.classJournalId,
      PermissionGate.maybeBlocOf(context)?.state.permissions,
    )) {
      return null;
    }
    return (day) => _open(
      context,
      MenuConstants.classJournalId,
      AppLocalizations.of(context)!.subMenuClassJournal,
      {dayParam: CalendarDays.format(day)},
    );
  }

  /// Le jour que porte l'adresse à l'arrivée ; `null` : aucun.
  static DateTime? requestedDay(BuildContext context) {
    final router = LocationQuery.ownedBy(context);
    return router == null
        ? null
        : CalendarDays.tryParse(LocationQuery.read(router, dayParam));
  }

  static void _open(
    BuildContext context,
    String subMenuId,
    String title,
    Map<String, String> params,
  ) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.go(
        Uri(
          path: AppRoutesNames.homeSubMenuPath(subMenuId),
          queryParameters: params,
        ).toString(),
      );
      return;
    }
    context.read<NavigationBloc>().add(
      SubMenuItemSelected(
        menuId: MenuConstants.coursesMenuId,
        subMenuId: subMenuId,
        title: title,
      ),
    );
  }
}
