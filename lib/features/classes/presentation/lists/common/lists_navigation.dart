import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// La sortie vers la Répartition, dans la coquille, comme un choix du menu.
abstract final class ListsNavigation {
  static const levelParam = 'level';

  /// Ouvre la Répartition, sur [levelId] s'il est connu.
  static void openDistribution(BuildContext context, {String? levelId}) {
    final router = levelId == null ? null : GoRouter.maybeOf(context);
    if (router != null) {
      router.go(
        Uri(
          path: AppRoutesNames.homeSubMenuPath(MenuConstants.organisationId),
          queryParameters: {levelParam: levelId},
        ).toString(),
      );
      return;
    }
    context.read<NavigationBloc>().add(
      SubMenuItemSelected(
        menuId: MenuConstants.classesMenuId,
        subMenuId: MenuConstants.organisationId,
        title: AppLocalizations.of(context)!.subMenuOrganization,
      ),
    );
  }
}
