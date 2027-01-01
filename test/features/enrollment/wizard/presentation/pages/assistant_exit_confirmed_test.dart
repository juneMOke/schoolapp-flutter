import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/school_level_group.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/enrollment_list_launch.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/level_proposal.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_state.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/pages/assistant_exit.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

/// I19 · R17 (liste v2.2, Q19) : quitter après une inscription confirmée
/// ouvre la liste sur la classe de l'élève, triée par nom, et lui confie le
/// message d'arrivée.
void main() {
  late EnrollmentListLaunch launch;

  setUp(() {
    launch = EnrollmentListLaunch();
    GetIt.I.registerSingleton<EnrollmentListLaunch>(launch);
  });

  tearDown(() => GetIt.I.reset());

  Future<GoRouter> pump(WidgetTester tester, AssistantState state) async {
    final router = GoRouter(
      initialLocation: '/start',
      routes: [
        GoRoute(
          path: '/start',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => AssistantExit(context).leaveConfirmed(state),
              child: const Text('quitter'),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutesNames.premiereInscription,
          builder: (_, _) => const Scaffold(body: Text('liste')),
        ),
      ],
    );
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.tap(find.text('quitter'));
    await tester.pumpAndSettle();
    return router;
  }

  const structure = [
    LevelGroupOption(
      group: SchoolLevelGroup(id: 'pri', name: 'Primaire', code: 'P'),
      levels: [
        SchoolLevel(
          id: 'p6',
          name: '6ème primaire',
          code: 'P6',
          displayOrder: 6,
          splitIntoClassrooms: false,
        ),
      ],
    ),
  ];

  testWidgets('classe connue : liste filtrée et message confié', (
    tester,
  ) async {
    final router = await pump(
      tester,
      const AssistantState(
        enrollmentId: 'e1',
        structure: structure,
        form: AssistantForm(
          target: AssistantTarget(levelGroupId: 'pri', levelId: 'p6'),
        ),
      ),
    );
    final uri = router.routerDelegate.currentConfiguration.uri;
    expect(uri.path, AppRoutesNames.premiereInscription);
    expect(uri.queryParameters.values, containsAll(['p6', 'pri']));
    final arrival = launch.takeFirstEnrollmentArrival();
    expect(arrival?.levelName, '6ème primaire');
    expect(arrival?.enrollmentId, 'e1');
  });

  testWidgets('sans classe : la liste nue, sans message', (tester) async {
    final router = await pump(tester, const AssistantState());
    final uri = router.routerDelegate.currentConfiguration.uri;
    expect(uri.toString(), AppRoutesNames.premiereInscription);
    expect(launch.takeFirstEnrollmentArrival(), isNull);
  });
}
