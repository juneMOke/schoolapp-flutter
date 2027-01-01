import 'dart:async';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/web/unload_guard.dart';

/// Protège une page de saisie contre les sorties qui ne passent pas par ses
/// boutons : **Précédent / Suivant du navigateur**, un lien, une adresse
/// tapée — et, sur le web, la fermeture ou le rechargement de l'onglet.
///
/// Sur le web, Précédent ne « dépile » pas : il change l'adresse, et GoRouter
/// remplace les pages sans consulter `PopScope`. Seul [GoRoute.onExit] est
/// consulté ; la route protégée déclare donc `onExit: RouteExitGuard.onExit`,
/// et la page répond par ce widget :
///
/// - [isBusy] : une écriture est en vol — on reste, sans question (quitter
///   au milieu d'un encaissement laisserait un geste à l'issue inconnue) ;
/// - [hasUnsavedWork] : une saisie serait perdue — [confirmExit] demande ;
/// - sinon la sortie est libre.
///
/// Les sorties décidées par la page elle-même (succès, sortie déjà confirmée)
/// appellent d'abord [release] : sans cela, `pop` consulterait aussi
/// `onExit` et la question serait posée deux fois.
class RouteExitGuard extends StatefulWidget {
  final bool Function() isBusy;
  final bool Function() hasUnsavedWork;
  final Future<bool> Function() confirmExit;
  final Widget child;

  const RouteExitGuard({
    super.key,
    this.isBusy = _never,
    required this.hasUnsavedWork,
    required this.confirmExit,
    required this.child,
  });

  static bool _never() => false;

  /// Les gardes montées, la plus récente en dernier : la page du dessus est
  /// celle qu'on quitte en premier.
  static final List<_RouteExitGuardState> _mounted = [];

  /// À poser sur la [GoRoute] de la page protégée.
  ///
  /// Consulte les gardes que cette sortie emporte : celle de la page quittée
  /// ([GoRouterState.pageKey]) et celles des pages poussées par-dessus sans
  /// route (`Navigator.push` : fiche d'un agent, puis son contrat). La plus
  /// haute qui a une saisie pose la question ; une réponse vaut pour toutes.
  static FutureOr<bool> onExit(BuildContext context, GoRouterState state) =>
      _consult([
        for (final guard in _mounted.reversed)
          if (!guard._released && guard._leftWith(state.pageKey)) guard,
      ]);

  /// [onExit] pour une route dont la page porte sa propre clé ([pageKey]) —
  /// la coquille, une seule page pour toutes ses adresses. GoRouter annonce
  /// la clé de SA correspondance, pas celle de la page : sans cela, les
  /// gardes des écrans de la coquille ne seraient jamais consultées quand
  /// Précédent change d'écran.
  ///
  /// La page de la coquille ne part pas avec l'adresse : ce qui est ouvert
  /// au-dessus d'elle (popin, menu, feuille) resterait affiché sur l'écran
  /// suivant. La sortie accordée le referme.
  static ExitCallback onExitOfPage(ValueKey<String> pageKey) =>
      (context, state) {
        final navigator = Navigator.of(context);
        final forced = _routerRefreshing;
        if (!forced && _heldByPopin(navigator)) return false;
        final leave = _consult([
          for (final guard in _mounted.reversed)
            if (!guard._released && guard._leftWith(pageKey)) guard,
        ], refreshFirst: true);
        return leave is Future<bool>
            ? leave.then(
                (leave) => leave && _closePopins(navigator, forced: forced),
              )
            : leave && _closePopins(navigator, forced: forced);
      };

  /// La popin du dessus refuse de se fermer (`PopScope` : paiement en vol,
  /// saisie à abandonner). On reste, et elle l'apprend comme par le bouton
  /// Retour : à elle de poser sa question. Une page gardée par ce widget
  /// répond, elle, dans [_consult].
  static bool _heldByPopin(NavigatorState navigator) {
    final top = _topRoute(navigator);
    if (top == null ||
        top.settings is Page ||
        top.popDisposition != RoutePopDisposition.doNotPop ||
        _mounted.any((guard) => !guard._released && guard._route == top)) {
      return false;
    }
    unawaited(navigator.maybePop());
    return true;
  }

  /// Referme tout ce qui est ouvert sans route au-dessus de la page. Faux si
  /// une popin verrouillée se trouvait dessous : on reste sur elle.
  ///
  /// [forced] (déconnexion, droit retiré) : retirées d'un coup, sans passer
  /// par leur sortie animée — une minuterie de confirmation encore en vie
  /// fermerait ensuite la page elle-même.
  static bool _closePopins(NavigatorState navigator, {required bool forced}) {
    while (navigator.mounted) {
      final top = _topRoute(navigator);
      if (top == null || top.settings is Page) return true;
      if (forced) {
        navigator.removeRoute(top);
      } else if (_heldByPopin(navigator)) {
        return false;
      } else {
        navigator.pop();
      }
    }
    return true;
  }

  static Route<Object?>? _topRoute(NavigatorState navigator) {
    Route<Object?>? top;
    navigator.popUntil((route) {
      top = route;
      return true;
    });
    return top;
  }

  /// Une sortie décidée **dans** la page, sans changer d'adresse d'abord :
  /// un écran du menu latéral, le retour d'un écran à niveaux. Consulte les
  /// gardes de la route de [context] — l'adresse ne change qu'après, quand
  /// l'écran gardé a déjà disparu, et [onExit] n'aurait plus personne à qui
  /// demander.
  ///
  /// Accordée après la question, la sortie lève ces gardes : le changement
  /// d'adresse qui suit ne la repose pas. Sans saisie, rien n'est levé ; et
  /// une garde levée dont l'écran reste finalement affiché (déconnexion
  /// échouée) se réarme à l'image suivante.
  static FutureOr<bool> mayLeave(BuildContext context) {
    final route = ModalRoute.of(context);
    return _consult([
      for (final guard in _mounted.reversed)
        if (!guard._released && guard._route == route) guard,
    ], closePageless: false);
  }

  /// [closePageless] : la sortie emporte la route — ses pages sans route
  /// doivent partir avec. Faux quand la page décide elle-même où aller.
  ///
  /// [refreshFirst] : une redirection du routeur passe avant une écriture en
  /// vol. Dans la coquille, l'écriture (un envoi, des notes) n'a pas d'issue
  /// incertaine à protéger, et la retenir laisserait l'utilisateur sans
  /// session : rien ne relance la redirection ensuite.
  static FutureOr<bool> _consult(
    List<_RouteExitGuardState> candidates, {
    bool closePageless = true,
    bool refreshFirst = false,
  }) {
    // Une garde démontée (écran déjà remplacé) n'a plus rien à protéger.
    final guards = [
      for (final guard in candidates)
        if (guard.mounted) guard,
    ];
    if (guards.isEmpty) return true;
    // Un rafraîchissement du routeur n'est pas une sortie demandée : il
    // recrée la page empilée (go_router #128122), ou applique une redirection
    // qui fait autorité (déconnexion, droit retiré). Aucune question.
    if (refreshFirst && _routerRefreshing) return true;
    if (guards.any((guard) => guard.widget.isBusy())) return false;
    if (_routerRefreshing) return true;
    final dirty = guards.where((guard) => guard.widget.hasUnsavedWork());
    if (dirty.isEmpty) return !closePageless || _leave(guards, closePageless);
    return dirty.first._confirm().then(
      (leave) => leave ? _leave(guards, closePageless) : false,
    );
  }

  /// Sortie accordée : les gardes se lèvent, et les pages sans route se
  /// referment — sans quoi elles resteraient affichées au-dessus d'une
  /// coquille dont l'adresse a changé.
  ///
  /// Une garde dont la page reste affichée se réarme à l'image suivante :
  /// `replace` vers une adresse qui garde la même page (la fiche neuve qui
  /// prend l'adresse de l'agent créé, `…/nouveau` → `…/{id}`) consulte
  /// `onExit` sans rien quitter. Levée pour de bon, la garde laisserait
  /// partir sans question la saisie faite ensuite.
  static bool _leave(List<_RouteExitGuardState> guards, bool closePageless) {
    // La réponse arrive après la question : l'écran a pu partir entre-temps.
    for (final guard in guards.where((guard) => guard.mounted)) {
      guard._release();
      if (closePageless) guard._closeIfPageless();
      guard._rearmIfStillShown();
    }
    return true;
  }

  static bool _routerRefreshing = false;

  /// Une page montée a une saisie en cours ou une écriture en vol. Lecture
  /// seule, pour qui doit attendre un moment calme avant d'interrompre
  /// (la fenêtre de mise à jour du poste de bureau).
  static bool get anyUnsavedWork => _mounted.any(
    (guard) =>
        guard.mounted &&
        !guard._released &&
        // Une page qui sort (animation de retrait) n'a plus rien à protéger.
        (guard._route?.isActive ?? true) &&
        (guard.widget.isBusy() || guard.widget.hasUnsavedWork()),
  );

  /// Notifie le routeur ([notify]) en signalant aux gardes que les sorties
  /// qui suivent viennent de ce rafraîchissement, jusqu'à l'image suivante.
  static void duringRouterRefresh(VoidCallback notify) {
    _routerRefreshing = true;
    try {
      notify();
    } finally {
      SchedulerBinding.instance
        ..addPostFrameCallback((_) => _routerRefreshing = false)
        ..ensureVisualUpdate();
    }
  }

  /// La page part d'elle-même : la prochaine sortie passe sans question.
  ///
  /// Appelé sous la garde, c'est elle qui est levée ; appelé depuis la page
  /// qui la construit (au-dessus d'elle), c'est la garde du dessus — celle de
  /// la page qu'on quitte.
  static void release(BuildContext context) =>
      (context.findAncestorStateOfType<_RouteExitGuardState>() ??
              _mounted.lastOrNull)
          ?._release();

  /// [release] pour un seul changement d'adresse que la page fait **sans
  /// partir** (`replace` vers sa nouvelle adresse) : la garde reprend dès
  /// l'image suivante, la saisie en cours reste protégée.
  static void releaseOnce(BuildContext context) {
    final guard =
        context.findAncestorStateOfType<_RouteExitGuardState>() ??
        _mounted.lastOrNull;
    guard
      ?.._release()
      .._rearmIfStillShown();
  }

  @override
  State<RouteExitGuard> createState() => _RouteExitGuardState();
}

class _RouteExitGuardState extends State<RouteExitGuard> {
  bool _released = false;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    RouteExitGuard._mounted.add(this);
  }

  @override
  void dispose() {
    RouteExitGuard._mounted.remove(this);
    setUnloadGuard(false, source: this);
    super.dispose();
  }

  void _release() {
    _released = true;
    setUnloadGuard(false, source: this);
  }

  ModalRoute<Object?>? get _route => mounted ? ModalRoute.of(context) : null;

  /// La page de cette garde part avec la page [pageKey] : c'est elle, ou
  /// une page sans route poussée au-dessus.
  bool _leftWith(ValueKey<String> pageKey) {
    final settings = ModalRoute.of(context)?.settings;
    return settings is! Page || settings.key == pageKey;
  }

  /// Une question à la fois : Précédent tapé deux fois ne superpose pas deux
  /// popins.
  Future<bool> _confirm() async {
    if (_asking) return false;
    _asking = true;
    try {
      return await widget.confirmExit();
    } finally {
      _asking = false;
    }
  }

  /// Referme ce que la sortie emporte : les pages sans route poussées
  /// au-dessus de celle de la garde (le panier au-dessus de la boutique, dans
  /// une coquille qui reste), puis la sienne si elle est sans route.
  void _closeIfPageless() {
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    final navigator = route.navigator;
    if (navigator == null) return;
    if (!route.isCurrent) {
      navigator.popUntil((top) => top == route || top.settings is Page);
    }
    if (route.settings is! Page && route.isActive) navigator.removeRoute(route);
  }

  /// Levée par une sortie accordée : si l'écran est encore là à l'image
  /// suivante — sa route toujours dans la pile, pas en train de partir — la
  /// sortie ne l'a pas emporté, et la garde reprend.
  void _rearmIfStillShown() {
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted || !_released) return;
        if (!(ModalRoute.of(context)?.isActive ?? false)) return;
        setState(() => _released = false);
      })
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    // Relu à chaque rendu de la page : c'est elle qui se reconstruit quand la
    // saisie change.
    setUnloadGuard(
      !_released && (widget.isBusy() || widget.hasUnsavedWork()),
      source: this,
    );
    return widget.child;
  }
}
