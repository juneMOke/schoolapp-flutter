import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/features/home/presentation/bloc/navigation_bloc.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_drawer.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_layout.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_navigation_mode.dart';
import 'package:school_app_flutter/features/home/presentation/widget/shell/shell_navigation_provider.dart';
import 'package:school_app_flutter/features/home/presentation/widget/sidebar.dart';
import 'package:school_app_flutter/features/home/presentation/widget/top_bar.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// Une page plein écran (hors coquille) qui garde le menu de l'école à
/// gauche, comme le dossier d'un élève (spec v2.2) : barre ancrée, ou rail
/// dont l'écusson ouvre le menu complet en tiroir ; rien sous le seuil du
/// tiroir (téléphone, 7" portrait), où la page garde tout l'écran.
///
/// Choisir un autre écran du menu quitte la page vers `/home/{sousMenu}` ;
/// la saisie en cours de la page pose sa question d'abord (le menu consulte
/// `RouteExitGuard.mayLeave`, puis `onExit` de la route ne la repose pas).
///
/// La page reçoit la largeur qui lui reste comme taille d'écran : ses
/// seuils (`MediaQuery.sizeOf`) se lisent sur ce qu'elle occupe vraiment.
class ShellSideMenuFrame extends StatefulWidget {
  /// Le sous-menu allumé dans le menu (celui d'où vient la page).
  final String subMenuId;
  final Widget child;

  /// La barre d'en-tête de la coquille reste elle aussi au-dessus de la page
  /// (compte et encaissement d'un élève, Finances v2). Faux par défaut.
  final bool topBar;

  const ShellSideMenuFrame({
    super.key,
    this.topBar = false,
    required this.subMenuId,
    required this.child,
  });

  @override
  State<ShellSideMenuFrame> createState() => _ShellSideMenuFrameState();
}

class _ShellSideMenuFrameState extends State<ShellSideMenuFrame> {
  final _scaffoldKey = GlobalKey<ScaffoldState>(debugLabel: 'side-menu');
  final _pageKey = GlobalKey(debugLabel: 'side-menu-page');

  @override
  Widget build(BuildContext context) {
    // Lue et non mesurée (`LayoutBuilder`) : déplacer la page pendant la mise
    // en page fait planter toute bulle ou tout menu qu'elle tient ouvert.
    final mode = ShellNavigationMode.forWidth(MediaQuery.sizeOf(context).width);
    final page = _page(besideMenu: !mode.isDrawer);
    if (mode.isDrawer) return page;
    final rail = mode == ShellNavigationMode.rail;
    return ShellNavigationProvider(
      subMenuId: widget.subMenuId,
      child: BlocListener<NavigationBloc, NavigationState>(
        // La sélection initiale du sous-menu d'origine arrive par un
        // événement, donc APRÈS l'abonnement : ce n'est pas un choix de
        // l'utilisateur, elle ne doit pas quitter la page (sinon le
        // dossier se referme aussitôt ouvert).
        listenWhen: (a, b) =>
            a.selectedSubMenuId != b.selectedSubMenuId &&
            b.selectedSubMenuId != widget.subMenuId,
        listener: (context, state) => GoRouter.maybeOf(
          context,
        )?.go(AppRoutesNames.homeSubMenuPath(state.selectedSubMenuId)),
        child: Scaffold(
          key: _scaffoldKey,
          drawerScrimColor: ShellLayout.drawerScrim,
          drawer: rail ? const ShellDrawer() : null,
          body: Row(
            children: [
              Sidebar(
                forceCollapsed: rail,
                onExpandRequested: rail
                    ? () => _scaffoldKey.currentState?.openDrawer()
                    : null,
              ),
              Expanded(
                child: widget.topBar
                    ? Column(
                        children: [
                          const TopBar(isCompact: false),
                          Expanded(child: page),
                        ],
                      )
                    : page,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// La page, à qui l'on dit la largeur qu'elle occupe vraiment.
  ///
  /// DÉPLACÉE d'une forme à l'autre, jamais remontée : sa saisie survit à une
  /// rotation qui fait paraître ou partir le menu. La clé est AU-DESSUS du
  /// `LayoutBuilder`, qui part avec elle : dessous, le déplacement se ferait
  /// pendant la mise en page. Même arbre avec ou sans menu, pour la même
  /// raison.
  Widget _page({required bool besideMenu}) => KeyedSubtree(
    key: _pageKey,
    child: LayoutBuilder(
      builder: (context, inner) {
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: besideMenu
              ? media
                    .copyWith(size: Size(inner.maxWidth, media.size.height))
                    .removePadding(removeLeft: true, removeTop: widget.topBar)
              : media,
          child: widget.child,
        );
      },
    ),
  );
}
