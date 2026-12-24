import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_address.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// L'ancienne adresse d'une fiche de vente
/// (`…/boutique-tableau-de-bord/vente/{saleId}`) : la fiche est une popin du
/// journal depuis la v2, un favori mène au journal.
abstract final class BoutiqueSaleRoutes {
  static GoRoute sale() => GoRoute(
    path: AppRoutesNames.boutiqueSaleRoute,
    redirect: (context, state) {
      final subMenuId = state.pathParameters['subMenuId'];
      if (subMenuId == null) return journalOf(AppRoutesNames.boutiqueDashboard);
      final path = AppRoutesNames.homeSubMenuPath(subMenuId);
      // Sous un autre écran de la coquille, l'adresse retombe sur l'écran.
      return subMenuId == MenuConstants.boutiqueDashboardId
          ? journalOf(path)
          : path;
    },
  );

  /// Le journal des ventes, sous l'adresse [path] du tableau de bord.
  static String journalOf(String path) => Uri(
    path: path,
    queryParameters: const {
      ShopDashAddress.viewParam: ShopDashAddress.journalWord,
    },
  ).toString();
}
