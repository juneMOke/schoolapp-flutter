import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/features/finance/cashier/data/collect/counter_collect_recorder.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_correction.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_line.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_origin.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/payment_correction_repository.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/correct_payment_use_case.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/offline/domain/repositories/finance_offline_repository.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/record_counter_payment_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/record_payment_use_case.dart';

class _Repo extends Mock implements FinanceOfflineRepository {}

const rate = 2850 * 1000000;

CollectLine line(
  String id,
  int remaining,
  String currency, {
  String? payIn,
  int? typed,
  CollectDriver driver = CollectDriver.value,
}) {
  final i = AccountInstallment(
    chargeId: id,
    feeTariffId: 'tarif-$id',
    rank: 1,
    label: 'T1',
    expectedCents: remaining,
    paidCents: 0,
    currency: currency,
    dueAt: '2026-09-01',
  );
  return CollectLine(
    fee: AccountFee(
      key: id,
      name: 'Frais $id',
      feeCode: 'TUITION',
      currency: currency,
      installments: [i],
    ),
    installments: [i],
    dueCents: i.remainingCents,
    checked: true,
    payIn: payIn ?? currency,
    typedCents: typed,
    driver: driver,
  );
}

CollectCash preview(List<CollectLine> lines) {
  final recorder = CounterCollectRecorder(
    RecordCounterPaymentUseCase(RecordPaymentUseCase(_Repo())),
    CorrectPaymentUseCase(_Corrections()),
    now: () => DateTime.utc(2026, 9, 5, 10),
  );
  return recorder
      .preview(
        studentId: 's1',
        academicYearId: 'ay',
        plan: CollectPlan.of(lines, rate),
      )
      .fold((f) => throw StateError('$f'), (c) => c);
}

class _Corrections implements PaymentCorrectionRepository {
  final drafts = <PaymentCorrectionDraft>[];

  @override
  Future<Either<Failure, PaymentCorrectionOutcome>> correctPayment(
    PaymentCorrectionDraft draft,
  ) async {
    drafts.add(draft);
    return const Right(
      PaymentCorrectionOutcome(correctionId: 'k', replacementPaymentId: 'p2'),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeDraft extends Fake implements RecordPaymentDraft {}

void main() {
  setUpAll(() => registerFallbackValue(_FakeDraft()));

  test('corriger : un seul geste, à la date de l origine, sans mouvement de '
      'caisse', () async {
    final repo = _Repo();
    final corrections = _Corrections();
    final result =
        await CounterCollectRecorder(
          RecordCounterPaymentUseCase(RecordPaymentUseCase(repo)),
          CorrectPaymentUseCase(corrections),
          now: () => DateTime.utc(2026, 9, 5, 10),
        ).replace(
          correction: const CollectCorrection(
            origin: PaymentCorrectionOrigin(
              paymentId: 'p1',
              studentId: 's1',
              paidAt: '2026-09-03T09:31:00.000Z',
            ),
            reason: PaymentCorrectionReason.wrongAmount,
            student: AccountStudent(
              studentId: 's1',
              lastName: 'Banza',
              surname: '',
              firstName: 'Josué',
              matricule: null,
              levelName: null,
              cycleCode: null,
            ),
          ),
          studentId: 's2',
          academicYearId: 'ay',
          plan: CollectPlan.of([line('a', 8000, 'USD', payIn: 'CDF')], rate),
        );
    expect(result, const Right<Failure, String>('p2'));
    final draft = corrections.drafts.single;
    expect(draft.paymentId, 'p1');
    expect(draft.cashMoved, isFalse);
    expect(draft.replacement?.paidAt, '2026-09-03T09:31:00.000Z');
    expect(draft.replacement?.studentId, 's2');
    verifyNever(() => repo.recordPayment(any()));
  });

  test(
    'deux tranches de même nature partent avec leur ligne de grille',
    () async {
      // Sans elle, le serveur ne sait pas laquelle est réglée et refuse tout le
      // versement (AMBIGUOUS_FEE_CODE).
      final repo = _Repo();
      when(
        () => repo.recordPayment(any()),
      ).thenAnswer((_) async => const Right('p'));
      final result =
          await CounterCollectRecorder(
            RecordCounterPaymentUseCase(RecordPaymentUseCase(repo)),
            CorrectPaymentUseCase(_Corrections()),
            now: () => DateTime.utc(2026, 9, 5, 10),
          ).record(
            studentId: 's1',
            academicYearId: 'ay',
            plan: CollectPlan.of([
              line('t1', 8000, 'USD'),
              line('t2', 8000, 'USD'),
            ], rate),
          );
      expect(result.isRight(), isTrue);
      final draft =
          verify(() => repo.recordPayment(captureAny())).captured.single
              as RecordPaymentDraft;
      expect(
        [for (final a in draft.allocations) a.feeTariffId],
        ['tarif-t1', 'tarif-t2'],
      );
    },
  );

  test('A bis à la valeur exacte : le tiroir ne compte que le reçu', () {
    // 31 \$ à 2 850 = 88 350 FC ; la règle A en demanderait 88 500.
    final cash = preview([
      line(
        'a',
        3100,
        'USD',
        payIn: 'CDF',
        typed: 8835000,
        driver: CollectDriver.given,
      ),
    ]);
    expect(cash.collected.amountIn('CDF')?.amountInCents, 8835000);
  });

  test('un reste sous 250 FC ne se règle pas par zéro franc', () {
    final recorder = CounterCollectRecorder(
      RecordCounterPaymentUseCase(RecordPaymentUseCase(_Repo())),
      CorrectPaymentUseCase(_Corrections()),
    );
    final r = recorder.preview(
      studentId: 's1',
      academicYearId: 'ay',
      plan: CollectPlan.of([line('a', 5, 'USD', payIn: 'CDF')], rate),
    );
    expect(r.isLeft(), isTrue);
  });

  test('maquette 17 : 228 000 FC et 40 \$, sans rendu', () {
    final cash = preview([
      line('c2', 8000, 'USD', payIn: 'CDF'),
      line('c5', 4000, 'USD'),
    ]);
    expect(cash.collected.amountIn('CDF')?.amountInCents, 22800000);
    expect(cash.collected.amountIn('USD')?.amountInCents, 4000);
    expect(cash.changeGiven, isNull);
  });

  test('B : 85 000 FC réglés en dollars, 30 \$ et 500 FC rendus', () {
    final cash = preview([line('c1', 8500000, 'CDF', payIn: 'USD')]);
    expect(cash.collected.amountIn('USD')?.amountInCents, 3000);
    expect(cash.changeGiven?.amountInCents, 50000);
  });

  test('A bis : 100 000 FC donnés sur 240 \$, perçu tel quel', () {
    final cash = preview([
      line(
        'c3',
        24000,
        'USD',
        payIn: 'CDF',
        typed: 10000000,
        driver: CollectDriver.given,
      ),
    ]);
    expect(cash.collected.amountIn('CDF')?.amountInCents, 10000000);
  });

  test('deux frais en \$ payés en FC : un seul arrondi sur le total', () {
    final cash = preview([
      line('a', 3300, 'USD', payIn: 'CDF'),
      line('b', 3300, 'USD', payIn: 'CDF'),
    ]);
    // 66 \$ × 2 850 = 188 100 → 188 000 (et non 2 × 94 000 = 188 000 ici).
    expect(cash.collected.amountIn('CDF')?.amountInCents, 18800000);
  });

  test('B bis : 20 \$ donnés sur 85 000 FC, acompte de 57 000 FC', () {
    final lines = [
      line(
        'c1',
        8500000,
        'CDF',
        payIn: 'USD',
        typed: 2000,
        driver: CollectDriver.given,
      ),
    ];
    final cash = preview(lines);
    expect(cash.collected.amountIn('USD')?.amountInCents, 2000);
    expect(cash.changeGiven, isNull);
    // 20 \$ au taux 2 850 : 57 000 FC imputés, la tranche reste ouverte.
    final o = CollectPlan.of(lines, rate).outcomes.single;
    expect(o.allocationCents, 5700000);
    expect(o.settles, isFalse);
  });

  test('B bis : des dollars qui couvrent tout le reste, c’est B', () {
    final cash = preview([
      line(
        'c1',
        8500000,
        'CDF',
        payIn: 'USD',
        typed: 5000,
        driver: CollectDriver.given,
      ),
    ]);
    // Le dollar entier de B (30 \$), 500 FC rendus ; les 20 \$ de trop
    // repartent sur place, hors du versement.
    expect(cash.collected.amountIn('USD')?.amountInCents, 3000);
    expect(cash.changeGiven?.amountInCents, 50000);
  });

  test(
    'B bis : entre le reste exact et le dollar entier, ni l’un ni l’autre',
    () {
      // 29,85 \$ valent 85 052,5 FC : plus que les 85 000 FC dus, moins que les
      // 30 \$ de B. Le serveur refuserait ; la ligne ne compte pas.
      final lines = [
        line(
          'c1',
          8500000,
          'CDF',
          payIn: 'USD',
          typed: 2985,
          driver: CollectDriver.given,
        ),
      ];
      expect(CollectPlan.of(lines, rate).outcomes, isEmpty);
      // 29,83 \$ : l'écart tient dans la tolérance, l'acompte solde la tranche.
      final ok = CollectPlan.of([
        line(
          'c1',
          8500000,
          'CDF',
          payIn: 'USD',
          typed: 2983,
          driver: CollectDriver.given,
        ),
      ], rate);
      expect(ok.outcomes.single.allocationCents, 8500000);
      expect(ok.outcomes.single.receivedCents, 2983);
      expect(ok.outcomes.single.changeCdfCents, 0);
      // Le planificateur et le rapprochement du serveur l'acceptent aussi.
      final cash = preview([
        line(
          'c1',
          8500000,
          'CDF',
          payIn: 'USD',
          typed: 2983,
          driver: CollectDriver.given,
        ),
      ]);
      expect(cash.collected.amountIn('USD')?.amountInCents, 2983);
      expect(cash.changeGiven, isNull);
    },
  );

  group('un frais en tranches', () {
    CollectLine fee(
      String currency,
      int each, {
      String? payIn,
      int? typed,
      CollectDriver driver = CollectDriver.value,
    }) =>
        CollectLine.of(
          AccountFee(
            key: 'sco',
            name: 'Minerval',
            feeCode: 'TUITION',
            currency: currency,
            installments: [
              for (var r = 1; r <= 3; r++)
                AccountInstallment(
                  chargeId: 't$r',
                  feeTariffId: 'tarif-t$r',
                  rank: r,
                  label: 'Minerval — T$r',
                  expectedCents: each,
                  paidCents: 0,
                  currency: currency,
                  dueAt: '2026-0$r-01',
                ),
            ],
          ),
          DateTime(2026, 1, 15),
        )!.copyWith(
          checked: true,
          payIn: payIn,
          clearTyped: true,
          typedCents: typed,
          driver: driver,
        );

    Future<RecordPaymentDraft> write(CollectLine line) async {
      final repo = _Repo();
      when(
        () => repo.recordPayment(any()),
      ).thenAnswer((_) async => const Right('p'));
      final result =
          await CounterCollectRecorder(
            RecordCounterPaymentUseCase(RecordPaymentUseCase(repo)),
            CorrectPaymentUseCase(_Corrections()),
            now: () => DateTime.utc(2026, 9, 5, 10),
          ).record(
            studentId: 's1',
            academicYearId: 'ay',
            plan: CollectPlan.of([line], rate),
          );
      expect(result.isRight(), isTrue);
      return verify(() => repo.recordPayment(captureAny())).captured.single
          as RecordPaymentDraft;
    }

    List<(String?, String?, int)> parts(RecordPaymentDraft d) => [
      for (final a in d.allocations)
        (a.feeTariffId, a.studentChargeLabel, a.amountInCents),
    ];

    test(
      '100 \$ sur 3 × 80 \$ : T1 soldée, 20 \$ sur T2, rien sur T3',
      () async {
        final draft = await write(fee('USD', 8000, typed: 10000));
        expect(parts(draft), [
          ('tarif-t1', 'Minerval — T1', 8000),
          ('tarif-t2', 'Minerval — T2', 2000),
        ]);
        expect(draft.tenders!.single.amountInCents, 10000);
      },
    );

    test(
      'A bis : 300 000 FC donnés, une seule conversion et un seul perçu',
      () async {
        final draft = await write(
          fee(
            'USD',
            8000,
            payIn: 'CDF',
            typed: 30000000,
            driver: CollectDriver.given,
          ),
        );
        // 300 000 / 2 850 = 105,26 \$ : 80 \$ puis 25,26 \$.
        expect(
          [for (final a in draft.allocations) a.amountInCents],
          [8000, 2526],
        );
        expect(draft.tenders!.single.amountInCents, 30000000);
      },
    );

    test('B bis : 40 \$ donnés sur 3 × 85 000 FC', () async {
      final draft = await write(
        fee(
          'CDF',
          8500000,
          payIn: 'USD',
          typed: 4000,
          driver: CollectDriver.given,
        ),
      );
      expect(
        [for (final a in draft.allocations) a.amountInCents],
        [8500000, 2900000],
      );
      expect(draft.tenders!.single.amountInCents, 4000);
    });

    test('B : tout le frais en dollars, un seul rendu', () async {
      final draft = await write(fee('CDF', 8500000, payIn: 'USD'));
      expect(draft.allocations, hasLength(3));
      // 255 000 / 2 850 = 89,47 → 90 \$, 1 500 FC rendus.
      expect(draft.tenders!.single.amountInCents, 9000);
      expect(draft.changeGiven.single.amountInCents, 150000);
    });
  });
}
