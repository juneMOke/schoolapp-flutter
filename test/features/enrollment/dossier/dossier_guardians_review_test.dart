import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/search_parents_use_case.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/bloc/parent_search_bloc.dart';

import 'dossier_edit_harness.dart';
import 'dossier_fixtures.dart';
import 'dossier_review_fixtures.dart';

/// Revue du dossier v2, section Tuteurs : la saisie part telle qu'à l'écran
/// (P2), une carte commencée ici se retire (P6).
class _MockSearch extends Mock implements SearchParentsUseCase {}

const _found = LocalParent(
  id: 'server-parent-42',
  firstName: 'Sarah',
  lastName: 'Moke',
  surname: 'Junior',
  phoneNumber: '+243815555555',
);

const _josephCard = ValueKey<String>('parent-item-p-joseph');

Finder _input(Finder card, String label) => find.descendant(
  of: card,
  matching: find.descendant(
    of: find.byWidgetPredicate((w) => w is EteeloTextInput && w.label == label),
    matching: find.byType(TextField),
  ),
);

Future<void> _type(WidgetTester tester, Finder field, String text) async {
  await tester.ensureVisible(field.first);
  await tester.enterText(field.first, text);
  await tester.pump();
  // Referme les propositions du champ, qui couvriraient le pied.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await DossierEditHarness.settle(tester);
  await tester.ensureVisible(target.last);
  await tester.pump();
  await tester.tap(target.last);
  await DossierEditHarness.settle(tester);
}

void main() {
  setUpAll(() => registerFallbackValue(const AcademicYearContextRequested()));

  Future<DossierEditHarness> open(WidgetTester tester) async {
    final search = _MockSearch();
    when(
      () => search(
        firstName: any(named: 'firstName'),
        lastName: any(named: 'lastName'),
        surname: any(named: 'surname'),
        phoneNumber: any(named: 'phoneNumber'),
      ),
    ).thenAnswer((_) async => const Right([_found]));
    getIt.registerFactory<ParentSearchBloc>(
      () => ParentSearchBloc(search: search),
    );
    addTearDown(() => getIt.unregister<ParentSearchBloc>());
    // Les noms tels que les champs les rendent (majuscules) : les retaper
    // ne change rien.
    final h = DossierEditHarness(
      reshaped(
        benoit(),
        parents: const [
          LocalParent(
            id: 'p-joseph',
            firstName: 'JOSEPH',
            lastName: 'ILUNGA',
            surname: 'Nsimba',
            phoneNumber: '+243823594368',
            relationshipType: OfflineRelationshipType.mother,
            primaryGuardian: true,
          ),
        ],
      ),
    );
    await h.pump(tester, window: const Size(1280, 1600));
    await h.tapEdit(tester, 'Parents et tuteurs');
    return h;
  }

  testWidgets('A : retouche, rattachement, retouche annulée, enregistrer ⇒ '
      'le nom affiché part', (tester) async {
    final h = await open(tester);
    final first = _input(find.byKey(_josephCard), 'Prénom (facultatif)');
    await _type(tester, first, 'Josèphe');

    await _tap(tester, find.text('Rattacher un parent existant'));
    final dialog = find.byType(Dialog);
    await _tap(
      tester,
      find.descendant(of: dialog, matching: find.text('Par identité')),
    );
    await _type(tester, _input(dialog, 'Nom'), 'Moke');
    await _type(tester, _input(dialog, 'Prénom'), 'Sarah');
    await _tap(
      tester,
      find.descendant(of: dialog, matching: find.text('Rechercher')),
    );
    await _tap(
      tester,
      find.descendant(of: dialog, matching: find.text('Sarah Junior Moke')),
    );
    expect(dialog, findsNothing);

    // La carte rattachée s'est dépliée : on rouvre celle de Joseph.
    await _tap(
      tester,
      find.descendant(
        of: find.byKey(_josephCard),
        matching: find.byIcon(Icons.expand_more_rounded),
      ),
    );
    await _type(tester, first, 'Joseph');
    await _tap(tester, find.text('Enregistrer'));

    final drafts = h.repo.saves.single.guardians;
    final joseph = drafts.singleWhere((d) => d.id == 'p-joseph');
    expect(joseph.firstName, 'JOSEPH');
    expect(joseph.primaryGuardian, isTrue);
    expect(drafts.map((d) => d.id), contains(_found.id));
    await h.dispose(tester);
  });

  testWidgets('B : tuteur invalide écarté d’une remise, puis corrigé ⇒ '
      'rien ne part, le tuteur et sa place de principal restent', (
    tester,
  ) async {
    final h = await open(tester);
    final name = _input(find.byKey(_josephCard), 'Nom');
    await _type(tester, name, '');

    // Une carte commencée ici, puis retirée : l'étape remet ses tuteurs
    // valides — sans Joseph, alors invalide.
    await _tap(tester, find.text('Saisir un nouveau tuteur'));
    await _tap(tester, find.byIcon(Icons.delete_outline_rounded));
    await _tap(tester, find.text('Supprimer'));
    expect(h.edit.state.guardians.drafts, isEmpty);

    await _type(tester, name, 'Ilunga');
    await _tap(tester, find.text('Enregistrer'));

    expect(h.repo.saves, isEmpty);
    expect(h.edit.state.open, isEmpty);
    await h.dispose(tester);
  });

  testWidgets('P6 : la corbeille d’une carte commencée ici, jamais d’un '
      'tuteur enregistré', (tester) async {
    final h = await open(tester);
    expect(
      find.descendant(
        of: find.byKey(_josephCard),
        matching: find.byIcon(Icons.delete_outline_rounded),
      ),
      findsNothing,
    );
    await _tap(tester, find.text('Saisir un nouveau tuteur'));
    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
    await h.dispose(tester);
  });
}
