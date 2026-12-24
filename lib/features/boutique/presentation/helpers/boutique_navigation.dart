import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/boutique/domain/dash/shop_dash_window.dart';
import 'package:school_app_flutter/features/boutique/domain/stock_page/stock_shelf.dart';
import 'package:school_app_flutter/features/boutique/presentation/dash/helpers/shop_dash_address.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/bloc/boutique_stock_state.dart';
import 'package:school_app_flutter/features/boutique/presentation/stock/helpers/boutique_stock_address.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Ouvre la caisse boutique depuis son tableau de bord.
///
/// Dans la coquille, par la navigation interne : la route de la caisse vit
/// hors coquille, et un `context.go` y affichait la page nue — ni barre
/// latérale ni retour, le retour Android fermait l'application. Hors coquille
/// (tableau de bord ouvert par sa route), par la route de la caisse.
void openBoutiqueTill(BuildContext context) => _openSubMenu(
  context,
  subMenuId: MenuConstants.boutiqueAchatsId,
  title: AppLocalizations.of(context)!.subMenuBoutiqueTill,
  route: AppRoutesNames.boutiqueAchats,
);

/// Le journal du jour, après une vente.
void openBoutiqueJournal(BuildContext context) => _openWith(
  context,
  subMenuId: MenuConstants.boutiqueDashboardId,
  route: AppRoutesNames.boutiqueDashboard,
  params: const ShopDashAddress(
    view: ShopDashView.journal,
    window: ShopDashWindow(ShopPeriod.today),
  ).toParams(),
);

/// Articles et stock, sur ce qui manque ou va manquer.
void openBoutiqueStockWatch(BuildContext context) => _openWith(
  context,
  subMenuId: MenuConstants.boutiqueStockId,
  route: AppRoutesNames.boutiqueStock,
  params: {BoutiqueStockAddress.tile: StockTile.watch.key},
);

/// Articles et stock, sur les mouvements.
void openBoutiqueStockMovements(BuildContext context) => _openWith(
  context,
  subMenuId: MenuConstants.boutiqueStockId,
  route: AppRoutesNames.boutiqueStock,
  params: {BoutiqueStockAddress.tab: BoutiqueStockTab.movements.key},
);

/// Une page ouverte sur une question passe par son adresse, dans la coquille
/// si on y est déjà.
void _openWith(
  BuildContext context, {
  required String subMenuId,
  required String route,
  required Map<String, String?> params,
}) {
  final router = GoRouter.maybeOf(context);
  if (router == null) return;
  router.go(
    Uri(
      path: _navigationOf(context) == null
          ? route
          : AppRoutesNames.homeSubMenuPath(subMenuId),
      queryParameters: {for (final e in params.entries) e.key: ?e.value},
    ).toString(),
  );
}

NavigationBloc? _navigationOf(BuildContext context) {
  try {
    return context.read<NavigationBloc>();
  } on ProviderNotFoundException {
    return null;
  }
}

void _openSubMenu(
  BuildContext context, {
  required String subMenuId,
  required String title,
  required String route,
}) {
  final navigation = _navigationOf(context);
  if (navigation != null) {
    navigation.add(
      SubMenuItemSelected(
        menuId: MenuConstants.boutiqueMenuId,
        subMenuId: subMenuId,
        title: title,
      ),
    );
    return;
  }
  GoRouter.maybeOf(context)?.go(route);
}
