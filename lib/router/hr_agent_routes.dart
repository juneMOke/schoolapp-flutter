import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/core/components/motion/et_motion.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/payroll/presentation/helpers/payroll_agent_navigation.dart';
import 'package:school_app_flutter/features/payroll/presentation/pages/payroll_agent_page.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/context/hr_agent_intent.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/pages/hr_agent_route_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_agent_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/pages/hr_presence_fiche_agent_page.dart';
import 'package:school_app_flutter/features/hr_presence/presentation/helpers/hr_presence_context.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// La fiche d'un agent, enfant de l'écran de la coquille qui l'a ouverte :
/// `/home/{sousMenu}/{agentId}` — sa fiche du personnel sous RH · Personnel,
/// sa présence du mois (`?mois=`) sous le tableau de bord de RH · Présences,
/// sa situation de paie sous RH · Paie ▸ Paie. Une adresse rechargée rebâtit la coquille
/// (même clé de page) et pose la fiche par-dessus ; Retour rend l'écran.
abstract final class HrAgentRoutes {
  /// Les écrans qui ouvrent une fiche d'agent — les autres sous-menus n'ont
  /// pas d'enfant : leur adresse à trois segments retombe sur l'écran.
  static const subMenuIds = {
    MenuConstants.hrPersonnelDashboardId,
    MenuConstants.hrPersonnelFileId,
    MenuConstants.hrPresenceDashboardId,
    MenuConstants.hrPresenceFicheId,
    MenuConstants.hrPresenceRecapId,
    ...PayrollAgentNavigation.origins,
  };

  /// Les écrans qui créent un agent.
  static const newAgentSubMenuIds = {
    MenuConstants.hrPersonnelDashboardId,
    MenuConstants.hrPersonnelFileId,
  };

  /// La fiche neuve : `/home/{sousMenu}/nouveau`. F5 la rouvre (vide : la
  /// saisie ne survit pas au rechargement), Précédent la referme. Une fois
  /// l'agent écrit, l'adresse devient la sienne.
  static GoRoute newAgent() => GoRoute(
    path: AppRoutesNames.hrNewAgentSegment,
    onExit: RouteExitGuard.onExit,
    redirect: (context, state) {
      final subMenuId = state.pathParameters['subMenuId'];
      return newAgentSubMenuIds.contains(subMenuId)
          ? null
          : AppRoutesNames.homeSubMenuPath(subMenuId);
    },
    pageBuilder: (context, state) {
      final extra = state.extra;
      return _staffPage(
        state,
        HrAgentRoutePage.create(
          subMenuId: state.pathParameters['subMenuId'] ?? '',
          prefill:
              state.uri.queryParameters[AppRoutesNames
                  .hrNewAgentPrefillParam] ??
              '',
          onClosed: extra is HrAgentIntent ? extra.onClosed : null,
        ),
      );
    },
  );

  static GoRoute agent() => GoRoute(
    path: ':agentId',
    // Précédent du navigateur : la même question qu'une saisie quittée.
    onExit: RouteExitGuard.onExit,
    redirect: (context, state) =>
        redirectFor(state.pathParameters['subMenuId']),
    pageBuilder: (context, state) {
      final extra = state.extra;
      final onClosed = extra is HrAgentIntent ? extra.onClosed : null;
      final subMenuId = state.pathParameters['subMenuId'];
      if (subMenuId == MenuConstants.hrPresenceDashboardId) {
        return MaterialPage<void>(
          key: state.pageKey,
          child: HrPresenceAgentPage(
            args: (
              agentId: state.pathParameters['agentId'] ?? '',
              month: state.uri.queryParameters[HrAgentAddress.monthParam],
              yearStart: null,
            ),
            onClosed: onClosed,
          ),
        );
      }
      if (subMenuId == MenuConstants.hrPresenceFicheId ||
          subMenuId == MenuConstants.hrPresenceRecapId) {
        final query = state.uri.queryParameters;
        return MaterialPage<void>(
          key: state.pageKey,
          child: HrPresenceFicheAgentPage(
            args: (
              agentId: state.pathParameters['agentId'] ?? '',
              yearly:
                  query[HrAgentAddress.viewParam] == HrAgentAddress.yearValue,
              month: query[HrAgentAddress.monthParam],
              yearStart: null,
            ),
            onClosed: onClosed,
            shellSubMenuId: subMenuId!,
          ),
        );
      }
      if (PayrollAgentNavigation.origins.contains(subMenuId)) {
        final query = state.uri.queryParameters;
        return MaterialPage<void>(
          key: state.pageKey,
          child: PayrollAgentPage(
            args: (
              agentId: state.pathParameters['agentId'] ?? '',
              month: query[HrAgentAddress.monthParam],
              shownMonth: query[HrAgentAddress.shownMonthParam],
              payslip:
                  query[HrAgentAddress.viewParam] ==
                  HrAgentAddress.payslipValue,
            ),
            onClosed: onClosed,
            shellSubMenuId: subMenuId!,
          ),
        );
      }
      return _staffPage(
        state,
        HrAgentRoutePage(
          subMenuId: state.pathParameters['subMenuId'] ?? '',
          agentId: state.pathParameters['agentId'] ?? '',
          onClosed: onClosed,
        ),
      );
    },
  );

  /// Spec Page agent M1, M7 : la fiche arrive et s'efface en fondu — d'un
  /// coup en mouvement réduit.
  static Page<void> _staffPage(GoRouterState state, Widget child) =>
      CustomTransitionPage<void>(
        key: state.pageKey,
        transitionDuration: AppMotion.windowVeil,
        reverseTransitionDuration: AppMotion.windowVeil,
        transitionsBuilder: (context, animation, _, child) =>
            etReduceMotion(context)
            ? child
            : FadeTransition(opacity: animation, child: child),
        child: child,
      );

  /// `null` sous un écran de RH · Personnel ; sinon l'écran lui-même.
  static String? redirectFor(String? subMenuId) =>
      subMenuIds.contains(subMenuId)
      ? null
      : AppRoutesNames.homeSubMenuPath(subMenuId);
}
