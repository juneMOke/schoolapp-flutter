import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/capture/captured_document.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_outcome.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_seed.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/form/expense_form_v2_dialog.dart';

import 'expense_v2_harness.dart';

ExpenseType _type(String code, String label, ExpenseFamily family) =>
    ExpenseType(
      id: code,
      code: code,
      label: label,
      shortLabel: label,
      icon: 'power',
      colorHex: '#1B4D6B',
      softColorHex: '#EBF2F7',
      defaultCurrency: 'CDF',
      sortOrder: 0,
      active: true,
      family: family,
    );

const _achats = ExpenseFamily(
  code: 'PURCHASES',
  label: 'Achats et consommables',
  shortLabel: 'Achats',
  accounts: '60',
);
const _divers = ExpenseFamily(
  code: 'ACTIVITIES',
  label: 'Activités et charges diverses',
  shortLabel: 'Activités',
  accounts: '65',
  sortOrder: 2,
);
const _off = ExpenseFamily(
  code: 'OFF_EXPENSE',
  label: 'Hors dépenses',
  shortLabel: 'Hors dépenses',
  sortOrder: 4,
);

final _types = [
  _type('FOURNITURES', 'Fournitures scolaires', _achats),
  _type('DIVERS', 'Divers', _divers),
  _type('BANK_DEPOSIT', 'Dépôt en banque', _off),
];

final _photo = CapturedDocument(
  bytes: Uint8List.fromList([1, 2, 3]),
  mimeType: DocumentMimeType.pdf,
  source: DocumentCaptureSource.import,
  sha256Hex: '',
  capturedAt: DateTime(2026, 9, 25),
);

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadExpenseFonts();
  });

  Future<ExpenseFormOutcome? Function()> open(
    WidgetTester tester, {
    Size size = const Size(1148, 1600),
    double scale = 1,
    int? balance = 1000,
    List<ExpenseType>? types,
  }) => pumpExpenseDialog<ExpenseFormOutcome>(
    tester,
    (context) => ExpenseFormV2Dialog.show(
      context,
      ExpenseFormV2Dialog(
        seed: ExpenseFormSeed.blank(
          types: types ?? _types,
          today: DateTime(2026, 9, 25),
        ),
        types: types ?? _types,
        rate: null,
        today: DateTime(2026, 9, 25),
        captureVoucher: (_) async => _photo,
        captureSupporting: (_) async => _photo,
        cashBalance: (_) async => balance,
      ),
    ),
    size: size,
    scale: scale,
  );

  Finder field(String label) => find.descendant(
    of: find.ancestor(
      of: find.textContaining(label),
      matching: find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == 'EteeloTextInput',
      ),
    ),
    matching: find.byType(TextField),
  );

  Future<void> pick(WidgetTester tester, String from, String to) async {
    await tester.ensureVisible(find.text(from).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(from).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(to).last);
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: name, value: size) in kExpenseFormats.entries) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('tient sur $name, texte ×$scale', (tester) async {
        await open(tester, size: size, scale: scale);
        if (name == 'telephone') await shootExpense(tester, 'form-tel-$scale');
        await tester.tap(find.text('Déjà payée'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('déposer dit ce qui manque, puis rend la demande et sa pièce', (
    tester,
  ) async {
    final result = await open(tester);
    await shootExpense(tester, 'form-demande');
    await tester.tap(find.text('Déposer la demande'));
    await tester.pumpAndSettle();
    expect(result(), isNull);
    expect(find.text('Indiquez le montant demandé.'), findsOneWidget);
    await shootExpense(tester, 'form-erreurs');

    await tester.ensureVisible(find.text('Joindre'));
    await tester.tap(find.text('Joindre'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Intitulé'), 'Craies');
    await tester.enterText(field('Montant'), '5000');
    await tester.pump();
    await tester.tap(find.text('Déposer la demande'));
    await tester.pumpAndSettle();
    final request = result()! as ExpenseFormRequest;
    expect(request.draft.amountInCents, 500000);
    expect(request.supporting, _photo);
  });

  testWidgets('« Divers » exige une précision', (tester) async {
    final result = await open(tester);
    await pick(
      tester,
      '60 · Achats et consommables',
      '65 · Activités et charges diverses',
    );
    await tester.enterText(field('Intitulé'), 'Taxi');
    await tester.enterText(field('Montant'), '50');
    await tester.pump();
    await tester.tap(find.text('Déposer la demande'));
    await tester.pumpAndSettle();
    expect(result(), isNull);
    expect(
      find.text('« Divers » demande une précision : de quoi s\'agit-il ?'),
      findsOneWidget,
    );
    await tester.enterText(field('Précisez'), 'Course à la DGI');
    await tester.pump();
    await tester.tap(find.text('Déposer la demande'));
    await tester.pumpAndSettle();
    expect((result()! as ExpenseFormRequest).draft.typeId, 'DIVERS');
  });

  testWidgets('déclarer exige la photo et montre le solde qui manque', (
    tester,
  ) async {
    final result = await open(tester);
    await tester.tap(find.text('Déjà payée'));
    await tester.pumpAndSettle();
    expect(find.text('Date de la dépense'), findsNothing);
    await tester.enterText(field('Intitulé'), 'Taxi');
    await tester.enterText(field('Montant'), '50');
    await tester.pump();
    expect(find.textContaining('moins que ce montant'), findsOneWidget);
    await tester.tap(find.text('Déclarer la dépense'));
    await tester.pumpAndSettle();
    expect(result(), isNull);
    expect(
      find.text('La photo du bon est obligatoire pour déclarer.'),
      findsOneWidget,
    );
    await shootExpense(tester, 'form-declaration');
    await tester.tap(find.text('Ajouter la photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Déclarer la dépense'));
    await tester.pumpAndSettle();
    expect(result(), isA<ExpenseFormDeclaration>());
  });

  testWidgets('un dépôt en banque sort toujours de la caisse', (tester) async {
    final result = await open(tester);
    await pick(tester, '60 · Achats et consommables', 'Hors dépenses');
    expect(find.text('Source de fonds envisagée'), findsNothing);
    await tester.enterText(field('Intitulé'), 'Dépôt du soir');
    await tester.enterText(field('Montant'), '50');
    await tester.pump();
    await tester.tap(find.text('Déposer la demande'));
    await tester.pumpAndSettle();
    final draft = (result()! as ExpenseFormRequest).draft;
    expect(draft.typeId, 'BANK_DEPOSIT');
    expect(draft.fundingSource, ExpenseFundingSource.cash);
  });
}
