import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Va d'un écran de RH · Paie à un autre par son adresse d'[AppRoutesNames] :
/// dans la coquille, pour que le menu reste autour, la requête comprise.
abstract final class PayrollLinks {
  static const _module = '/${MenuConstants.hrPayrollMenuId}/';

  static String inShell(String path) => path.startsWith(_module)
      ? '${AppRoutesNames.homePath}/${path.substring(_module.length)}'
      : path;

  static void go(BuildContext context, String path) =>
      GoRouter.maybeOf(context)?.go(inShell(path));

  /// « Créer un arriéré », l'agent déjà choisi depuis son dossier.
  static String createArrear({String? staffMemberId}) => staffMemberId == null
      ? AppRoutesNames.hrPayrollCreateArrearPath
      : '${AppRoutesNames.hrPayrollCreateArrearPath}&agent=$staffMemberId';
}
