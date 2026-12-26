import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/bloc/hr_personnel_cubit.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/context/hr_agent_intent.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/pages/hr_personnel_file_page.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_card.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';
import 'package:school_app_flutter/router/app_routes_names.dart';

import '../hr_file_fixture.dart';
import '../hr_personnel_builders.dart';
import 'hr_personnel_harness.dart';

/// Une fiche d'agent réduite à ce que le Fichier en attend : elle prévient en
/// se refermant.
class _AgentStub extends StatefulWidget {
  final GoRouterState route;

  const _AgentStub(this.route);

  @override
  State<_AgentStub> createState() => _AgentStubState();
}

class _AgentStubState extends State<_AgentStub> {
  @override
  void dispose() {
    (widget.route.extra! as HrAgentIntent).onClosed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Text('fiche ${widget.route.pathParameters['agentId']}'));
}

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

/// Qui lit le personnel, sans voir les pièces.
BlocProvider<AuthBloc> readerWithoutPieces() {
  final auth = _MockAuthBloc();
  whenListen(
    auth,
    const Stream<AuthState>.empty(),
    initialState: AuthState(
      status: AuthStatus.authenticated,
      permissions: [Perm.hrStaffRead.wire],
    ),
  );
  return BlocProvider<AuthBloc>.value(value: auth);
}

void main() {
  const path = '/home/${MenuConstants.hrPersonnelFileId}';
  late GoRouter router;
  late StaffFileSnapshot file;

  Future<HrPersonnelCubit> pump(
    WidgetTester tester, {
    String query = '',
    SyncStatus status = SyncStatus.offline,
    List<BlocProvider> providers = const [],
  }) async {
    router = GoRouter(
      initialLocation: '$path$query',
      routes: [
        GoRoute(
          path: AppRoutesNames.homeSubMenuRoute,
          pageBuilder: (_, _) => const MaterialPage<void>(
            key: ValueKey('home-shell'),
            child: Scaffold(body: HrPersonnelFileScreen()),
          ),
          routes: [
            GoRoute(path: ':agentId', builder: (_, state) => _AgentStub(state)),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    final source = MockStaffSnapshotSource();
    when(() => source.watch(any())).thenReturn(() {});
    when(source.pull).thenAnswer((_) async {});
    when(source.read).thenAnswer((_) async => Right(file));
    final cubit = await pumpHrScreen(
      tester,
      snapshot: file,
      router: router,
      source: source,
      network: networkAt(status),
      extraProviders: providers,
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  Map<String, String> address() =>
      router.routerDelegate.currentConfiguration.uri.queryParameters;

  List<String> shown(WidgetTester tester) => [
    for (final card in tester.widgetList<HrFileCard>(find.byType(HrFileCard)))
      card.row.member.id,
  ];

  group("l'adresse", () {
    setUp(() => file = mockupFile());

    testWidgets('contrat, synchro et catégorie se combinent', (tester) async {
      await pump(
        tester,
        query: '?categorie=teacher&contrat=vacataire&synchro=attente',
      );
      expect(shown(tester), ['kiala']);
      expect(find.text('1 agent sur 14'), findsOneWidget);
      expect(find.text("En attente d'envoi"), findsOneWidget);
    });

    testWidgets('ouvre la page demandée ; trop loin, la dernière', (
      tester,
    ) async {
      final cubit = await pump(tester, query: '?page=2');
      expect(find.text('13–14 sur 14 agents'), findsOneWidget);
      router.go('$path?page=9');
      await tester.pumpAndSettle();
      expect(cubit.state.query.isFiltering, isFalse);
      expect(find.text('13–14 sur 14 agents'), findsOneWidget);
    });

    testWidgets("n'écoute ni le tri ni la tranche d'ancienneté", (
      tester,
    ) async {
      await pump(tester, query: '?tri=oldest&anciennete=overTen');
      expect(find.text('1–12 sur 14 agents'), findsOneWidget);
      expect(shown(tester).first, 'bokele');
    });

    testWidgets("garde l'ordre alphabétique inversé", (tester) async {
      await pump(tester, query: '?tri=nameDescending');
      expect(shown(tester).first, 'tshibola');
    });

    testWidgets('« dossier incomplet » sans droit sur les pièces : ni puce, ni '
        'compte filtré', (tester) async {
      final cubit = await pump(
        tester,
        query: '?dossier=incomplet',
        providers: [readerWithoutPieces()],
      );
      expect(find.text('Dossier incomplet'), findsNothing);
      expect(find.text('Effacer les filtres'), findsNothing);
      expect(find.text('1–12 sur 14 agents'), findsOneWidget);
      expect(cubit.state.query.isFiltering, isFalse);
    });

    testWidgets('« dossier incomplet » avec ce droit : six agents', (
      tester,
    ) async {
      await pump(tester, query: '?dossier=incomplet');
      expect(find.text('Dossier incomplet'), findsOneWidget);
      expect(find.text('6 agents sur 14'), findsOneWidget);
    });

    testWidgets('une valeur inconnue vaut le défaut', (tester) async {
      await pump(tester, query: '?contrat=stagiaire&synchro=oui&page=x');
      expect(find.text('1–12 sur 14 agents'), findsOneWidget);
    });

    testWidgets('suit les gestes : un filtre retire la page', (tester) async {
      final cubit = await pump(tester);
      expect(address(), isEmpty);
      cubit.setPage(1);
      await tester.pumpAndSettle();
      expect(address(), {'page': '2'});

      await tester.ensureVisible(find.text('Enseignants'));
      await tester.tap(find.text('Enseignants'));
      await tester.pumpAndSettle();
      expect(address(), {'categorie': 'teacher'});

      await tester.tap(find.text('Vacataires'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('4 en attente'));
      await tester.pumpAndSettle();
      expect(address(), {
        'categorie': 'teacher',
        'contrat': 'vacataire',
        'synchro': 'attente',
      });

      await tester.tap(find.text('Effacer les filtres'));
      await tester.pumpAndSettle();
      expect(address(), isEmpty);
    });
  });

  group('créer', () {
    Map<String, String> asked() => router.state.uri.queryParameters;

    testWidgets('sans résultat : « Créer cet agent » emporte la recherche', (
      tester,
    ) async {
      file = mockupFile();
      await pump(tester);
      await tester.enterText(find.byType(EditableText), 'Mbuyi Tshala Rose');
      await tester.pumpAndSettle(const Duration(seconds: 1));
      await tester.tap(find.text('Créer cet agent'));
      await tester.pumpAndSettle();

      expect(find.text('fiche nouveau'), findsOneWidget);
      expect(asked(), {'nom': 'Mbuyi Tshala Rose'});
    });

    testWidgets('fichier vide : « Ajouter le premier agent » ouvre une fiche '
        'neuve', (tester) async {
      file = snapshotOf(const []);
      await pump(tester);
      await tester.tap(find.text('Ajouter le premier agent'));
      await tester.pumpAndSettle();

      expect(find.text('fiche nouveau'), findsOneWidget);
      expect(asked(), isEmpty);
    });
  });

  group("au retour d'une fiche", () {
    StaffMember staff(int i, {String job = 'Enseignant'}) => agent(
      'p$i',
      lastName: 'Agent${'$i'.padLeft(2, '0')}',
      middleName: null,
      firstName: 'Test',
      jobTitle: job,
      syncState: job == 'Enseignant'
          ? RecordSyncState.synced
          : RecordSyncState.pending,
      contracts: [period(StaffContractKind.permanent, id: 'c$i')],
    );

    /// Quinze permanents (deux pages) et un vacataire qu'un filtre écarte.
    StaffFileSnapshot files({
      String jobOf14 = 'Enseignant',
      StaffMember? more,
    }) => snapshotOf([
      for (var i = 1; i <= 15; i++)
        staff(i, job: i == 14 ? jobOf14 : 'Enseignant'),
      agent(
        'v',
        lastName: 'Vaca',
        contracts: [period(StaffContractKind.vacataire, id: 'cv')],
      ),
      ?more,
    ]);

    Map<String, Object?> flashes(WidgetTester tester) => {
      for (final card in tester.widgetList<HrFileCard>(find.byType(HrFileCard)))
        if (card.flash != null) card.row.member.id: card.flash,
    };

    setUp(() => file = files());

    testWidgets(
      'modifiée : le message, sa carte luit, filtres et page restent',
      (tester) async {
        final cubit = await pump(tester, query: '?contrat=permanent&page=2');
        expect(find.text('13–15 sur 15 agents'), findsOneWidget);
        cubit.setText('test');
        cubit.setPage(1);
        await tester.pumpAndSettle();

        await tester.ensureVisible(find.text('Agent14'));
        await tester.tap(find.text('Agent14'));
        await tester.pumpAndSettle();
        expect(find.text('fiche p14'), findsOneWidget);

        file = files(jobOf14: 'Préfet des études');
        router.pop();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        expect(
          find.text(
            'Fiche mise à jour\n'
            'Enregistré sur la tablette — partira au retour du réseau',
          ),
          findsOneWidget,
        );
        expect(flashes(tester).keys, ['p14']);
        expect(find.text('Préfet des études'), findsOneWidget);
        expect(cubit.state.query.contract, StaffContractFilter.permanent);
        expect(cubit.state.query.text, 'test');
        expect(find.text('13–15 sur 15 agents'), findsOneWidget);
        expect(address(), {'contrat': 'permanent', 'page': '2'});
        await tester.pumpAndSettle(const Duration(seconds: 5));
      },
    );

    testWidgets('sans rien changer : elle luit, sans message', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Agent03'));
      await tester.pumpAndSettle();
      router.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(flashes(tester).keys, ['p3']);
      expect(find.byType(SnackBar), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets("créé : le message dit l'agent et son matricule provisoire", (
      tester,
    ) async {
      final cubit = await pump(tester);
      cubit.setCategory(HrCategoryKey.teacher);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nouvel agent'));
      await tester.pumpAndSettle();
      expect(find.text('fiche nouveau'), findsOneWidget);

      file = files(
        more: agent(
          'neuf',
          lastName: 'Abeka',
          middleName: null,
          firstName: 'Rose',
          category: StaffCategory.teacher,
          staffNumber: null,
          provisionalNumber: 'PROV-AG-24109',
          syncState: RecordSyncState.pending,
        ),
      );
      router.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));

      expect(
        find.text(
          'Abeka Rose ajouté au fichier\n'
          'Enregistré sur la tablette · matricule provisoire PROV-AG-24109 — '
          'partira au retour du réseau',
        ),
        findsOneWidget,
      );
      expect(flashes(tester).keys, ['neuf']);
      expect(cubit.state.query.category, HrCategoryKey.teacher);
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });
  });
}
