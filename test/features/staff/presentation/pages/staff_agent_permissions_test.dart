import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_dossier_snapshot.dart';
import 'package:school_app_flutter/features/staff/presentation/bloc/staff_agent_cubit.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/contract/staff_contract_editor.dart';

import '../../staff_builders.dart';
import 'staff_agent_harness.dart';
import 'staff_agent_page_test.dart' show contract, fullAgent;

/// La fiche, les contrats et les pièces ont chacun leur droit.
void main() {
  final getIt = GetIt.instance;
  late StaffAgentHarness h;

  setUpAll(StaffAgentHarness.registerFallbacks);
  setUp(() {
    (h = StaffAgentHarness()).register(getIt);
    when(() => h.load(any())).thenAnswer((_) async => Right(fullAgent()));
    when(
      () => h.loadContracts('m-1'),
    ).thenAnswer((_) async => const Right([contract]));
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

  Future<void> open(
    WidgetTester tester,
    String step,
    List<String> perms,
  ) async {
    await h.pump(
      tester,
      member: fullAgent(),
      permissions: ['hr.staff.read', ...perms],
    );
    await StaffAgentHarness.openStep(tester, step);
  }

  testWidgets('sans hr.pay.read : la frise, jamais un montant', (tester) async {
    await open(tester, 'Poste & contrat', const ['hr.pay.write']);

    expect(find.text('Depuis le 01/09/2025'), findsOneWidget);
    expect(find.textContaining('320'), findsNothing);
    expect(find.textContaining('Salaire de base mensuel'), findsNothing);
    expect(find.text('Annuler cette période'), findsNothing);
    expect(find.text('Modifier le profil'), findsNothing);
    verifyNever(() => h.loadContracts(any()));
  });

  testWidgets('hr.pay.read seul : lecture seule', (tester) async {
    await open(tester, 'Poste & contrat', const ['hr.pay.read']);

    expect(find.textContaining('320,00'), findsWidgets);
    expect(find.text('Annuler cette période'), findsNothing);
    expect(find.text('Modifier le profil'), findsNothing);
  });

  testWidgets('la paie sans la fiche : le contrat seul se saisit', (
    tester,
  ) async {
    await open(tester, 'Poste & contrat', const [
      'hr.pay.read',
      'hr.pay.write',
    ]);
    expect(find.text('Annuler cette période'), findsOneWidget);

    await tester.tap(find.text('Modifier le profil'));
    await StaffAgentHarness.settle(tester);
    expect(find.text('À compter du *'), findsWidgets);
    expect(find.text('Choisissez une catégorie'), findsNothing);
    expect(
      find.text('Matières enseignées', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Ajouter une matière…'), findsNothing);
  });

  testWidgets('annuler une période se confirme', (tester) async {
    await open(tester, 'Poste & contrat', const [
      'hr.pay.read',
      'hr.pay.write',
    ]);
    await tester.ensureVisible(find.text('Annuler cette période'));
    await tester.tap(find.text('Annuler cette période'));
    await StaffAgentHarness.settle(tester);
    expect(find.text('Annuler cette période ?'), findsOneWidget);
    await tester.tap(find.text('Revenir'));
    await StaffAgentHarness.settle(tester);
    verifyNever(() => h.correctContract(any(), reason: any(named: 'reason')));
  });

  testWidgets('la fiche sans la paie : aucun salaire à la création', (
    tester,
  ) async {
    await h.pump(
      tester,
      permissions: const ['hr.staff.read', 'hr.staff.write'],
    );
    final cubit = tester
        .element(find.text('Continuer'))
        .read<StaffAgentCubit>();
    cubit.updateDraft((_) => completeDraft());
    await StaffAgentHarness.settle(tester);
    for (var step = 1; step < 3; step++) {
      await tester.tap(find.text('Continuer'));
      await StaffAgentHarness.settle(tester);
    }
    expect(find.text('ÉTAPE 3 SUR 4'), findsOneWidget);
    expect(find.textContaining('Salaire'), findsNothing);
    expect(find.byType(StaffContractEditor), findsNothing);

    await tester.tap(find.text('Continuer'));
    await StaffAgentHarness.settle(tester);
    await tester.tap(find.text("Enregistrer l'agent"));
    await StaffAgentHarness.settle(tester);
    verify(() => h.save(any())).called(1);
    verifyNever(() => h.addContract(any(), any()));
    verifyNever(() => h.loadContracts(any()));
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('sans hr.document.read : verser, jamais voir', (tester) async {
    await open(tester, 'Diplômes & pièces', const ['hr.document.write']);

    expect(find.text('Remplacer'), findsOneWidget);
    expect(find.text('Voir'), findsNothing);
  });

  testWidgets('sans hr.document.write : voir, jamais verser', (tester) async {
    await open(tester, 'Diplômes & pièces', const ['hr.document.read']);

    expect(find.text('Voir'), findsOneWidget);
    expect(find.text('Numériser'), findsNothing);
    expect(find.text('Remplacer'), findsNothing);
  });

  testWidgets('ni l un ni l autre : aucun bloc de pièces', (tester) async {
    await open(tester, 'Diplômes & pièces', const []);

    expect(find.text('Pièces administratives'), findsNothing);
  });
}
