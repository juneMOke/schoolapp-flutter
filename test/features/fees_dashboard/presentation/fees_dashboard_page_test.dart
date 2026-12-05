import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/fees_dashboard/data/fees_dashboard_wire.dart';
import 'package:school_app_flutter/features/fees_dashboard/domain/entities/fees_payments_filter.dart';
import 'package:school_app_flutter/features/finance/domain/entities/finance_till/till_window.dart';

import '../../../test_helpers/reference_formats.dart';
import '../fixtures/fees_fixtures.dart';
import 'fees_dashboard_page_harness.dart';

void main() {
  late FeesDashboardHarness h;

  setUpAll(FeesDashboardHarness.registerFallbacks);
  setUp(() {
    h = FeesDashboardHarness()..setUp();
  });
  tearDown(() => h.tearDown());

  for (final format in kReferenceFormats) {
    testWidgets('tient sans débordement — $format', (tester) async {
      await h.pump(tester, size: format.size, textScale: format.textScale);
      expect(tester.takeException(), isNull);
      expect(find.text('Tableau de bord'), findsWidgets);
    });
  }

  testWidgets('les deux devises, sans conversion, et les reçus émis', (
    tester,
  ) async {
    await h.pump(tester);

    expect(find.text('DOLLARS · FRAIS PERÇUS'), findsOneWidget);
    expect(find.text('FRANCS · FRAIS PERÇUS'), findsOneWidget);
    expect(find.text('REÇUS ÉMIS'), findsOneWidget);
    expect(find.text('Par rubrique · dollars'), findsOneWidget);
    expect(find.text('Par rubrique · francs'), findsOneWidget);
    expect(find.text('Frais perçus jour par jour · dollars'), findsOneWidget);
    expect(find.text('Frais perçus jour par jour · francs'), findsOneWidget);
    // Ni boutique, ni caisse : le mot a quitté l'écran.
    expect(find.textContaining('Boutique'), findsNothing);
    expect(find.textContaining('Caisse'), findsNothing);
  });

  testWidgets('la question de l’adresse est posée à l’ouverture', (
    tester,
  ) async {
    await h.pump(tester, query: 'periode=month&devise=CDF&page=2');

    verify(() => h.repository.dashboard(const TillWindow.month())).called(1);
    verify(
      () => h.repository.payments(
        const TillWindow.month(),
        const FeesPaymentsFilter(currency: 'CDF'),
        page: 1,
        size: 8,
      ),
    ).called(1);
  });

  testWidgets('changer de période écrit l’adresse et ramène en page 1', (
    tester,
  ) async {
    await h.pump(tester, query: 'page=2');

    await tester.tap(find.text('Ce mois'));
    await tester.pumpAndSettle();

    expect(h.address['periode'], 'month');
    expect(h.address.containsKey('page'), isFalse);
  });

  testWidgets('les numéros de page mènent à la page choisie', (tester) async {
    when(
      () => h.repository.payments(
        any(),
        any(),
        page: any(named: 'page'),
        size: any(named: 'size'),
      ),
    ).thenAnswer((call) async {
      final json = feesPaymentsJson()
        ..['page'] = call.namedArguments[#page]
        ..['totalElements'] = 20
        ..['totalPages'] = 3;
      return Right(FeesDashboardWire.paymentsPage(json));
    });

    await h.pump(tester);
    await tester.ensureVisible(find.text('3'));
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();

    expect(h.address['page'], '3');
    verify(
      () => h.repository.payments(
        any(),
        any(),
        page: 2,
        size: any(named: 'size'),
      ),
    ).called(1);
  });

  testWidgets('une liste filtrée vide propose d’effacer les filtres', (
    tester,
  ) async {
    when(
      () => h.repository.payments(
        any(),
        any(),
        page: any(named: 'page'),
        size: any(named: 'size'),
      ),
    ).thenAnswer((_) async {
      final json = feesPaymentsJson()
        ..['content'] = <Object>[]
        ..['totalElements'] = 0
        ..['totalPages'] = 0;
      return Right(FeesDashboardWire.paymentsPage(json));
    });

    await h.pump(tester, query: 'devise=CDF');
    expect(
      find.text('Aucun paiement ne correspond à ces filtres'),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Effacer les filtres'));
    await tester.tap(find.text('Effacer les filtres'));
    await tester.pumpAndSettle();

    expect(h.address.containsKey('devise'), isFalse);
  });

  testWidgets('un 403 sur la liste laisse les chiffres à l’écran', (
    tester,
  ) async {
    when(
      () => h.repository.payments(
        any(),
        any(),
        page: any(named: 'page'),
        size: any(named: 'size'),
      ),
    ).thenAnswer((_) async => const Left(UnauthorizedFailure('403')));

    await h.pump(tester);

    expect(find.text('DOLLARS · FRAIS PERÇUS'), findsOneWidget);
    expect(find.text('Liste nominative non autorisée'), findsOneWidget);
    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets('une période vide propose d’élargir, les tuiles restent', (
    tester,
  ) async {
    final json = feesDashboardJson();
    for (final block in json['currencies'] as List) {
      (block as Map)
        ..['receiptCount'] = 0
        ..['total'] = 0
        ..['byFeeCode'] = <Object>[];
    }
    when(
      () => h.repository.dashboard(any()),
    ).thenAnswer((_) async => Right(FeesDashboardWire.dashboard(json)));

    await h.pump(tester);

    expect(find.text('Aucun frais perçu sur la période'), findsOneWidget);
    expect(find.text('FRANCS · FRAIS PERÇUS'), findsOneWidget);
    await tester.tap(find.text('Voir la semaine'));
    await tester.pumpAndSettle();
    expect(h.address['periode'], 'week');
  });

  testWidgets('pastilles acompte / soldé et paiement mixte signalé', (
    tester,
  ) async {
    await h.pump(tester);

    expect(find.text('Scolarité · acompte'), findsOneWidget);
    expect(find.text('Fournitures · soldé'), findsWidgets);
    expect(
      find.textContaining('apparaît sur deux lignes sous le même numéro'),
      findsOneWidget,
    );
  });
}
