import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/common/payroll_tranche_list.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/payslips/payroll_payslip_sheet.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/records/payroll_records_screen.dart';

import '../../../../test_helpers/reference_formats.dart';
import 'payroll_v2_fixtures.dart';
import 'payroll_v2_harness.dart';

/// RH · Paie ▸ Dossiers salariés (v2) : la liste des comptes et le dossier
/// d'un agent.
void main() {
  PayrollV2Bench bench({PayrollSnapshot? snapshot, PayrollPaymentBook? book}) =>
      PayrollV2Bench(
        snapshot: Right(snapshot ?? PayrollV2School.snapshot()),
        book: Right(book ?? PayrollV2School.book()),
      );

  Future<PayrollV2Bench> open(
    WidgetTester tester, {
    PayrollV2Bench? on,
    String query = '',
    Size? size = const Size(1440, 3200),
    permissions = bursar,
    bool online = true,
    bool settle = true,
  }) async {
    if (size != null) setTestWindow(tester, size);
    final b = on ?? bench();
    await b.pump(
      tester,
      const PayrollRecordsScreen(),
      subMenuId: MenuConstants.hrPayrollRecordsId,
      query: query,
      permissions: permissions,
      online: online,
      settle: settle,
    );
    return b;
  }

  Finder named(String name) => find.textContaining(name, findRichText: true);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testAtReferenceFormats('la liste tient', (tester, format) async {
    await open(tester, size: null);
    expect(find.text('Dossiers salariés'), findsOneWidget);
    expect(named('MBUYI KALOMBO'), findsWidgets);
  });

  testAtReferenceFormats('le dossier tient', (tester, format) async {
    await open(tester, size: null, query: '?agent=m-1&mois=2026-08');
    expect(find.text('État du compte'), findsOneWidget);
    expect(named('NSIMBA LUZOLO'), findsWidgets);
  });

  testAtReferenceFormats('les versements du mois tiennent', (
    tester,
    format,
  ) async {
    await open(
      tester,
      size: null,
      query: '?agent=m-1&mois=2026-08&onglet=versements',
    );
    expect(find.byType(PayrollTrancheList), findsOneWidget);
  });

  testAtReferenceFormats("l'échéancier d'un prêt tient", (
    tester,
    format,
  ) async {
    await open(tester, size: null, query: '?agent=m-2');
    await tap(tester, find.byTooltip('Échéancier').first);
    expect(find.text('Reste à rembourser'), findsOneWidget);
  });

  testWidgets('le filtre et la tuile comptent les mêmes agents', (
    tester,
  ) async {
    final b = await open(tester);
    // 9 agents dus sur août, plus KALALA pour son ancien solde.
    expect(find.text('10 agents à régler'), findsOneWidget);
    await tap(tester, find.text("L'école doit").first);
    expect(b.location, contains('filtre=doit'));
    expect(find.text('1–10 sur 10'), findsOneWidget);
  });

  testWidgets('un dossier vit dans l adresse, le retour rend la liste', (
    tester,
  ) async {
    final b = await open(tester);
    await tap(tester, named('NSIMBA LUZOLO').first);
    expect(b.location, contains('agent=m-1'));
    expect(find.text('État du compte'), findsOneWidget);
    await tap(tester, find.text('Retour aux dossiers salariés'));
    expect(b.location, isNot(contains('agent=')));
    expect(find.text('État du compte'), findsNothing);
  });

  testWidgets('le mois et l onglet suivent, le rang ne bouge pas', (
    tester,
  ) async {
    final b = await open(tester, query: '?agent=m-1&filtre=doit');
    expect(find.text('3 / 10'), findsNothing);
    final rank = find.textContaining(' / 10');
    expect(rank, findsOneWidget);
    final before = tester.widget<Text>(rank).data;
    await tap(tester, find.text('Août 2026').first);
    expect(b.location, contains('mois=2026-08'));
    expect(tester.widget<Text>(rank).data, before);
    await tap(tester, find.text('Versements').last);
    expect(b.location, contains('onglet=versements'));
    expect(find.byType(PayrollTrancheList), findsOneWidget);
    await tap(tester, find.text('Bulletin'));
    expect(find.byType(PayrollPayslipSheet), findsOneWidget);
  });

  testWidgets('la dette du dossier est celle du registre des arriérés', (
    tester,
  ) async {
    await open(tester, query: '?agent=m-1&mois=2026-08');
    // 297,30 de juillet et 158,92 d'août.
    expect(named('456,22'), findsWidgets);
  });

  testWidgets('« Verser · reste » ouvre un paiement, sans rien enregistrer', (
    tester,
  ) async {
    final b = await open(tester, query: '?agent=m-1&mois=2026-08');
    await tap(tester, find.textContaining('Verser · reste'));
    expect(b.location, contains('assistant=arrieres'));
    expect(b.location, contains('agent=m-1'));
  });

  testWidgets('la lecture seule ne verse ni ne crée', (tester) async {
    await open(tester, query: '?agent=m-1&mois=2026-08', permissions: reader);
    expect(find.textContaining('Verser · reste'), findsNothing);
    expect(find.text('Créer un arriéré'), findsNothing);
    expect(find.text('Éléments variables'), findsNothing);
  });

  testWidgets('hors réseau, le dossier se lit', (tester) async {
    await open(tester, query: '?agent=m-1', online: false);
    expect(find.text('État du compte'), findsOneWidget);
  });

  testWidgets('un agent inconnu : aucune fiche de paie, et le retour', (
    tester,
  ) async {
    final b = await open(tester, query: '?agent=inconnu');
    expect(find.text('Aucune fiche de paie'), findsOneWidget);
    await tap(tester, find.text('Retour aux dossiers salariés'));
    expect(b.location, isNot(contains('agent=')));
  });

  testWidgets('aucun agent, aucun résultat', (tester) async {
    await open(
      tester,
      on: bench(
        snapshot: PayrollSnapshot.empty,
        book: PayrollV2School.book(manual: const []),
      ),
    );
    expect(find.text('Aucun agent'), findsOneWidget);
  });

  testWidgets('une recherche sans résultat se rouvre', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(EditableText).first, 'zzz');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Aucun dossier'), findsOneWidget);
    await tap(tester, find.text('Tout afficher'));
    expect(named('MBUYI KALOMBO'), findsWidgets);
  });

  testWidgets('une lecture en échec propose de réessayer', (tester) async {
    await open(
      tester,
      on: PayrollV2Bench(
        snapshot: const Left(StorageFailure('x')),
        book: Right(PayrollV2School.book()),
      ),
    );
    expect(find.text('Dossiers salariés'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
  });

  const pages = [
    (Size(360, 2600), 1.0),
    (Size(360, 3000), 1.3),
    (Size(800, 1900), 1.0),
    (Size(1280, 1500), 1.0),
    (Size(1440, 1500), 1.0),
  ];
  captureAt('ds-liste', pages, (tester) => open(tester, size: null));
  const long = [
    (Size(360, 5200), 1.0),
    (Size(360, 6400), 1.3),
    (Size(800, 3400), 1.0),
    (Size(1280, 2900), 1.0),
    (Size(1440, 2900), 1.0),
  ];
  captureAt(
    'ds-dossier',
    long,
    (tester) => open(tester, size: null, query: '?agent=m-1&mois=2026-08'),
  );
  captureAt('ds-brouillon', const [
    (Size(1280, 2700), 1.0),
  ], (tester) => open(tester, size: null, query: '?agent=m-2'));
  captureAt(
    'ds-versements',
    const [(Size(1280, 2300), 1.0)],
    (tester) => open(
      tester,
      size: null,
      query: '?agent=m-1&mois=2026-08&onglet=versements',
    ),
  );
  captureAt(
    'ds-echeancier',
    const [(Size(360, 900), 1.0), (Size(1280, 900), 1.0)],
    (tester) async {
      await open(tester, size: null, query: '?agent=m-2');
      await tap(tester, find.byTooltip('Échéancier').first);
    },
  );
}
