import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:mocktail/mocktail.dart';

import 'cashier_harness.dart';

void main() {
  const desk = Size(1280, 1600);
  const phone = Size(360, 2400);

  testWidgets('la page demande son année et lit la tablette', (t) async {
    final h = CashierHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: desk);
    verify(() => h.year.add(const AcademicYearContextRequested())).called(1);
    expect(h.repository.loads, 1);
    expect(find.text('Encaisser un parent'), findsOneWidget);
    expect(find.text('Encaissé aujourd’hui · 61 reçus'), findsOneWidget);
    expect(
      find.text('4\u00A0226\u00A0\$ · 8\u00A0675\u00A0000\u00A0FC'),
      findsOneWidget,
    );
  });

  testWidgets('départ : les cycles, puis les classes du cycle', (t) async {
    final h = CashierHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: desk);
    expect(find.text('Quel élève encaissez-vous ?'), findsOneWidget);
    expect(find.text('2 classes · 52 élèves'), findsOneWidget);

    await t.tap(find.text('Primaire').last);
    await t.pumpAndSettle();
    expect(find.text('Quelle classe en primaire ?'), findsOneWidget);
    expect(find.text('1ère primaire'), findsWidgets);
    expect(find.text('40'), findsOneWidget);
  });

  testWidgets('une classe ouverte : 15 élèves par page, montants', (t) async {
    final h = CashierHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: desk);
    await t.tap(find.text('Primaire').last);
    await t.pumpAndSettle();
    await t.tap(find.text('1ère primaire').last);
    await t.pumpAndSettle();

    expect(find.text('40 élèves · 1ère primaire'), findsOneWidget);
    expect(find.text('1–15 sur 40 élèves'), findsOneWidget);
    expect(find.byIcon(Icons.visibility_outlined), findsNWidgets(15));

    // L'élève soldé : « Rien à payer » (R2).
    await t.enterText(find.byType(TextField), 'GO-26-0103');
    await t.pumpAndSettle();
    expect(find.text('Rien à payer'), findsOneWidget);
  });

  testWidgets('la frappe filtre la liste et propose au plus 7 élèves', (
    t,
  ) async {
    final h = CashierHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: desk);
    await t.enterText(find.byType(TextField), 'kas');
    await t.pumpAndSettle();
    expect(find.textContaining('élèves trouvés · ↑ ↓'), findsOneWidget);
    expect(find.textContaining('élèves'), findsWidgets);
  });

  testWidgets('aucun élève : le message de la spec', (t) async {
    final h = CashierHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: desk);
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pumpAndSettle();
    expect(find.text('Aucun élève ne correspond'), findsOneWidget);
  });

  testWidgets('échec de lecture : Réessayer relit', (t) async {
    final h = CashierHarness(answer: const Left(StorageFailure()));
    addTearDown(h.dispose);
    await h.pump(t, window: desk);
    expect(find.text('Les élèves n’ont pas pu être lus'), findsOneWidget);
    await t.tap(find.text('Réessayer'));
    await t.pumpAndSettle();
    expect(h.repository.loads, 2);
  });

  testWidgets('téléphone : cartes, sans débordement', (t) async {
    final h = CashierHarness();
    addTearDown(h.dispose);
    await h.pump(t, window: phone);
    await t.tap(find.text('Primaire').last);
    await t.pumpAndSettle();
    await t.tap(find.text('1ère primaire').last);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
    expect(find.text('Déjà payé'), findsNWidgets(15));
  });
}
