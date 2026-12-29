import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/auth/presentation/widgets/permission_gate.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// « Ouvrir le programme », par la coquille ou par sa route ; `null` si le
/// compte n'a pas accès aux cours.
VoidCallback? programmeOpener(BuildContext context) {
  if (!PermissionGate.allows(context, const [Perm.academicsCourseRead])) {
    return null;
  }
  return () {
    try {
      context.read<NavigationBloc>().add(
        SubMenuItemSelected(
          menuId: MenuConstants.coursesMenuId,
          subMenuId: MenuConstants.courseProgrammeId,
          title: AppLocalizations.of(context)!.subMenuCourseProgramme,
        ),
      );
    } on ProviderNotFoundException {
      GoRouter.maybeOf(context)?.go(AppRoutesNames.courseProgramme);
    }
  };
}
