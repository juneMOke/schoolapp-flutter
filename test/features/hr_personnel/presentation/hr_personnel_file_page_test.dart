import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/auth/permissions.dart';
import 'package:school_app_flutter/core/components/dashboard/banner_tile.dart';
import 'package:school_app_flutter/core/components/popins/kuba_button.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_event.dart';
import 'package:school_app_flutter/features/auth/presentation/bloc/auth_state.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/pages/hr_personnel_file_page.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_card.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_table.dart';
import 'package:school_app_flutter/features/staff/domain/services/staff_file_query.dart';

import '../hr_file_fixture.dart';
import '../hr_personnel_builders.dart';
import 'hr_personnel_harness.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

void main() {
  const screen = HrPersonnelFileScreen();

  // La légende du pied reprend les mots des pastilles.
  Finder onCard(String text) =>
      find.descendant(of: find.byType(HrFileCard), matching: find.text(text));

  BannerTile tile(WidgetTester tester, String label) => tester
      .widgetList<BannerTile>(find.byType(BannerTile))
      .singleWhere((tile) => tile.label == label);

  testWidgets('les tuiles et le filtre Contrat comptent le fichier entier', (
    tester,
  ) async {
    await pumpHrScreen(tester, snapshot: mockupFile(), screen: screen);
    await tester.pumpAndSettle();

    expect(tile(tester, 'Enseignants').values.single.value, 7);
    expect(tile(tester, 'Administratifs').values.single.value, 5);
    expect(tile(tester, "Personnel d'appui").values.single.value, 2);
    expect(tile(tester, 'Dossiers à compléter').values.single.value, 6);
    expect(
      tile(tester, 'Enseignants').detail,
      '2 permanents · 3 vacataires · 2 conventionnés',
    );
    expect(find.bySemanticsLabel('Permanents, 6'), findsOneWidget);
    expect(find.bySemanticsLabel('Vacataires, 5'), findsOneWidget);
    expect(find.bySemanticsLabel('Conventionnés, 3'), findsOneWidget);
  });

  testWidgets('douze par page ; la page 2 porte les deux derniers', (
    tester,
  ) async {
    await pumpHrScreen(tester, snapshot: mockupFile(), screen: screen);
    await tester.pumpAndSettle();

    expect(find.byType(HrFileCard), findsNWidgets(12));
    expect(find.text('1–12 sur 14 agents'), findsOneWidget);
    await tester.ensureVisible(find.text('2').last);
    await tester.tap(find.text('2').last);
    await tester.pumpAndSettle();
    expect(find.byType(HrFileCard), findsNWidgets(2));
    expect(find.text('13–14 sur 14 agents'), findsOneWidget);
  });

  testWidgets('une tuile filtre, se retouche pour retirer, et se combine', (
    tester,
  ) async {
    final cubit = await pumpHrScreen(
      tester,
      snapshot: mockupFile(),
      screen: screen,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Enseignants'));
    await tester.pumpAndSettle();
    expect(find.byType(HrFileCard), findsNWidgets(7));
    expect(find.text('7 agents sur 14'), findsOneWidget);
    expect(tile(tester, 'Enseignants').selected, isTrue);

    cubit.setContract(StaffContractFilter.vacataire);
    await tester.pumpAndSettle();
    expect(find.byType(HrFileCard), findsNWidgets(3));

    await tester.tap(find.text('Enseignants'));
    await tester.pumpAndSettle();
    expect(find.byType(HrFileCard), findsNWidgets(5));

    await tester.tap(find.text('Effacer les filtres'));
    await tester.pumpAndSettle();
    expect(find.text('1–12 sur 14 agents'), findsOneWidget);
    expect(find.text('Effacer les filtres'), findsNothing);
  });

  testWidgets('« Dossiers à compléter » pose une puce qui se retire', (
    tester,
  ) async {
    await pumpHrScreen(tester, snapshot: mockupFile(), screen: screen);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dossiers à compléter'));
    await tester.pumpAndSettle();

    expect(find.byType(HrFileCard), findsNWidgets(6));
    await tester.tap(find.byTooltip('Retirer ce filtre'));
    await tester.pumpAndSettle();
    expect(find.text('1–12 sur 14 agents'), findsOneWidget);
  });

  testWidgets('la recherche filtre, sa croix la vide', (tester) async {
    await pumpHrScreen(tester, snapshot: mockupFile(), screen: screen);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'econome');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.byType(HrFileCard), findsOneWidget);
    expect(find.text('1 agent sur 14'), findsOneWidget);

    await tester.tap(find.byTooltip('Effacer la recherche'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('1–12 sur 14 agents'), findsOneWidget);
  });

  testWidgets('hors ligne : la pastille compte les agents, les montre', (
    tester,
  ) async {
    await pumpHrScreen(
      tester,
      snapshot: mockupFile(),
      screen: screen,
      network: networkAt(SyncStatus.offline),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hors ligne'), findsOneWidget);
    expect(find.text('PROV-AG-24109'), findsOneWidget);

    await tester.tap(find.text('4 en attente'));
    await tester.pumpAndSettle();
    expect(find.byType(HrFileCard), findsNWidgets(4));
    expect(find.text("En attente d'envoi"), findsOneWidget);
  });

  testWidgets('une seule zone vivante dit les envois, échecs compris', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpHrScreen(
      tester,
      snapshot: mockupFile(sync: {'kasongo': RecordSyncState.failed}),
      screen: screen,
      network: networkAt(SyncStatus.offline),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(HrFileCard),
        matching: find.byWidgetPredicate(
          (w) => w is Semantics && (w.properties.liveRegion ?? false),
        ),
      ),
      findsNothing,
    );
    expect(
      find.bySemanticsLabel("Hors ligne, 4 en attente, 1 échec d'envoi"),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('un filtre rejoue la cascade des cartes et des lignes ; une '
      'frappe, non', (tester) async {
    await pumpHrScreen(tester, snapshot: mockupFile(), screen: screen);
    await tester.pumpAndSettle();

    /// L'opacité de la ligne ou de la carte de Bokele, premier avant comme après :
    /// une carte qui change de place se remonte, et rejouerait de toute façon.
    double bokele() => tester
        .widget<Opacity>(
          find
              .descendant(
                of: find.byKey(const ValueKey('bokele')),
                matching: find.byType(Opacity),
              )
              .first,
        )
        .opacity;

    for (final mode in ['Cartes', 'Liste']) {
      await tester.tap(find.text(mode));
      await tester.pumpAndSettle();
      expect(bokele(), 1);

      await tester.tap(find.text('Permanents'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      expect(bokele(), lessThan(1), reason: mode);
      await tester.pumpAndSettle();
      expect(bokele(), 1);

      await tester.tap(find.text('Tous'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText), 'bokele');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();
      expect(find.text('1 agent sur 14'), findsOneWidget);
      expect(bokele(), 1, reason: mode);
      await tester.enterText(find.byType(EditableText), '');
      await tester.pumpAndSettle(const Duration(seconds: 1));
    }

    reduceMotion(tester);
    await tester.pump();
    await tester.tap(find.text('Permanents'));
    await tester.pump();
    expect(bokele(), 1);
    await tester.pumpAndSettle();
  });

  testWidgets('pendant un envoi, ce qui attend part ; le reste ne bouge pas', (
    tester,
  ) async {
    await pumpHrScreen(
      tester,
      snapshot: mockupFile(),
      screen: screen,
      network: networkAt(SyncStatus.syncing),
    );
    // La roue tourne sans fin : pas de `pumpAndSettle`.
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Envoi…'), findsNWidgets(3));
    expect(onCard('Sur la tablette'), findsNothing);
    expect(find.text('Synchro'), findsNWidgets(9));
    expect(find.text('envoi en cours'), findsOneWidget);
  });

  testWidgets('un refus : « Réessayer » relance sans ouvrir la fiche', (
    tester,
  ) async {
    final source = MockStaffSnapshotSource();
    when(() => source.watch(any())).thenReturn(() {});
    when(source.pull).thenAnswer((_) async {});
    var sync = RecordSyncState.failed;
    when(
      source.read,
    ).thenAnswer((_) async => Right(mockupFile(sync: {'kasongo': sync})));
    when(() => source.resend('kasongo')).thenAnswer((_) async {
      sync = RecordSyncState.pending;
      return const Right(1);
    });
    final network = networkAt(SyncStatus.syncConflict);
    await pumpHrScreen(
      tester,
      snapshot: mockupFile(),
      screen: screen,
      source: source,
      network: network,
    );
    await tester.pumpAndSettle();
    expect(onCard("Échec d'envoi"), findsOneWidget);

    await tester.ensureVisible(find.text('Réessayer'));
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();

    verify(() => source.resend('kasongo')).called(1);
    verify(network.notifyLocalWrite).called(1);
    expect(find.text("Échec d'envoi"), findsNothing);
    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets("l'en-tête « Agent » inverse l'ordre de la liste", (
    tester,
  ) async {
    await pumpHrScreen(tester, snapshot: mockupFile(), screen: screen);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Liste'));
    await tester.pumpAndSettle();

    String first() => tester
        .widget<HrFileTable>(find.byType(HrFileTable))
        .rows
        .first
        .member
        .lastName;
    expect(first(), 'Bokele');
    await tester.tap(find.text('AGENT'));
    await tester.pumpAndSettle();
    expect(first(), 'Tshibola');
  });

  testWidgets('sans résultat : la recherche se propose à la création', (
    tester,
  ) async {
    final cubit = await pumpHrScreen(
      tester,
      snapshot: mockupFile(),
      screen: screen,
    );
    cubit.setText('Mbuyi Tshala Rose');
    await tester.pumpAndSettle();
    expect(find.text('Aucun agent trouvé'), findsOneWidget);
    expect(find.textContaining('« Mbuyi Tshala Rose »'), findsOneWidget);
    expect(find.text('Créer cet agent'), findsOneWidget);

    cubit
      ..clearFilters()
      ..setCategory(HrCategoryKey.support)
      ..setContract(StaffContractFilter.permanent);
    await tester.pumpAndSettle();
    expect(
      find.text('Aucun agent ne correspond à ces filtres.'),
      findsOneWidget,
    );
    expect(find.text('Créer cet agent'), findsNothing);
  });

  testWidgets('un fichier vide propose le premier agent, sans tuile', (
    tester,
  ) async {
    await pumpHrScreen(tester, snapshot: snapshotOf(const []), screen: screen);
    await tester.pumpAndSettle();
    expect(find.text('Aucun agent dans le fichier'), findsOneWidget);
    expect(find.text('Ajouter le premier agent'), findsOneWidget);
    expect(find.byType(BannerTile), findsNothing);
    expect(find.text('Permanents'), findsNothing);
  });

  testWidgets('jamais téléchargé : dit tel, mais créer reste possible', (
    tester,
  ) async {
    await pumpHrScreen(
      tester,
      snapshot: snapshotOf(const [], hasEverSynced: false),
      screen: screen,
    );
    await tester.pumpAndSettle();
    expect(find.text('Pas de connexion'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
    expect(find.text('Nouvel agent'), findsOneWidget);
    expect(find.byType(EditableText), findsNothing);
  });

  testWidgets('une base illisible bloque aussi la création', (tester) async {
    final source = MockStaffSnapshotSource();
    when(() => source.watch(any())).thenReturn(() {});
    when(source.pull).thenAnswer((_) async {});
    when(
      source.read,
    ).thenAnswer((_) async => const Left(StorageFailure('illisible')));
    await pumpHrScreen(
      tester,
      snapshot: mockupFile(),
      screen: screen,
      source: source,
    );
    await tester.pumpAndSettle();
    expect(find.text('Lecture impossible'), findsOneWidget);
    // Affiché, mais désarmé : la fiche ne s'enregistrerait pas.
    expect(find.text('Nouvel agent'), findsOneWidget);
    expect(
      tester
          .widget<KubaButton>(find.widgetWithText(KubaButton, 'Nouvel agent'))
          .onPressed,
      isNull,
    );
    expect(find.byType(BannerTile), findsNothing);
  });

  testWidgets('en lecture seule : ni création, ni pièces, ni jauge', (
    tester,
  ) async {
    final auth = _MockAuthBloc();
    whenListen(
      auth,
      const Stream<AuthState>.empty(),
      initialState: AuthState(
        status: AuthStatus.authenticated,
        permissions: [Perm.hrStaffRead.wire],
      ),
    );
    await pumpHrScreen(
      tester,
      snapshot: mockupFile(),
      screen: screen,
      extraProviders: [BlocProvider<AuthBloc>.value(value: auth)],
    );
    await tester.pumpAndSettle();

    expect(find.text('Nouvel agent'), findsNothing);
    expect(find.byType(BannerTile), findsNWidgets(3));
    expect(find.text('Dossier complet'), findsNothing);
    await tester.tap(find.text('Liste'));
    await tester.pumpAndSettle();
    expect(find.text('DOSSIER'), findsNothing);
  });
}
