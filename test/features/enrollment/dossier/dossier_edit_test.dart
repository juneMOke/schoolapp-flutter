import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/dossier/domain/entities/dossier_view.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/helpers/dossier_rights.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_address_form.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_edit_bar.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_guardians_form.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/forms/dossier_identity_form.dart';
import 'package:school_app_flutter/features/enrollment/dossier/presentation/widgets/todo/dossier_todo_box.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';

import 'dossier_edit_harness.dart';
import 'dossier_fixtures.dart';

const _identity = 'Identité de l’élève';

Finder _field(String label) =>
    find.byWidgetPredicate((w) => w is EteeloTextInput && w.label == label);

Future<void> _type(WidgetTester tester, String label, String text) async {
  await tester.enterText(
    find.descendant(of: _field(label), matching: find.byType(TextField)).first,
    text,
  );
  await tester.pump();
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).last);
  await tester.tap(find.text(text).last);
  await DossierEditHarness.settle(tester);
}

void main() {
  setUpAll(() => registerFallbackValue(const AcademicYearContextRequested()));

  testWidgets('« Modifier » ouvre la section ; « Annuler » sans changement '
      'la referme sans question', (tester) async {
    final h = DossierEditHarness(benoit());
    await h.pump(tester);
    await h.tapEdit(tester, _identity);
    expect(find.byType(DossierIdentityForm), findsOneWidget);
    expect(find.text('En modification'), findsOneWidget);
    expect(find.text('Les autres sections restent consultables.'), findsOne);

    await _tapText(tester, 'Annuler');
    expect(find.byType(DossierIdentityForm), findsNothing);
    expect(find.text('Annuler cette modification ?'), findsNothing);
    expect(h.repo.saves, isEmpty);
    await h.dispose(tester);
  });

  testWidgets('« Ajouter un tuteur » amène la section dépliée en haut', (
    tester,
  ) async {
    final h = DossierEditHarness(benedicte());
    await h.pump(tester, window: const Size(1440, 1100));
    final shortcut = find.descendant(
      of: find.byType(DossierTodoBox),
      matching: find.text('Ajouter un tuteur'),
    );
    await tester.ensureVisible(shortcut);
    await tester.tap(shortcut);
    await DossierEditHarness.settle(tester);
    expect(find.byType(DossierGuardiansForm), findsOneWidget);
    // Fermée, la page était trop courte pour l'y amener.
    expect(
      tester.getTopLeft(find.byType(DossierGuardiansForm)).dy,
      lessThan(200),
    );
    await h.dispose(tester);
  });

  testWidgets('« Enregistrer » écrit la section seule, la referme et le dit', (
    tester,
  ) async {
    final h = DossierEditHarness(benoit());
    await h.pump(tester);
    await h.tapEdit(tester, _identity);
    await _type(tester, 'Lieu de naissance', 'Lubumbashi');
    await _tapText(tester, 'Enregistrer');

    expect(h.repo.saves, hasLength(1));
    final saved = h.repo.saves.single;
    expect(saved.sections, {DossierSection.identity});
    expect(saved.identity.birthPlace, 'Lubumbashi');
    expect(find.byType(DossierIdentityForm), findsNothing);
    expect(find.text('Section « identité » enregistrée.'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('nom effacé : « Il manque : nom. », rien n’est écrit (R5)', (
    tester,
  ) async {
    final h = DossierEditHarness(benoit());
    await h.pump(tester);
    await h.tapEdit(tester, _identity);
    await _type(tester, 'Nom', '');
    await _tapText(tester, 'Enregistrer');

    expect(find.text('Il manque : nom.'), findsOneWidget);
    expect(find.byType(DossierIdentityForm), findsOneWidget);
    expect(h.repo.saves, isEmpty);
    await h.dispose(tester);
  });

  testWidgets('sortie avec une section touchée : la fenêtre la nomme (R8)', (
    tester,
  ) async {
    final h = DossierEditHarness(benoit());
    await h.pump(tester);
    await h.tapEdit(tester, _identity);
    await _type(tester, 'Lieu de naissance', 'Lubumbashi');

    await _tapText(tester, 'Annuler');
    expect(find.text('Annuler cette modification ?'), findsOneWidget);
    expect(find.text('identité'), findsOneWidget);
    expect(
      find.text('Une section a été modifiée sans être enregistrée.'),
      findsOneWidget,
    );
    await _tapText(tester, 'Continuer la modification');
    expect(find.byType(DossierIdentityForm), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded).first);
    await DossierEditHarness.settle(tester);
    expect(find.text('Quitter sans enregistrer ?'), findsOneWidget);
    await _tapText(tester, 'Continuer la modification');
    expect(h.edit.state.hasChanges, isTrue);
    expect(h.repo.saves, isEmpty);
    await h.dispose(tester);
  });

  testWidgets('« Modifier le dossier » : barre sombre, cinq sections, un seul '
      'enregistrement (R6)', (tester) async {
    final h = DossierEditHarness(benoit());
    await h.pump(tester);
    await _tapText(tester, 'Modifier le dossier');

    expect(find.byType(DossierEditBar), findsOneWidget);
    expect(
      find.text('Modification du dossier : 5 sections ouvertes'),
      findsOneWidget,
    );
    expect(find.text('En modification'), findsNWidgets(5));
    h.edit.updatePreviousYear(
      const AssistantPreviousYear(
        schooling: PreviousSchooling.elsewhere,
        schoolName: 'C.S. La Grâce',
      ),
    );
    await _type(tester, 'Lieu de naissance', 'Lubumbashi');
    await _tapText(tester, 'Enregistrer les modifications');

    expect(h.repo.saves, hasLength(1));
    expect(h.repo.saves.single.sections, {
      DossierSection.identity,
      DossierSection.schooling,
    });
    expect(find.byType(DossierEditBar), findsNothing);
    expect(find.text('Modifications enregistrées.'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('les erreurs ramènent à la première section fautive (R6)', (
    tester,
  ) async {
    final h = DossierEditHarness(benoit());
    await h.pump(tester);
    await _tapText(tester, 'Modifier le dossier');
    h.edit.updatePreviousYear(
      const AssistantPreviousYear(
        schooling: PreviousSchooling.elsewhere,
        rate: 140,
      ),
    );
    await _type(tester, 'Nom', '');
    await _tapText(tester, 'Enregistrer les modifications');

    expect(h.repo.saves, isEmpty);
    expect(h.edit.state.error?.section, DossierSection.identity);
    expect(find.text('Il manque : nom.'), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('refus d’un tuteur : le message de la section (R5)', (
    tester,
  ) async {
    final h = DossierEditHarness(benoit());
    h.repo.saveResult = const Left(
      DuplicateParentPhoneFailure('+243823594368', existingParentId: 'p-x'),
    );
    await h.pump(tester);
    await h.tapEdit(tester, 'Parents et tuteurs');
    expect(find.byType(DossierGuardiansForm), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Joseph').first,
      'Josèphe',
    );
    await tester.pump();
    await _tapText(tester, 'Enregistrer');

    expect(h.repo.saves.single.sections, {DossierSection.guardians});
    expect(
      find.text('Un numéro est incomplet ou déjà utilisé par un autre parent.'),
      findsOneWidget,
    );
    expect(find.byType(DossierGuardiansForm), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('une ligne « À compléter » ouvre sa section (I4)', (
    tester,
  ) async {
    final h = DossierEditHarness(benedicte());
    await h.pump(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(DossierTodoBox),
        matching: find.text('Compléter : adresse'),
      ),
    );
    await DossierEditHarness.settle(tester);
    expect(find.byType(DossierAddressForm), findsOneWidget);
    expect(find.byType(DossierIdentityForm), findsNothing);
    await h.dispose(tester);
  });

  testWidgets('sans droit d’écriture : ni « Modifier », ni réouverture par '
      'l’adresse (Q1)', (tester) async {
    final h = DossierEditHarness(benoit());
    await h.pump(
      tester,
      rights: DossierRights.readOnly,
      initialSection: DossierSection.identity,
    );
    expect(find.bySemanticsLabel('Modifier : $_identity'), findsNothing);
    expect(find.text('Modifier le dossier'), findsNothing);
    expect(find.byType(DossierIdentityForm), findsNothing);
    await h.dispose(tester);
  });

  testWidgets('`?section=` rouvre la section à la première lecture (Q2)', (
    tester,
  ) async {
    final h = DossierEditHarness(benoit());
    await h.pump(tester, initialSection: DossierSection.address);
    expect(find.byType(DossierAddressForm), findsOneWidget);
    await h.dispose(tester);
  });

  testWidgets('sous 976 : la section seule s’enregistre par la barre basse', (
    tester,
  ) async {
    final h = DossierEditHarness(benoit());
    await h.pump(tester, window: const Size(360, 740));
    await h.tapEdit(tester, _identity);
    expect(find.byType(DossierEditBar), findsOneWidget);
    expect(find.text('Enregistrer'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await h.dispose(tester);
  });

  testWidgets('v2.2 R16 : pastilles « obligatoire » / « facultatif », état '
      'civil vidé enregistré sans refus', (tester) async {
    final h = DossierEditHarness(benoit());
    await h.pump(tester);
    await h.tapEdit(tester, _identity);
    expect(find.text('obligatoire'), findsNWidgets(3));
    expect(find.text('facultatif'), findsNWidgets(4));
    expect(find.text('* Champs obligatoires'), findsNothing);
    expect(
      find.textContaining('Les champs facultatifs peuvent attendre'),
      findsOneWidget,
    );

    await _type(tester, 'Lieu de naissance', '');
    await _type(tester, 'Prénom', '');
    await _tapText(tester, 'Enregistrer');

    expect(find.textContaining('Il manque'), findsNothing);
    expect(h.repo.saves, hasLength(1));
    await h.dispose(tester);
  });
}
