import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/constants/menu_constants.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/payroll/presentation/widgets/arrears/payroll_arrears_screen.dart';

import '../../../../test_helpers/reference_formats.dart';
import 'payroll_v2_fixtures.dart';
import 'payroll_v2_harness.dart';

/// RH · Paie ▸ Arriérés (v2) : le registre, son détail, et le circuit des
/// arriérés créés à la main.
void main() {
  setUpAll(
    () => registerFallbackValue(
      const PayrollGestureInput(PayrollPaymentGestureKind.approve),
    ),
  );

  PayrollV2Bench bench({PayrollSnapshot? snapshot, PayrollPaymentBook? book}) =>
      PayrollV2Bench(
        snapshot: Right(snapshot ?? PayrollV2School.snapshot()),
        book: Right(book ?? PayrollV2School.book()),
      );

  Future<PayrollV2Bench> open(
    WidgetTester tester, {
    PayrollV2Bench? on,
    String query = '',
    Size? size = const Size(1440, 2400),
    permissions = bursar,
    bool online = true,
  }) async {
    if (size != null) setTestWindow(tester, size);
    final b = on ?? bench();
    await b.pump(
      tester,
      const PayrollArrearsScreen(),
      subMenuId: MenuConstants.hrPayrollArrearsId,
      query: query,
      permissions: permissions,
      online: online,
    );
    return b;
  }

  testAtReferenceFormats('le registre tient', (tester, format) async {
    await open(tester, size: null);
    expect(find.text('Arriérés de salaire'), findsOneWidget);
    expect(
      find.textContaining('KALALA MUTOMBO', findRichText: true),
      findsWidgets,
    );
  });

  testAtReferenceFormats('le détail d un agent tient', (tester, format) async {
    await open(tester, size: null, query: '?agent=m-1');
    final row = find.textContaining('NSIMBA LUZOLO', findRichText: true).last;
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.text('À solder en priorité'), findsOneWidget);
  });

  testAtReferenceFormats('la fenêtre d un arriéré créé à la main tient', (
    tester,
    format,
  ) async {
    await open(tester, size: null, permissions: management);
    final row = find.textContaining('ARR-202609-01').first;
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Refuser'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Refuser'));
    await tester.pumpAndSettle();
    expect(find.text("Refuser l'arriéré"), findsOneWidget);
  });

  testWidgets('un mois porte toujours son année, un retard se dit en mots', (
    tester,
  ) async {
    await open(tester);
    expect(find.textContaining('juin 2025 · 120,00'), findsOneWidget);
    expect(find.text('15 mois · en retard'), findsOneWidget);
    expect(find.text('2 mois'), findsOneWidget);
    expect(find.textContaining('Report'), findsNothing);
  });

  testWidgets('la dette du bandeau est la somme des trois origines', (
    tester,
  ) async {
    await open(tester);
    final semantics = tester.ensureSemantics();
    // 1 306,92 différés + 225,95 acompte + 120 créés à la main.
    expect(find.text('Créés à la main'), findsNWidgets(2));
    expect(find.textContaining('Total · 10 agents'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('« Verser » n enregistre rien : il ouvre le paiement', (
    tester,
  ) async {
    final b = await open(tester);
    await tester.tap(find.text('Verser').first);
    await tester.pumpAndSettle();
    expect(b.location, '/home/paie-paiements?assistant=arrieres&agent=m-2');
    verifyNever(() => b.payrolls.disburseAll(any()));
  });

  testWidgets('« Créer un arriéré » ouvre l assistant', (tester) async {
    final b = await open(tester);
    await tester.tap(find.text('Créer un arriéré'));
    await tester.pumpAndSettle();
    expect(b.location, '/home/paie-paiements?assistant=arriere-manuel');
  });

  testWidgets('lecture seule : ni « Verser », ni « Créer », ni priorité', (
    tester,
  ) async {
    await open(tester, permissions: reader);
    expect(find.text('Verser'), findsNothing);
    expect(find.text('Créer un arriéré'), findsNothing);
    expect(find.text('À verser'), findsWidgets);
    await tester.tap(
      find.textContaining('NSIMBA LUZOLO', findRichText: true).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('À solder en priorité'), findsNothing);
    expect(find.text('Verser'), findsNothing);
  });

  testWidgets('un arriéré déjà réservé ne se paie pas deux fois', (
    tester,
  ) async {
    await open(
      tester,
      on: bench(
        book: PayrollV2School.book(more: [PayrollV2School.reserving()]),
      ),
      query: '?agent=m-11',
    );
    expect(find.text('Paiement en cours'), findsOneWidget);
    expect(find.text('Verser'), findsNothing);
  });

  testWidgets('la priorité ne vaut que pour les salaires', (tester) async {
    final b = await open(tester);
    when(
      () => b.payrolls.setArrearsPriority(
        staffMemberId: any(named: 'staffMemberId'),
        month: any(named: 'month'),
        prioritized: any(named: 'prioritized'),
      ),
    ).thenAnswer((_) async => const Right(unit));
    await tester.tap(
      find.textContaining('KALALA MUTOMBO', findRichText: true).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('À solder en priorité'), findsNothing);
    expect(find.textContaining('ne passe pas en priorité'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.textContaining('NSIMBA LUZOLO', findRichText: true).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('À solder en priorité'));
    await tester.pumpAndSettle();
    verify(
      () => b.payrolls.setArrearsPriority(
        staffMemberId: 'm-1',
        month: '2026-07',
        prioritized: true,
      ),
    ).called(1);
    verify(
      () => b.payrolls.setArrearsPriority(
        staffMemberId: 'm-1',
        month: '2026-08',
        prioritized: true,
      ),
    ).called(1);
  });

  testWidgets('le filtre et l agent se lisent dans l adresse', (tester) async {
    final b = await open(tester, query: '?filtre=crees');
    expect(find.text('Total · 1 agent'), findsOneWidget);
    await tester.tap(find.text('Différés'));
    await tester.pumpAndSettle();
    expect(b.location, endsWith('?filtre=differes'));

    b.router.go('/home/paie-arrieres?agent=m-1');
    await tester.pumpAndSettle();
    expect(find.text('Total · 1 agent'), findsOneWidget);
    await tester.tap(find.byTooltip('Retirer ce filtre'));
    await tester.pumpAndSettle();
    expect(find.text('Total · 10 agents'), findsOneWidget);
  });

  testWidgets('une recherche sans réponse propose de tout afficher', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(find.byType(TextField).first, 'zzzz');
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('Aucun arriéré dans ce filtre'), findsOneWidget);
    await tester.tap(find.text('Tout afficher'));
    await tester.pumpAndSettle();
    expect(find.text('Total · 10 agents'), findsOneWidget);
  });

  testWidgets('rien dû, base illisible, puis relue', (tester) async {
    await open(
      tester,
      on: bench(
        snapshot: PayrollSnapshot.empty,
        book: PayrollPaymentBook.empty,
      ),
    );
    expect(find.text('Aucun arriéré de salaire'), findsOneWidget);
    expect(find.textContaining('0,00'), findsWidgets);
  });

  testWidgets('une base illisible se dit, puis se relit', (tester) async {
    final b = PayrollV2Bench(
      snapshot: Right(PayrollV2School.snapshot()),
      book: const Left(StorageFailure('x')),
    );
    await open(tester, on: b);
    expect(find.text('Réessayer'), findsOneWidget);
    b.book = Right(PayrollV2School.book());
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Total · 10 agents'), findsOneWidget);
  });

  group('arriérés créés à la main', () {
    Future<void> openArrear(WidgetTester tester, String reference) async {
      final row = find.textContaining(reference).first;
      await tester.ensureVisible(row);
      await tester.tap(row);
      await tester.pumpAndSettle();
    }

    testWidgets('la direction approuve : l état suit l accusé', (tester) async {
      final b = await open(tester, permissions: management);
      when(
        () => b.arrears.recordGesture(any(), any()),
      ).thenAnswer((_) async => const Right('g-x'));
      when(() => b.receipts.ofGesture('g-x')).thenAnswer((_) async {
        b.book = Right(
          PayrollV2School.book(
            manual: [
              PayrollV2School.opening(),
              PayrollV2School.adjustment(status: ManualArrearStatus.approved),
            ],
          ),
        );
        return PayrollReceipt.accepted;
      });
      await openArrear(tester, 'ARR-202609-01');
      await tester.tap(find.text('Approuver'));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Approuver l'arriéré"));
      await tester.pumpAndSettle();
      // La fenêtre s'est refermée ; la dette compte les 70 $ de plus.
      expect(find.text("Approuver l'arriéré"), findsNothing);
      expect(find.textContaining('juil. 2026 · 35,00'), findsWidgets);
    });

    testWidgets('refuser demande un motif de quatre caractères', (
      tester,
    ) async {
      final b = await open(tester, permissions: management);
      when(
        () => b.arrears.recordGesture(any(), any()),
      ).thenAnswer((_) async => const Right('g-x'));
      when(
        () => b.receipts.ofGesture('g-x'),
      ).thenAnswer((_) async => PayrollReceipt.sending);
      await openArrear(tester, 'ARR-202609-01');
      await tester.tap(find.text('Refuser'));
      await tester.pumpAndSettle();
      await tester.tap(find.text("Refuser l'arriéré"));
      await tester.pumpAndSettle();
      verifyNever(() => b.arrears.recordGesture(any(), any()));
      await tester.enterText(find.byType(TextField).last, 'Déjà payé en août');
      await tester.pump();
      await tester.tap(find.text("Refuser l'arriéré"));
      await tester.pumpAndSettle();
      final sent =
          verify(
                () => b.arrears.recordGesture('arr-2', captureAny()),
              ).captured.single
              as PayrollGestureInput;
      expect(sent.kind, PayrollPaymentGestureKind.reject);
      expect(sent.reason, 'Déjà payé en août');
    });

    testWidgets('hors ligne, les gestes se grisent et le disent', (
      tester,
    ) async {
      final b = await open(tester, permissions: management, online: false);
      await openArrear(tester, 'ARR-202609-01');
      expect(find.textContaining('demande le réseau'), findsOneWidget);
      await tester.tap(find.text('Approuver'));
      await tester.pumpAndSettle();
      expect(find.text("Approuver l'arriéré"), findsNothing);
      verifyNever(() => b.arrears.recordGesture(any(), any()));
    });

    testWidgets('l économe retire sa demande, il ne l approuve pas', (
      tester,
    ) async {
      await open(tester);
      await openArrear(tester, 'ARR-202609-01');
      expect(find.text('Retirer'), findsOneWidget);
      expect(find.text('Approuver'), findsNothing);
      expect(find.text('Refuser'), findsNothing);
    });

    testWidgets('une déclaration se vérifie ou se signale', (tester) async {
      final b = await open(
        tester,
        on: bench(
          book: PayrollV2School.book(
            manual: [
              PayrollV2School.opening(review: PayrollReviewStatus.toReview),
            ],
          ),
        ),
        permissions: management,
      );
      when(
        () => b.arrears.recordGesture(any(), any()),
      ).thenAnswer((_) async => const Right('g-x'));
      when(
        () => b.receipts.ofGesture('g-x'),
      ).thenAnswer((_) async => PayrollReceipt.refused);
      await openArrear(tester, 'ARR-202608-01');
      expect(find.text('Conforme'), findsOneWidget);
      await tester.tap(find.text('Signaler'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Agent non convenu'));
      await tester.pump();
      await tester.tap(find.text('Envoyer le signalement'));
      await tester.pumpAndSettle();
      final sent =
          verify(
                () => b.arrears.recordGesture('arr-1', captureAny()),
              ).captured.single
              as PayrollGestureInput;
      expect(sent.flagReasonCode, 'STAFF');
      expect(find.textContaining('Le serveur a refusé'), findsOneWidget);
    });

    testWidgets('signalée, une déclaration s annule tant que rien n est payé', (
      tester,
    ) async {
      await open(
        tester,
        on: bench(
          book: PayrollV2School.book(
            manual: [
              PayrollV2School.opening(
                review: PayrollReviewStatus.flagged,
                flag: const PayrollPaymentFlag(
                  code: 'STAFF',
                  label: 'Agent non convenu',
                ),
              ),
            ],
          ),
        ),
      );
      await openArrear(tester, 'ARR-202608-01');
      expect(find.textContaining('Signalé par la direction'), findsOneWidget);
      expect(find.text('Annuler la déclaration'), findsOneWidget);
    });

    testWidgets('une preuve hors tablette et sans réseau se dit', (
      tester,
    ) async {
      final b = await open(tester);
      registerFallbackValue(
        const PayrollPaymentProof(id: 'x', contentType: '', sizeBytes: 0),
      );
      when(
        () => b.arrears.proofBytes(any(), any()),
      ).thenAnswer((_) async => const Left(NetworkFailure('x')));
      await openArrear(tester, 'ARR-202608-01');
      await tester.ensureVisible(find.text('accord.pdf'));
      await tester.tap(find.text('accord.pdf'));
      await tester.pumpAndSettle();
      expect(find.textContaining("n'est pas sur la tablette"), findsOneWidget);
    });
  });

  // ── Rendus comparés aux maquettes ─────────────────────────────────────────

  const page = [
    (Size(360, 3300), 1.0),
    (Size(360, 4300), 1.3),
    (Size(800, 2000), 1.0),
    (Size(1280, 1850), 1.0),
    (Size(1440, 1850), 1.0),
  ];
  captureAt('ar-page', page, (tester) => open(tester, size: null));
  const window = [(Size(360, 740), 1.0), (Size(1280, 800), 1.0)];
  captureAt('ar-detail', window, (tester) async {
    await open(tester, size: null, query: '?agent=m-1');
    final row = find.textContaining('NSIMBA LUZOLO', findRichText: true).last;
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
  });
  captureAt('ar-manuel', window, (tester) async {
    await open(tester, size: null, permissions: management);
    final row = find.textContaining('ARR-202609-01').first;
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
  });
}
