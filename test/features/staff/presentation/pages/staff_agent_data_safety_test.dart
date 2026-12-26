import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_dossier_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_dossier_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/pages/staff_agent_view.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_branches_field.dart';

import '../../staff_builders.dart';
import 'staff_agent_harness.dart';
import 'staff_agent_page_test.dart' show contract, fullAgent;

/// Rien de ce qui a été saisi ou photographié ne se perd en silence, ni ne
/// part dans le dossier d'un autre.
void main() {
  final getIt = GetIt.instance;
  late StaffAgentHarness h;
  final piece = CapturedDocument(
    bytes: Uint8List.fromList(const [1, 2, 3]),
    mimeType: DocumentMimeType.jpeg,
    source: DocumentCaptureSource.scan,
    sha256Hex: 'abc',
    capturedAt: DateTime.utc(2026, 9, 29),
  );
  const salary = StaffContractDraft(
    kind: StaffContractKind.permanent,
    effectiveFrom: '2026-09-29',
    amount: '250',
  );
  final keptDraft = StaffCreationDraft(
    member: completeDraft(),
    contract: salary,
    step: 3,
  );

  setUpAll(() {
    StaffAgentHarness.registerFallbacks();
    registerFallbackValue(piece);
  });
  setUp(() {
    (h = StaffAgentHarness()).register(getIt);
    when(() => h.load(any())).thenAnswer((_) async => Right(fullAgent()));
    when(
      () => h.loadContracts('m-1'),
    ).thenAnswer((_) async => const Right([contract]));
    when(() => h.loadDossier(any())).thenAnswer(
      (_) async => const Right(
        StaffDossierSnapshot(types: documentTypes, documents: []),
      ),
    );
    when(
      () => h.addDocument(any(), any(), any()),
    ).thenAnswer((_) async => const Right(unit));
  });
  tearDown(() async => getIt.reset());

  BuildContext page(WidgetTester tester) => tester.element(
    find
        .descendant(
          of: find.byType(StaffAgentView),
          matching: find.byType(Scaffold),
        )
        .first,
  );
  StaffAgentCubit agent(WidgetTester tester) =>
      page(tester).read<StaffAgentCubit>();
  StaffDossierCubit dossier(WidgetTester tester) =>
      page(tester).read<StaffDossierCubit>();
  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await StaffAgentHarness.settle(tester);
  }

  Future<void> quiet(WidgetTester tester) =>
      tester.pumpAndSettle(const Duration(seconds: 5));

  final subjects = find.descendant(
    of: find.byType(StaffBranchesField),
    matching: find.byType(EditableText),
  );

  group('pièces photographiées', () {
    testWidgets('« Recommencer » les oublie avec la fiche', (tester) async {
      when(() => h.loadDraft()).thenAnswer((_) async => Right(keptDraft));
      await h.pump(tester);
      dossier(tester).hold('ID', piece);
      await StaffAgentHarness.settle(tester);

      await agent(tester).discardDraft();
      await StaffAgentHarness.settle(tester);

      expect(dossier(tester).state.held, isEmpty);
      await quiet(tester);
    });

    testWidgets('« Reprendre » oublie celles de la saisie remplacée', (
      tester,
    ) async {
      when(() => h.loadDraft()).thenAnswer((_) async => Right(keptDraft));
      await h.pump(tester, prefill: 'Zola');
      dossier(tester).hold('ID', piece);
      await StaffAgentHarness.settle(tester);

      await tap(tester, 'Reprendre');

      expect(agent(tester).state.draft, completeDraft());
      expect(dossier(tester).state.held, isEmpty);
      await quiet(tester);
    });

    testWidgets('supprimer un brouillon seulement proposé garde la saisie '
        'et ses pièces', (tester) async {
      when(() => h.loadDraft()).thenAnswer((_) async => Right(keptDraft));
      await h.pump(tester, prefill: 'Zola');
      dossier(tester).hold('ID', piece);
      await StaffAgentHarness.settle(tester);

      await tap(tester, 'Supprimer');

      expect(agent(tester).state.draft.lastName, 'Zola');
      expect(dossier(tester).state.held, {'ID': piece});
      await quiet(tester);
    });

    testWidgets('non enregistrée : dite avec la création, gardée, réessayée', (
      tester,
    ) async {
      when(
        () => h.addDocument(any(), any(), any()),
      ).thenAnswer((_) async => const Left(StorageFailure('disque plein')));
      when(() => h.loadDraft()).thenAnswer((_) async => Right(keptDraft));
      await h.pump(tester);
      dossier(tester).hold('ID', piece);
      await StaffAgentHarness.settle(tester);
      await tap(tester, "Enregistrer l'agent");

      expect(find.textContaining('ajouté au fichier'), findsOneWidget);
      expect(
        find.textContaining("Pièce non enregistrée : Pièce d'identité"),
        findsOneWidget,
      );
      expect(dossier(tester).state.held, {'ID': piece});

      when(
        () => h.addDocument(any(), any(), any()),
      ).thenAnswer((_) async => const Right(unit));
      await quiet(tester);
      await tap(tester, 'Réessayer');

      expect(dossier(tester).state.held, isEmpty);
      verify(() => h.addDocument(any(), 'ID', piece)).called(2);
      await quiet(tester);
    });

    testWidgets('la quitter sans la réessayer se confirme', (tester) async {
      when(
        () => h.addDocument(any(), any(), any()),
      ).thenAnswer((_) async => const Left(StorageFailure('disque plein')));
      when(() => h.loadDraft()).thenAnswer((_) async => Right(keptDraft));
      await h.pump(tester);
      dossier(tester).hold('ID', piece);
      await StaffAgentHarness.settle(tester);
      await tap(tester, "Enregistrer l'agent");
      await quiet(tester);

      await tap(tester, 'Fermer');

      expect(find.textContaining('sera perdue'), findsOneWidget);
      await quiet(tester);
    });

    testWidgets('prise pendant l enregistrement : versée elle aussi', (
      tester,
    ) async {
      final first = Completer<Either<Failure, Unit>>();
      when(
        () => h.addDocument(any(), 'ID', any()),
      ).thenAnswer((_) => first.future);
      when(() => h.loadDraft()).thenAnswer((_) async => Right(keptDraft));
      await h.pump(tester);
      dossier(tester).hold('ID', piece);
      unawaited(agent(tester).save());
      await StaffAgentHarness.settle(tester);
      dossier(tester).hold('DP', piece);
      first.complete(const Left(StorageFailure()));
      await StaffAgentHarness.settle(tester);

      verify(() => h.addDocument(any(), 'DP', piece)).called(1);
      expect(dossier(tester).state.held.keys, ['ID']);
      await quiet(tester);
    });
  });

  group('brouillon d un autre', () {
    testWidgets('enregistrer n efface pas celui qui était proposé', (
      tester,
    ) async {
      when(() => h.loadDraft()).thenAnswer((_) async => Right(keptDraft));
      await h.pump(tester, prefill: 'Zola');
      agent(tester)
        ..updateDraft((d) => completeDraft().copyWith(lastName: 'Zola'))
        ..updateContract((_) => salary);
      expect(await agent(tester).save(), isTrue);
      await StaffAgentHarness.settle(tester);

      verifyNever(() => h.clearDraft());
      await quiet(tester);
    });

    testWidgets('« Garder » prévient qu il le remplace', (tester) async {
      when(() => h.loadDraft()).thenAnswer((_) async => Right(keptDraft));
      await h.pump(tester, prefill: 'Zola');
      agent(tester).updateDraft((d) => d.copyWith(firstName: 'Ana'));
      await StaffAgentHarness.settle(tester);
      await tap(tester, 'Annuler');

      expect(
        find.textContaining('remplacera le brouillon qui attend'),
        findsOneWidget,
      );
      await quiet(tester);
    });

    testWidgets('contre-épreuve : sans autre brouillon, rien à remplacer', (
      tester,
    ) async {
      await h.pump(tester);
      agent(tester).updateDraft((d) => d.copyWith(firstName: 'Ana'));
      await StaffAgentHarness.settle(tester);
      await tap(tester, 'Annuler');

      expect(find.text('Quitter la création ?'), findsOneWidget);
      expect(find.textContaining('remplacera'), findsNothing);
      await quiet(tester);
    });
  });

  group('matière tapée sans la valider', () {
    Future<void> type(WidgetTester tester) async {
      await h.pump(tester, member: fullAgent());
      await tap(tester, 'Modifier le profil');
      await StaffAgentHarness.openStep(tester, 'Poste & contrat');
      await tester.enterText(subjects, 'physique');
      await StaffAgentHarness.settle(tester);
    }

    testWidgets('gardée en changeant de section', (tester) async {
      await type(tester);
      await StaffAgentHarness.openStep(tester, 'Adresse');

      expect(agent(tester).state.draft.branches, contains('Physique'));
      await quiet(tester);
    });

    testWidgets('quitter pose la question', (tester) async {
      await type(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await StaffAgentHarness.settle(tester);

      expect(find.text('Abandonner les modifications ?'), findsOneWidget);
      await quiet(tester);
    });
  });

  testWidgets('rien ne se saisit pendant l enregistrement', (tester) async {
    final saving = Completer<Either<Failure, String>>();
    when(() => h.save(any())).thenAnswer((_) => saving.future);
    await h.pump(tester, member: fullAgent());
    await tap(tester, 'Modifier le profil');
    agent(tester).updateDraft((d) => d.copyWith(firstName: 'Paul'));
    await StaffAgentHarness.settle(tester);
    await tester.tap(find.text('Enregistrer'));
    await StaffAgentHarness.settle(tester);
    expect(agent(tester).state.saving, isTrue);

    agent(tester).updateDraft((d) => d.copyWith(firstName: 'Perdu'));
    expect(agent(tester).state.draft.firstName, 'Paul');
    await tester.tap(find.text('Féminin'), warnIfMissed: false);
    await StaffAgentHarness.settle(tester);
    expect(agent(tester).state.draft.sex, StaffSex.male);
    expect(find.text('Féminin').hitTestable(), findsNothing);

    saving.complete(const Right('m-1'));
    await quiet(tester);
  });

  group('deux postes', () {
    testWidgets('seuls les champs changés ici repartent', (tester) async {
      await h.pump(tester, member: fullAgent());
      await tap(tester, 'Modifier le profil');
      agent(tester).updateDraft((d) => d.copyWith(firstName: 'Paul'));
      // L'autre poste a corrigé le téléphone entre-temps.
      when(
        () => h.load(any()),
      ).thenAnswer((_) async => Right(fullAgent(phone: '+243990000001')));
      await tester.tap(find.text('Enregistrer'));
      await StaffAgentHarness.settle(tester);

      final sent =
          verify(() => h.save(captureAny())).captured.single
              as StaffMemberDraft;
      expect(sent.firstName, 'Paul');
      expect(sent.phone, '+243990000001');
      await quiet(tester);
    });

    testWidgets('une fiche refusée repart inchangée', (tester) async {
      final refused = fullAgent(syncState: RecordSyncState.failed);
      when(() => h.load(any())).thenAnswer((_) async => Right(refused));
      await h.pump(tester, member: refused);
      await tap(tester, 'Modifier le profil');
      await tester.tap(find.text('Enregistrer'));
      await StaffAgentHarness.settle(tester);

      final sent =
          verify(() => h.save(captureAny())).captured.single
              as StaffMemberDraft;
      expect(sent, StaffMemberDraft.of(refused));
      await quiet(tester);
    });
  });

  group('arrêtée entre la fiche et son contrat', () {
    testWidgets('le contrat saisi est repris', (tester) async {
      when(() => h.loadDraft()).thenAnswer((_) async => Right(keptDraft));
      final written = member('new');
      when(() => h.load(any())).thenAnswer((_) async => Right(written));
      await h.pump(tester, others: [written]);

      final state = agent(tester).state;
      expect(state.member?.id, 'new');
      expect(state.mode, StaffAgentMode.edit);
      expect(state.contract, salary);
      expect(state.step, StaffAgentState.jobStep);
      verifyNever(() => h.clearDraft());

      await tester.tap(find.text('Enregistrer'));
      await StaffAgentHarness.settle(tester);
      verify(() => h.addContract('new', salary)).called(1);
      verifyNever(() => h.save(any()));
      verify(() => h.clearDraft()).called(1);
      await quiet(tester);
    });

    testWidgets('l agent a déjà son contrat : le brouillon s oublie', (
      tester,
    ) async {
      when(() => h.loadDraft()).thenAnswer((_) async => Right(keptDraft));
      await h.pump(
        tester,
        others: [
          member('new', contracts: [period(StaffContractKind.permanent)]),
        ],
      );
      expect(agent(tester).state.isCreating, isTrue);
      expect(agent(tester).state.draftStatus, StaffDraftStatus.none);
      verify(() => h.clearDraft()).called(1);
      await quiet(tester);
    });

    testWidgets('le brouillon ne s efface qu une fois le contrat écrit', (
      tester,
    ) async {
      when(() => h.loadDraft()).thenAnswer((_) async => Right(keptDraft));
      await h.pump(tester);
      await tap(tester, "Enregistrer l'agent");

      verifyInOrder([
        () => h.save(any()),
        () => h.addContract(any(), any()),
        () => h.clearDraft(),
      ]);
      await quiet(tester);
    });
  });
}
