import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/features/home/presentation/pages/home_page.dart';
import 'package:school_app_flutter/router/app_router.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

class _MockContext extends Mock implements BuildContext {}

class _MockState extends Mock implements GoRouterState {}

/// Recette v2.2 : quitter l'assistant (brouillon gardé, inscription
/// confirmée, Précédent) revient à cette adresse. Elle rendait la liste nue,
/// sans menu ni barre : plus aucune sortie à l'écran.
void main() {
  GoRoute? find(List<RouteBase> routes, String path) {
    for (final route in routes) {
      if (route is GoRoute && route.path == path) return route;
      final inside = find(route.routes, path);
      if (inside != null) return inside;
    }
    return null;
  }

  test('la liste sous l’assistant garde la coquille et son menu', () {
    final route = find(
      AppRouter.buildRoutes(),
      AppRoutesNames.premiereInscription,
    )!;
    final page = route.builder!(_MockContext(), _MockState());
    expect(page, isA<HomePage>());
    expect((page as HomePage).subMenuId, MenuConstants.premiereInscriptionId);
    expect(
      route.routes.whereType<GoRoute>().map((r) => r.path),
      contains(AppRoutesNames.assistantSegment),
    );
  });
}
