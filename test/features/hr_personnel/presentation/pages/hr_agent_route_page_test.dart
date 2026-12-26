import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_list_skeleton.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/context/hr_agent_intent.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/pages/hr_agent_route_page.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_snapshot_source.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_section_tabs.dart';
import 'package:school_app_flutter/features/staff/presentation/pages/staff_agent_page.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/states/staff_results_error_state.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';
import 'package:school_app_flutter/router/hr_agent_routes.dart';
import 'package:school_app_flutter/router/reflected_records_parser.dart';

import '../../../staff/presentation/pages/staff_agent_harness.dart';
import '../../../staff/staff_builders.dart' as staff;
import '../../hr_personnel_builders.dart';
import '../hr_personnel_harness.dart';

/// La fiche d'un agent a son adresse, `/home/{sousMenu}/{agentId}` : la liste
/// l'ouvre par-dessus elle, et une adresse rechargée la rouvre sur la
/// coquille, l'agent relu dans le fichier local.
class _MockConnectivity extends Mock implements ConnectivityService {}

void main() {
  final getIt = GetIt.instance;
  late MockStaffSnapshotSource source;
  late StaffAgentHarness h;
  late _MockConnectivity connectivity;
  const file = MenuConstants.hrPersonnelFileId;
  final agentA = agent(
    'a',
    lastName: 'Mayala',
    contracts: [period(StaffContractKind.vacataire)],
  );

  setUpAll(StaffAgentHarness.registerFallbacks);
  setUp(() {
    (h = StaffAgentHarness()).register(getIt);
    source = MockStaffSnapshotSource();
    when(() => source.watch(any())).thenReturn(() {});
    when(() => source.pull()).thenAnswer((_) async {});
    when(
      () => source.read(),
    ).thenAnswer((_) async => Right(snapshotOf([agentA])));
    getIt.registerFactory<StaffSnapshotSource>(() => source);
    connectivity = _MockConnectivity();
    when(() => connectivity.isOnline()).thenAnswer((_) async => true);
    getIt.registerSingleton<ConnectivityService>(connectivity);
  });
  tearDown(() async => getIt.reset());

  /// La coquille remplacée par une liste qui ouvre l'agent `a` comme le
  /// Fichier : `push` avec son intent.
  var closed = 0;

  Future<GoRouter> pump(WidgetTester tester, String location) async {
    closed = 0;
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1280, 900);
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: location,
      routes: [
        GoRoute(
          path: AppRoutesNames.homeSubMenuRoute,
          pageBuilder: (_, state) => MaterialPage<void>(
            key: const ValueKey('home-shell'),
            child: Scaffold(
              body: Builder(
                builder: (context) => TextButton(
                  onPressed: () => HrAgentIntent.open(
                    context,
                    subMenuId: file,
                    agentId: 'a',
                  ).then((_) => closed++),
                  child: Text('écran ${state.pathParameters['subMenuId']}'),
                ),
              ),
            ),
          ),
          routes: [HrAgentRoutes.newAgent(), HrAgentRoutes.agent()],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: ReflectedRecordsParser.configOf(router),
      ),
    );
    await tester.pump();
    await tester.pump();
    return router;
  }

  /// Transitions et `onExit` (asynchrone) : quelques images, sans
  /// `pumpAndSettle` — la fiche porte des indicateurs qui tournent.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Finder agentPage(String id) =>
      find.byWidgetPredicate((w) => w is StaffAgentPage && w.member?.id == id);

  testWidgets('ouverte depuis la liste : l\'agent relu, l\'adresse prise', (
    tester,
  ) async {
    await pump(tester, '/home/$file');
    await tester.tap(find.text('écran $file'));
    await settle(tester);

    expect(agentPage('a'), findsOneWidget);
    // Toujours relu : Suivant rejouerait sinon l'agent de l'ouverture.
    verify(() => source.read()).called(1);
    final reflected = ReflectedRecordsParser(
      GoRouter.of(tester.element(agentPage('a'))).routeInformationParser,
    );
    final router = GoRouter.of(tester.element(agentPage('a')));
    expect(
      reflected
          .restoreRouteInformation(router.routerDelegate.currentConfiguration)
          ?.uri
          .path,
      '/home/$file/a',
    );
  });

  testWidgets('Précédent du navigateur referme la fiche, et l\'écran le '
      'sait — le Future de push, lui, ne se termine pas', (tester) async {
    final router = await pump(tester, '/home/$file');
    await tester.tap(find.text('écran $file'));
    await settle(tester);
    expect(agentPage('a'), findsOneWidget);

    // Ce que fait Précédent : une nouvelle configuration, pas un pop.
    router.go('/home/$file');
    await settle(tester);

    expect(agentPage('a'), findsNothing);
    expect(closed, 1);
  });

  testWidgets('une adresse changée pour un autre agent montre cet agent, '
      'jamais celui d\'avant', (tester) async {
    when(() => source.read()).thenAnswer(
      (_) async => Right(snapshotOf([agentA, agent('b', lastName: 'Bokele')])),
    );
    final router = await pump(tester, '/home/$file/a');
    await settle(tester);
    expect(agentPage('a'), findsOneWidget);

    router.go('/home/$file/b');
    await settle(tester);

    expect(agentPage('a'), findsNothing);
    expect(agentPage('b'), findsOneWidget);
  });

  for (final reduce in [false, true]) {
    testWidgets('la fiche arrive en fondu, sans glisser (réduit : $reduce)', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: reduce);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pump(tester, '/home/$file');
      await tester.tap(find.text('écran $file'));
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));

      final page = find.byType(HrAgentRoutePage);
      expect(tester.getTopLeft(page), Offset.zero);
      final fades = tester.widgetList<FadeTransition>(
        find.ancestor(of: page, matching: find.byType(FadeTransition)),
      );
      expect(
        fades.any((fade) => fade.opacity.value < 1),
        reduce ? isFalse : isTrue,
      );
      await settle(tester);
    });
  }

  testWidgets('refermée par l\'appli : prévenu une seule fois', (tester) async {
    final router = await pump(tester, '/home/$file');
    await tester.tap(find.text('écran $file'));
    await settle(tester);

    router.pop();
    await settle(tester);

    expect(closed, 1);
  });

  testWidgets('rechargée : la coquille dessous, l\'agent relu avec son '
      'contrat du jour', (tester) async {
    final router = await pump(tester, '/home/$file/a');

    final page = tester.widget<StaffAgentPage>(agentPage('a'));
    expect(page.member?.contracts.single.kind, StaffContractKind.vacataire);
    expect(page.others.map((m) => m.id), ['a']);
    verifyNever(() => source.pull());

    router.pop();
    await settle(tester);
    expect(find.text('écran $file'), findsOneWidget);
  });

  testWidgets('un agent absent fait tirer une fois, puis se dit introuvable '
      '; le bouton rend l\'écran', (tester) async {
    await pump(tester, '/home/$file/inconnu');
    await tester.pump();

    verify(() => source.pull()).called(1);
    verify(() => source.read()).called(2);
    expect(find.text('Agent introuvable'), findsOneWidget);

    await tester.tap(find.text('Retour au personnel'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('écran $file'), findsOneWidget);
  });

  testWidgets('tiré, l\'agent arrivé s\'ouvre', (tester) async {
    var pulled = false;
    when(() => source.pull()).thenAnswer((_) async => pulled = true);
    when(
      () => source.read(),
    ).thenAnswer((_) async => Right(snapshotOf(pulled ? [agentA] : const [])));
    await pump(tester, '/home/$file/a');
    await tester.pump();

    expect(agentPage('a'), findsOneWidget);
  });

  testWidgets('rouverte, la fiche montre l\'agent tel qu\'il est devenu', (
    tester,
  ) async {
    final router = await pump(tester, '/home/$file');
    await tester.tap(find.text('écran $file'));
    await settle(tester);
    router.pop();
    await settle(tester);

    // Modifié entre-temps (enregistré, ou reçu du serveur).
    final renamed = agent('a', lastName: 'Mayala-Kongo');
    when(
      () => source.read(),
    ).thenAnswer((_) async => Right(snapshotOf([renamed])));
    await tester.tap(find.text('écran $file'));
    await settle(tester);

    expect(
      tester.widget<StaffAgentPage>(agentPage('a')).member!.lastName,
      'Mayala-Kongo',
    );
  });

  testWidgets('hors ligne, un agent absent : le réseau manque, pas l\'agent', (
    tester,
  ) async {
    when(() => connectivity.isOnline()).thenAnswer((_) async => false);
    await pump(tester, '/home/$file/inconnu');
    await settle(tester);

    expect(find.text('Agent introuvable'), findsNothing);
    expect(find.text('Pas de connexion'), findsOneWidget);
  });

  testWidgets('pendant la lecture, la sortie reste offerte', (tester) async {
    final slow = Completer<Either<Failure, StaffFileSnapshot>>();
    when(() => source.read()).thenAnswer((_) => slow.future);
    await pump(tester, '/home/$file/a');

    expect(find.byTooltip('Retour'), findsOneWidget);
    // Le bandeau et les sections sont déjà là, le chargement se lit.
    expect(find.text('Chargement de la fiche…'), findsOneWidget);
    expect(find.byType(StaffSectionTabs), findsOneWidget);
    expect(find.byType(EteeloListSkeleton), findsOneWidget);
    slow.complete(Right(snapshotOf([agentA])));
    await settle(tester);
  });

  testWidgets('une base illisible est une panne, pas un agent introuvable', (
    tester,
  ) async {
    when(() => source.read()).thenAnswer(
      (_) async =>
          const Left<Failure, StaffFileSnapshot>(StorageFailure('illisible')),
    );
    await pump(tester, '/home/$file/a');

    expect(find.byType(StaffResultsErrorState), findsOneWidget);
    verifyNever(() => source.pull());
  });

  testWidgets('sous un autre écran, l\'adresse retombe sur l\'écran', (
    tester,
  ) async {
    final router = await pump(tester, '/home/facturations/a');

    expect(find.text('écran facturations'), findsOneWidget);
    expect(
      router.routerDelegate.currentConfiguration.uri.path,
      '/home/facturations',
    );
  });

  group('une fiche neuve', () {
    String reflected(GoRouter router) =>
        ReflectedRecordsParser(router.routeInformationParser)
            .restoreRouteInformation(
              router.routerDelegate.currentConfiguration,
            )!
            .uri
            .toString();

    testWidgets('a son adresse : rechargée, elle se rouvre préremplie', (
      tester,
    ) async {
      await pump(tester, '/home/$file/nouveau?nom=Kabeya');
      await settle(tester);

      final page = tester.widget<StaffAgentPage>(find.byType(StaffAgentPage));
      expect(page.member, isNull);
      expect(page.prefill, 'Kabeya');
      expect(page.others.map((m) => m.id), ['a']);
    });

    testWidgets('ouverte depuis la liste, puis écrite : l\'adresse devient '
        'celle de l\'agent, sans rebâtir la page', (tester) async {
      final router = await pump(tester, '/home/$file');
      final context = tester.element(find.text('écran $file'));
      unawaited(
        HrAgentIntent.openNew(context, subMenuId: file, prefill: 'Kabeya'),
      );
      await settle(tester);
      expect(reflected(router), '/home/$file/nouveau?nom=Kabeya');
      final element = tester.element(find.byType(StaffAgentPage));

      tester.widget<StaffAgentPage>(find.byType(StaffAgentPage)).onAddress!(
        'a',
      );
      await settle(tester);

      expect(reflected(router), '/home/$file/a');
      expect(tester.element(find.byType(StaffAgentPage)), same(element));
    });

    testWidgets('son contrat échoue : l\'adresse change sans question, et la '
        'saisie reste gardée', (tester) async {
      when(
        () => h.addContract(any(), any()),
      ).thenAnswer((_) async => const Left(StorageFailure('disque plein')));
      when(
        () => h.load(any()),
      ).thenAnswer((_) async => Right(staff.member('ecrit')));
      final router = await pump(tester, '/home/$file/nouveau');
      await settle(tester);
      final cubit = tester
          .element(find.text('Continuer'))
          .read<StaffAgentCubit>();
      cubit
        ..updateDraft((_) => staff.completeDraft())
        ..updateContract(
          (_) => const StaffContractDraft(
            kind: StaffContractKind.permanent,
            effectiveFrom: '2026-09-29',
            amount: '250',
          ),
        );
      expect(await cubit.save(), isFalse);
      await settle(tester);

      expect(reflected(router), '/home/$file/ecrit');
      expect(find.text('Abandonner les modifications ?'), findsNothing);
      expect(cubit.state.contract?.amount, '250');

      router.go('/home/$file');
      await settle(tester);
      expect(find.text('Abandonner les modifications ?'), findsOneWidget);
    });

    testWidgets('contre-épreuve : hors de RH · Personnel, l\'adresse retombe '
        'sur l\'écran', (tester) async {
      final router = await pump(tester, '/home/paie/nouveau');

      expect(find.byType(StaffAgentPage), findsNothing);
      expect(router.routerDelegate.currentConfiguration.uri.path, '/home/paie');
    });
  });
}
