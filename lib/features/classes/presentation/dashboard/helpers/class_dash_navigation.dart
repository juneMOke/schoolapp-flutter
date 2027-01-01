import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Les sorties vers les deux autres onglets, dans la coquille, comme un choix
/// du menu. L'adresse dit le niveau ou la classe.
abstract final class ClassDashNavigation {
  static const levelParam = 'level';
  static const classParam = 'class';

  static void openDistribution(BuildContext context, String levelId) => _open(
    context,
    MenuConstants.organisationId,
    AppLocalizations.of(context)!.clsDashToDistribution,
    {levelParam: levelId},
  );

  static void openLists(BuildContext context, String classroomId) => _open(
    context,
    MenuConstants.classesListId,
    AppLocalizations.of(context)!.clsDashToLists,
    {classParam: classroomId},
  );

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
        menuId: MenuConstants.classesMenuId,
        subMenuId: subMenuId,
        title: title,
      ),
    );
  }
}
