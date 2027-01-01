import 'dart:convert';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_document_content.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_dossier_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/pages/staff_agent_view.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_agent_header.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_form_block.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_stepper.dart';

import '../../staff_builders.dart';
import 'staff_agent_harness.dart';
import 'staff_agent_page_test.dart' show contract, fullAgent;

/// Ce que la page montre au bon moment, et ce qu'on peut toucher.
void main() {
  final getIt = GetIt.instance;
  late StaffAgentHarness h;
  final pixel = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwAD'
    'hgGAWjR9awAAAABJRU5ErkJggg==',
  );

  setUpAll(() async {
    StaffAgentHarness.registerFallbacks();
    registerFallbackValue(document('x', 'ID'));
    await StaffAgentHarness.loadFonts();
  });
  void stubDocuments(List<StaffDocument> documents) =>
      when(() => h.loadDossier(any())).thenAnswer(
        (_) async => Right(
          StaffDossierSnapshot(types: documentTypes, documents: documents),
        ),
      );
  setUp(() {
    (h = StaffAgentHarness()).register(getIt);
    when(() => h.load(any())).thenAnswer((_) async => Right(fullAgent()));
    when(
      () => h.loadContracts('m-1'),
    ).thenAnswer((_) async => const Right([contract]));
    stubDocuments([document('m-1', 'ID')]);
  });
  tearDown(() async => getIt.reset());

  StaffAgentCubit agent(WidgetTester tester) => tester
      .element(
        find
            .descendant(
              of: find.byType(StaffAgentView),
              matching: find.byType(Scaffold),
            )
            .first,
      )
      .read<StaffAgentCubit>();
  Future<void> tap(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).last);
    await tester.tap(find.text(text).last);
    await StaffAgentHarness.settle(tester);
  }

  Future<void> quiet(WidgetTester tester) =>
      tester.pumpAndSettle(const Duration(seconds: 5));
  Finder inHeader(String text) => find.descendant(
    of: find.byType(StaffAgentHeader),
    matching: find.text(text),
  );

  group('pied', () {
    testWidgets('un message ne recouvre pas ses boutons', (tester) async {
      await h.pump(tester, member: fullAgent());
      await tap(tester, 'Modifier le profil');
      await tap(tester, 'Enregistrer');
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Fermer').hitTestable(), findsOneWidget);
      expect(find.text('Suivant').hitTestable(), findsOneWidget);
      await quiet(tester);
    });

    testWidgets('au-dessus du clavier', (tester) async {
      await h.pump(tester, size: const Size(360, 740));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await StaffAgentHarness.settle(tester);

      expect(
        tester.getRect(find.text('Continuer')).bottom,
        lessThanOrEqualTo(440),
      );
      expect(find.text('Continuer').hitTestable(), findsOneWidget);
    });

    testWidgets('téléphone couché, texte agrandi, clavier ouvert : le champ '
        'garde sa place', (tester) async {
      await h.pump(tester, size: const Size(740, 360), textScale: 1.3);
      final field = find.byType(EditableText).first;
      await tester.ensureVisible(field);
      await tester.tap(field);
      tester.view.viewInsets = const FakeViewPadding(bottom: 200);
      await StaffAgentHarness.settle(tester);
      await tester.ensureVisible(field);
      await StaffAgentHarness.settle(tester);

      final box = tester.getRect(
        find
            .descendant(
              of: find.byType(StaffAgentView),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      );
      expect(box.height, greaterThan(120));
      expect(field.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('« Recommencer »', () {
    Future<void> restored(WidgetTester tester) async {
      when(() => h.loadDraft()).thenAnswer(
        (_) async => Right(StaffCreationDraft(member: completeDraft())),
      );
      await h.pump(tester);
    }

    testWidgets('efface aussitôt un brouillon intact', (tester) async {
      await restored(tester);
      await tap(tester, 'Recommencer');

      expect(agent(tester).state.draft.lastName, isEmpty);
    });

    testWidgets('confirme dès que la saisie a avancé', (tester) async {
      await restored(tester);
      agent(tester).updateDraft((d) => d.copyWith(firstName: 'Paul'));
      await StaffAgentHarness.settle(tester);
      await tap(tester, 'Recommencer');
      expect(agent(tester).state.draft.firstName, 'Paul');

      await tap(tester, 'Continuer la saisie');
      expect(agent(tester).state.draft.firstName, 'Paul');

      await tap(tester, 'Recommencer');
      await tap(tester, 'Recommencer');
      expect(agent(tester).state.draft.firstName, isEmpty);
      await quiet(tester);
    });
  });

  group('état d envoi', () {
    testWidgets('l en-tête dit le pire : une pièce refusée suffit', (
      tester,
    ) async {
      stubDocuments([document('m-1', 'ID', syncState: RecordSyncState.failed)]);
      await h.pump(tester, member: fullAgent());

      expect(inHeader("Échec d'envoi"), findsOneWidget);
      expect(inHeader('Synchronisé'), findsNothing);
    });

    testWidgets('« Envoi… » pendant un envoi', (tester) async {
      stubDocuments([
        document('m-1', 'ID', syncState: RecordSyncState.pending),
      ]);
      await h.pump(tester, member: fullAgent(), network: SyncStatus.syncing);

      expect(inHeader('Envoi…'), findsOneWidget);
    });

    testWidgets('le dossier se relit quand un envoi finit', (tester) async {
      stubDocuments([
        document('m-1', 'ID', syncState: RecordSyncState.pending),
      ]);
      await h.pump(tester, member: fullAgent());
      expect(inHeader('Sur la tablette'), findsOneWidget);

      stubDocuments([document('m-1', 'ID')]);
      for (final call in verify(() => h.source.watch(captureAny())).captured) {
        (call as void Function())();
      }
      await StaffAgentHarness.settle(tester);

      expect(inHeader('Synchronisé'), findsOneWidget);
    });

    testWidgets('enregistrer dit où en est l envoi', (tester) async {
      await h.pump(tester, member: fullAgent(), network: SyncStatus.offline);
      await tap(tester, 'Modifier le profil');
      agent(tester).updateDraft((d) => d.copyWith(firstName: 'Paul'));
      await StaffAgentHarness.settle(tester);
      await tap(tester, 'Enregistrer');

      expect(
        find.text(
          'Fiche mise à jour\n'
          'Enregistré sur la tablette — partira au retour du réseau',
        ),
        findsOneWidget,
      );
      await quiet(tester);
    });
  });

  group('pièces', () {
    testWidgets('« Voir » dit à qui elle est, de quand, et où elle en est', (
      tester,
    ) async {
      when(() => h.openDocument(any())).thenAnswer(
        (_) async => Right(
          StaffDocumentContent(
            bytes: pixel,
            mimeType: 'image/png',
            fileName: 'id.png',
          ),
        ),
      );
      await h.pump(tester, member: fullAgent());
      await StaffAgentHarness.openStep(tester, 'Diplômes & pièces');
      await tap(tester, 'Voir');

      final dialog = find.byType(Dialog);
      expect(
        find.descendant(
          of: dialog,
          matching: find.text('KALALA MUTOMBO DIDIER · 4 JUIL. 2026'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: dialog, matching: find.text('Synchronisé')),
        findsOneWidget,
      );
    });

    testWidgets('refusée : sa ligne et son motif en rouge', (tester) async {
      stubDocuments([document('m-1', 'ID', syncState: RecordSyncState.failed)]);
      await h.pump(tester, member: fullAgent());
      await StaffAgentHarness.openStep(tester, 'Diplômes & pièces');

      final reason = tester.widget<Text>(find.textContaining('envoi refusé'));
      expect(reason.style?.color, AppColors.error);
      expect(reason.data, startsWith('Numérisée le 4 juil. 2026'));
    });

    testWidgets('facultatives maintenant : dit sous les pièces, pas sous les '
        'diplômes', (tester) async {
      when(() => h.loadDraft()).thenAnswer(
        (_) async =>
            Right(StaffCreationDraft(member: completeDraft(), step: 3)),
      );
      await h.pump(tester);
      Finder hint(String title) => find.descendant(
        of: find.ancestor(
          of: find.text(title),
          matching: find.byType(StaffFormBlock),
        ),
        matching: find.textContaining('Facultatif maintenant'),
      );

      expect(hint('Pièces administratives'), findsOneWidget);
      expect(hint('Diplômes'), findsNothing);
    });

    testWidgets('comptées dans les étapes une fois le contrat choisi', (
      tester,
    ) async {
      stubDocuments(const []);
      await h.pump(tester);
      final count = find.descendant(
        of: find.byType(StaffStepper),
        matching: find.text('0/3'),
      );
      expect(count, findsNothing);

      agent(tester).updateContract(
        (d) => d.copyWith(kind: () => StaffContractKind.permanent),
      );
      await StaffAgentHarness.settle(tester);
      expect(count, findsOneWidget);
    });
  });

  group('champ refusé', () {
    testWidgets('« Continuer » amène au premier et lui donne le focus', (
      tester,
    ) async {
      await h.pump(tester, size: const Size(360, 740));
      agent(tester).updateDraft((d) => completeDraft().copyWith(phone: ''));
      await StaffAgentHarness.settle(tester);
      await tester.tap(find.text('Continuer'));
      await StaffAgentHarness.settle(tester);
      await StaffAgentHarness.settle(tester);

      expect(find.text('Champ requis').hitTestable(), findsOneWidget);
      final focused = tester
          .widgetList<EditableText>(find.byType(EditableText))
          .where((field) => field.focusNode.hasPrimaryFocus);
      expect(focused.single.keyboardType, TextInputType.phone);
    });

    testWidgets('Échap s entend encore après un champ quitté', (tester) async {
      await h.pump(tester);
      await tester.enterText(find.byType(EditableText).first, 'mbuyi');
      await StaffAgentHarness.settle(tester);
      FocusManager.instance.primaryFocus?.unfocus();
      await StaffAgentHarness.settle(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await StaffAgentHarness.settle(tester);

      expect(find.text('Quitter la création ?'), findsOneWidget);
      await quiet(tester);
    });
  });

  group('diplômes', () {
    Future<void> open(WidgetTester tester) async {
      await h.pump(tester, member: fullAgent());
      await tap(tester, 'Modifier le profil');
      await StaffAgentHarness.openStep(tester, 'Diplômes & pièces');
    }

    testWidgets('le dernier se retire, une ligne vide non', (tester) async {
      await open(tester);
      expect(find.byTooltip('Retirer ce diplôme'), findsNothing);

      await tester.enterText(find.byType(EditableText).first, 'Physique');
      await StaffAgentHarness.settle(tester);
      await tester.tap(find.byTooltip('Retirer ce diplôme'));
      await StaffAgentHarness.settle(tester);

      expect(agent(tester).state.draft.diplomas, isEmpty);
      await quiet(tester);
    });

    testWidgets('année : quatre chiffres, rien d autre', (tester) async {
      await open(tester);
      final year = find.byType(EditableText).last;
      await tester.enterText(year, 'a20189');
      await StaffAgentHarness.settle(tester);

      expect(tester.widget<EditableText>(year).controller.text, '2018');
      expect(agent(tester).state.draft.diplomas.single.graduationYear, 2018);
      await quiet(tester);
    });

    testWidgets('un établissement seul est incomplet, pas écarté', (
      tester,
    ) async {
      await open(tester);
      await tester.enterText(find.byType(EditableText).at(1), 'ISP Gombe');
      await StaffAgentHarness.settle(tester);
      await tap(tester, 'Enregistrer');

      expect(
        find.text('Un diplôme doit avoir un niveau et un intitulé'),
        findsOneWidget,
      );
      verifyNever(() => h.save(any()));
      await quiet(tester);
    });
  });

  group('date facultative', () {
    testWidgets('la fin prévue se retire', (tester) async {
      await h.pump(tester, member: fullAgent());
      await tap(tester, 'Modifier le profil');
      await StaffAgentHarness.openStep(tester, 'Poste & contrat');
      agent(tester).updateContract(
        (StaffContractDraft d) => d.copyWith(endsOn: () => '2027-06-30'),
      );
      await StaffAgentHarness.settle(tester);
      final clear = find.byTooltip(RegExp(r'^Effacer la date · Fin'));
      await tester.ensureVisible(clear);
      expect(tester.getSize(clear).shortestSide, greaterThanOrEqualTo(48));
      await tester.tap(clear);
      await StaffAgentHarness.settle(tester);

      expect(agent(tester).state.contract?.endsOn, isNull);
      expect(clear, findsNothing);
      await quiet(tester);
    });

    testWidgets('la date d entrée, exigée, ne se retire pas', (tester) async {
      await h.pump(tester, member: fullAgent());
      await tap(tester, 'Modifier le profil');
      await StaffAgentHarness.openStep(tester, 'Poste & contrat');

      expect(find.byTooltip(RegExp('Effacer la date')), findsNothing);
      await quiet(tester);
    });
  });
}
