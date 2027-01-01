import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_dossier_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_member_draft.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/pages/staff_agent_page.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_branches_field.dart';

import '../../staff_builders.dart';
import 'staff_agent_harness.dart';

const contract = StaffContract(
  id: 'c-1',
  staffMemberId: 'm-1',
  kind: StaffContractKind.permanent,
  effectiveFrom: '2025-09-01',
  recordedAt: '2025-09-01T08:00:00Z',
  syncState: RecordSyncState.synced,
  amount: Money(32000, 'USD'),
);

StaffMember fullAgent({
  RecordSyncState syncState = RecordSyncState.synced,
  String? syncError,
  String? phone,
}) {
  final draft = completeDraft();
  return StaffMember(
    id: 'm-1',
    lastName: draft.lastName,
    middleName: draft.middleName,
    firstName: draft.firstName,
    sex: draft.sex,
    phoneNumber: phone ?? draft.phone,
    city: 'Kinshasa',
    district: draft.district,
    municipality: draft.municipality,
    neighborhood: draft.neighborhood,
    category: draft.category,
    jobTitle: draft.jobTitle,
    entryDate: draft.entryDate,
    branches: const ['Mathématiques'],
    staffNumber: 'CF-AG-0015',
    provisionalNumber: 'PROV-AG-24189',
    contracts: [contract.asPeriod],
    syncState: syncState,
    syncError: syncError,
  );
}

void main() {
  final getIt = GetIt.instance;
  late StaffAgentHarness h;

  setUpAll(() async {
    StaffAgentHarness.registerFallbacks();
    await StaffAgentHarness.loadFonts();
  });
  setUp(() {
    (h = StaffAgentHarness()).register(getIt);
    when(
      () => h.loadContracts('m-1'),
    ).thenAnswer((_) async => const Right([contract]));
    when(() => h.load(any())).thenAnswer((_) async => Right(fullAgent()));
    when(() => h.loadDossier(any())).thenAnswer(
      (_) async => Right(
        StaffDossierSnapshot(
          types: documentTypes,
          documents: [document('m-1', 'ID')],
        ),
      ),
    );
  });
  tearDown(() async => getIt.reset());

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(
          of: find.byWidgetPredicate(
            (w) =>
                w is Text &&
                const ['', ' *'].any(
                  (mark) =>
                      (w.data ?? w.textSpan?.toPlainText()) == '$label$mark',
                ),
          ),
          matching: find.byType(Column),
        )
        .first,
    matching: find.byType(EditableText),
  );

  final subjects = find.descendant(
    of: find.byType(StaffBranchesField),
    matching: find.byType(EditableText),
  );

  testWidgets('consultation : onglets, repères, ancien matricule', (
    tester,
  ) async {
    await h.pump(tester, member: fullAgent());

    expect(
      find.textContaining('CF-AG-0015 (ex-PROV-AG-24189)'),
      findsOneWidget,
    );
    expect(find.text('Consultation'), findsOneWidget);
    expect(find.textContaining('SUR 4'), findsNothing);
    expect(find.byType(EditableText), findsNothing);
    expect(find.text('Modifier le profil'), findsOneWidget);

    await StaffAgentHarness.openStep(tester, 'Poste & contrat');
    expect(find.textContaining('320,00'), findsWidgets);
    expect(find.text('Mathématiques'), findsOneWidget);

    await StaffAgentHarness.openStep(tester, 'Diplômes & pièces');
    expect(find.text('2 pièces manquantes'), findsOneWidget);
    expect(find.text('Numériser'), findsNWidgets(2));
  });

  testWidgets('création : chaque champ requis se dit après Continuer', (
    tester,
  ) async {
    await h.pump(tester);
    expect(find.text('Champ requis'), findsNothing);

    await tester.tap(find.text('Continuer'));
    await StaffAgentHarness.settle(tester);

    expect(find.text('Champ requis'), findsNWidgets(5));
    expect(find.text('5 champs à compléter'), findsOneWidget);
    expect(find.text('Identité & contacts'), findsWidgets);
  });

  testWidgets('création : la saisie passe à l étape 2, ce qui est tapé part', (
    tester,
  ) async {
    await h.pump(tester);
    await tester.enterText(field('Nom').first, 'mbuyi');
    await tester.enterText(field('Post-nom').first, 'kalombo');
    await tester.enterText(field('Prénom').first, 'jean');
    await tester.tap(find.text('Masculin'));
    await tester.enterText(field('Téléphone').first, '824401276');
    await StaffAgentHarness.settle(tester);
    expect(find.text('Étape complétée'), findsOneWidget);

    await tester.tap(find.text('Continuer'));
    await StaffAgentHarness.settle(tester);
    expect(find.text('ÉTAPE 2 SUR 4'), findsOneWidget);
  });

  testWidgets('doublon : prévenu, jamais bloqué', (tester) async {
    await h.pump(tester, others: [fullAgent()]);
    await tester.enterText(field('Téléphone').first, '824401276');
    await StaffAgentHarness.settle(tester);

    expect(
      find.textContaining('a déjà ce numéro de téléphone'),
      findsOneWidget,
    );

    // Même nom, casse et espaces compris, avec un autre numéro : prévenu
    // aussi, et l'étape se passe quand même.
    await tester.enterText(field('Nom').first, 'kalala');
    await tester.enterText(field('Post-nom').first, 'mutombo ');
    await tester.enterText(field('Prénom').first, 'didier');
    await tester.enterText(field('Téléphone').first, '824401277');
    await tester.tap(find.text('Masculin'));
    await StaffAgentHarness.settle(tester);
    expect(find.textContaining('numéro de téléphone'), findsNothing);
    expect(find.textContaining('Kalala Mutombo Didier'), findsOneWidget);

    await tester.tap(find.text('Continuer'));
    await StaffAgentHarness.settle(tester);
    expect(find.text('ÉTAPE 2 SUR 4'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('modification : enregistrer sans rien changer n envoie rien', (
    tester,
  ) async {
    await h.pump(tester, member: fullAgent());
    await tester.tap(find.text('Modifier le profil'));
    await StaffAgentHarness.settle(tester);
    await tester.tap(find.text('Enregistrer'));
    await StaffAgentHarness.settle(tester);

    expect(find.text('Aucun changement à enregistrer'), findsOneWidget);
    verifyNever(() => h.save(any()));
    verifyNever(() => h.addContract(any(), any()));
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('contrat modifié : avertit de la paie du mois, puis part', (
    tester,
  ) async {
    await h.pump(tester, member: fullAgent());
    await tester.tap(find.text('Modifier le profil'));
    await StaffAgentHarness.settle(tester);
    await StaffAgentHarness.openStep(tester, 'Poste & contrat');
    expect(find.textContaining('sera calculée'), findsNothing);

    await tester.enterText(field('Salaire de base mensuel').first, '400');
    await StaffAgentHarness.settle(tester);
    expect(
      find.textContaining('La paie de septembre 2026 sera calculée en entier'),
      findsOneWidget,
    );
    expect(find.text('Motif de la correction'), findsNothing);

    await tester.tap(find.text('Enregistrer'));
    await StaffAgentHarness.settle(tester);
    verify(() => h.addContract('m-1', any())).called(1);
    verifyNever(() => h.save(any()));
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('une matière tapée sans la valider part avec la fiche', (
    tester,
  ) async {
    await h.pump(tester, member: fullAgent());
    await tester.tap(find.text('Modifier le profil'));
    await StaffAgentHarness.settle(tester);
    await StaffAgentHarness.openStep(tester, 'Poste & contrat');
    await tester.enterText(subjects, 'chim');
    await StaffAgentHarness.settle(tester);
    expect(find.text('Chimie'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await StaffAgentHarness.settle(tester);
    await tester.enterText(subjects, 'physique');
    await tester.tap(find.text('Enregistrer'));
    await StaffAgentHarness.settle(tester);

    final sent =
        verify(() => h.save(captureAny())).captured.single as StaffMemberDraft;
    expect(sent.branches, ['Mathématiques', 'Chimie', 'Physique']);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('Échap en création entamée : garder, abandonner ou rester', (
    tester,
  ) async {
    await h.pump(tester);
    await tester.enterText(field('Nom').first, 'mbuyi');
    await StaffAgentHarness.settle(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await StaffAgentHarness.settle(tester);
    expect(find.text('Quitter la création ?'), findsOneWidget);

    await tester.tap(find.text('Continuer la saisie'));
    await StaffAgentHarness.settle(tester);
    expect(find.byType(StaffAgentPage), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  for (final (label, keeps) in [
    ('Garder le brouillon', true),
    ('Abandonner', false),
  ]) {
    testWidgets('Échap puis « $label »', (tester) async {
      await h.pump(tester);
      await tester.enterText(field('Nom').first, 'mbuyi');
      await StaffAgentHarness.settle(tester);
      clearInteractions(h.saveDraft);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await StaffAgentHarness.settle(tester);
      await tester.tap(find.text(label));
      await tester.pumpAndSettle(const Duration(seconds: 1));

      expect(find.byType(StaffAgentPage), findsNothing);
      if (keeps) {
        final kept =
            verify(() => h.saveDraft(captureAny())).captured.last
                as StaffCreationDraft;
        expect(kept.member.lastName, 'MBUYI');
        verifyNever(() => h.clearDraft());
      } else {
        // Le brouillon écrit en route est effacé, et plus rien ne le récrit.
        verifyInOrder([() => h.saveDraft(any()), () => h.clearDraft()]);
        verifyNoMoreInteractions(h.saveDraft);
      }
    });
  }

  testWidgets('abandonner une modification demande confirmation', (
    tester,
  ) async {
    await h.pump(tester, member: fullAgent());
    await tester.tap(find.text('Modifier le profil'));
    await StaffAgentHarness.settle(tester);
    await tester.enterText(field('Prénom').first, 'paul');
    await StaffAgentHarness.settle(tester);
    expect(find.text('Modifications non enregistrées'), findsOneWidget);

    await tester.tap(find.text('Annuler'));
    await StaffAgentHarness.settle(tester);
    expect(find.text('Abandonner les modifications ?'), findsOneWidget);
    await tester.tap(find.text('Abandonner'));
    await StaffAgentHarness.settle(tester);
    expect(find.text('Consultation'), findsOneWidget);
  });

  testWidgets('fiche refusée : le motif, et Réessayer la renvoie', (
    tester,
  ) async {
    await h.pump(
      tester,
      member: fullAgent(
        syncState: RecordSyncState.failed,
        syncError: 'Téléphone déjà pris',
      ),
    );
    expect(find.textContaining('Téléphone déjà pris'), findsOneWidget);

    await tester.tap(find.text('Réessayer'));
    await StaffAgentHarness.settle(tester);
    verify(() => h.save(any())).called(1);
  });

  group('formats', () {
    const sizes = [
      Size(360, 740),
      Size(740, 360),
      Size(800, 1280),
      Size(960, 600),
      Size(1280, 800),
      Size(1440, 900),
      Size(1920, 1080),
    ];
    for (final size in sizes) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('${size.width.toInt()}×${size.height.toInt()} ×$scale', (
          tester,
        ) async {
          await h.pump(
            tester,
            member: fullAgent(),
            size: size,
            textScale: scale,
          );
          for (final title in [
            'Adresse',
            'Poste & contrat',
            'Diplômes & pièces',
          ]) {
            await StaffAgentHarness.openStep(tester, title);
            expect(tester.takeException(), isNull, reason: title);
          }
          await tester.tap(find.text('Modifier le profil'));
          await StaffAgentHarness.settle(tester);
          for (final title in ['Poste & contrat', 'Adresse']) {
            final tab = find.text(title).first;
            await tester.ensureVisible(tab);
            await StaffAgentHarness.settle(tester);
            await tester.tap(tab);
            await StaffAgentHarness.settle(tester);
            expect(tester.takeException(), isNull, reason: '$title, édition');
          }
          expect(find.text('Enregistrer').hitTestable(), findsOneWidget);

          await tester.pumpWidget(const SizedBox());
          await h.pump(tester, size: size, textScale: scale);
          expect(tester.takeException(), isNull, reason: 'création');
          final cubit = tester
              .element(find.text('Continuer'))
              .read<StaffAgentCubit>();
          cubit
            ..updateDraft((_) => completeDraft())
            ..updateContract(
              (d) => d.copyWith(
                kind: () => StaffContractKind.vacataire,
                payMode: () => StaffPayMode.hourly,
                amount: '4',
              ),
            );
          await StaffAgentHarness.settle(tester);
          for (var step = 2; step <= 4; step++) {
            await tester.tap(find.text('Continuer'));
            await StaffAgentHarness.settle(tester);
            expect(cubit.state.step, step - 1);
            expect(tester.takeException(), isNull, reason: 'étape $step');
          }
        });
      }
    }
  });
}
