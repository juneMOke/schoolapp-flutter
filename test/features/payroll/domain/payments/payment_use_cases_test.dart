import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/manual_arrear.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_book.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_rule.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payments/payroll_payment_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_disbursement.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_enums.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_header.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_line.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_settings.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_payment_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_ledger.dart';
import 'package:school_app_flutter/features/payroll/domain/services/payments/payroll_payment_policy.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/manual_arrear_use_cases.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_payment_use_cases.dart';

import '../../payroll_builders.dart';

class _Payments extends Mock implements PayrollPaymentRepository {}

class _Arrears extends Mock implements ManualArrearRepository {}

const _month = '2026-08';
const _all = PayrollRights(
  canRead: true,
  canWrite: true,
  canManage: true,
  canDeclare: true,
);
const _cash = PayrollPayout(mode: PayoutMode.cash, signedRegister: true);

PayrollPaymentLine _line(
  String staff,
  int amount, {
  required int due,
  String key = _month,
  PayrollItemSource source = PayrollItemSource.payroll,
}) => PayrollPaymentLine(
  staffMemberId: staff,
  items: [
    PayrollPaymentItem(
      source: source,
      key: key,
      dueInCents: due,
      amountInCents: amount,
    ),
  ],
);

PayrollPayment _payment(
  String id,
  PayrollPaymentStatus status,
  List<PayrollPaymentLine> lines, {
  PayrollReviewStatus? review,
  String at = '2026-09-01T00:00:00Z',
}) => PayrollPayment(
  id: id,
  kind: PayrollPaymentKind.salaries,
  month: _month,
  currency: 'USD',
  sharePercent: 100,
  roundingStepInCents: 1,
  lines: lines,
  status: status,
  circuit: review == null
      ? PayrollCircuitKind.validation
      : PayrollCircuitKind.declaration,
  reviewStatus: review,
  clientUpdatedAt: at,
);

PayrollDisbursement _paid(String staff, int amount, {String? paymentId}) =>
    PayrollDisbursement(
      id: 'd-$staff-$amount',
      month: _month,
      staffMemberId: staff,
      validationGestureId: 'v',
      amount: Money(amount, 'USD'),
      mode: PayoutMode.cash,
      paidAt: '2026-09-02T00:00:00Z',
      paymentId: paymentId,
    );

PayrollPaymentContext _context({
  List<PayrollPayment> payments = const [],
  List<ManualArrear> arrears = const [],
  List<PayrollDisbursement> disbursements = const [],
  PayrollPaymentSettings settings = PayrollPaymentSettings.defaults,
  Map<String, PayrollStatus> months = const {_month: PayrollStatus.validated},
  bool online = true,
}) => PayrollPaymentContext(
  rights: _all,
  online: online,
  ledger: PayrollPaymentLedger(
    PayrollSnapshot(
      members: const [],
      contractsByMember: const {},
      settings: PayrollSettings.defaults.copyWith(payments: settings),
      profiles: const {},
      headers: {
        for (final entry in months.entries)
          entry.key: PayrollHeader(
            id: entry.key,
            month: entry.key,
            status: entry.value,
            validationGestureId: entry.value == PayrollStatus.validated
                ? 'v-${entry.key}'
                : null,
          ),
      },
      variables: const {},
      frozenLines: {
        for (final entry in months.entries)
          if (entry.value == PayrollStatus.validated)
            entry.key: <PayrollLine>[
              frozenLine('m-1', entry.key, gross: 10000),
              frozenLine('m-2', entry.key, gross: 5000),
            ],
      },
      summaries: const {},
      gestures: const [],
      advances: const [],
      disbursements: disbursements,
      schoolYears: const [],
      shareTraces: const {},
      hasEverSynced: true,
    ),
    PayrollPaymentBook(payments: payments, manualArrears: arrears),
  ),
);

PayrollPaymentRule? _rule(Either<Failure, Object?> result) => result.fold(
  (failure) =>
      failure is PayrollPaymentRuleFailure ? failure.rule : fail('$failure'),
  (_) => null,
);

void main() {
  late _Payments payments;
  setUpAll(() {
    registerFallbackValue(
      const PayrollGestureInput(PayrollPaymentGestureKind.submit),
    );
    registerFallbackValue(
      const PayrollPaymentDraft(
        kind: PayrollPaymentKind.salaries,
        currency: 'USD',
        lines: [],
      ),
    );
    registerFallbackValue(
      const PayrollDeclarationInput(approvalMethodCode: 'x'),
    );
    registerFallbackValue(
      const PayrollPaymentPayoutDraft(
        paymentId: '',
        staffMemberId: '',
        items: [],
        amounts: [],
        payout: _cash,
        validationGestureIds: {},
      ),
    );
    registerFallbackValue(
      const ManualArrearDraft(
        nature: ManualArrearNature.other,
        originMonth: _month,
        currency: 'USD',
        amountPerStaffInCents: 1,
        staffMemberIds: [],
      ),
    );
  });
  setUp(() {
    payments = _Payments();
    when(
      () => payments.recordGesture(any(), any()),
    ).thenAnswer((_) async => const Right('g'));
    when(
      () => payments.disburse(any()),
    ).thenAnswer((_) async => const Right(unit));
    when(
      () => payments.declare(
        any(),
        any(),
        gesture: any(named: 'gesture'),
        needsReceipt: any(named: 'needsReceipt'),
        validationGestureIds: any(named: 'validationGestureIds'),
      ),
    ).thenAnswer((_) async => const Right('g'));
  });

  group('soumettre', () {
    Future<Either<Failure, String>> submit(
      PayrollPayment payment,
      PayrollPaymentContext context,
    ) => RecordPayrollPaymentGestureUseCase(payments)(
      context,
      payment,
      PayrollPaymentGestureKind.submit,
    );

    test('deuxième paiement : le dû est ce qui reste', () async {
      final first = _payment('p-1', PayrollPaymentStatus.approved, [
        _line('m-1', 6000, due: 10000),
      ]);
      final second = _payment('p-2', PayrollPaymentStatus.draft, [
        _line('m-1', 2000, due: 4000),
      ]);
      final context = _context(payments: [first, second]);
      expect(_rule(await submit(second, context)), isNull);
      final sent =
          verify(
                () => payments.recordGesture('p-2', captureAny()),
              ).captured.single
              as PayrollGestureInput;
      expect(sent.linesDigest, hasLength(64));
      expect(sent.payrollExpected, isNull);
    });

    test('au-delà du disponible : refusé, l agent nommé', () async {
      final first = _payment('p-1', PayrollPaymentStatus.submitted, [
        _line('m-1', 6000, due: 10000),
      ]);
      final second = _payment('p-2', PayrollPaymentStatus.draft, [
        _line('m-1', 6000, due: 10000),
        _line('m-2', 5000, due: 5000),
      ]);
      final result = await submit(second, _context(payments: [first, second]));
      expect(_rule(result), PayrollPaymentRule.exceedsAvailable);
      result.leftMap(
        (f) => expect((f as PayrollPaymentRuleFailure).staffMemberIds, {'m-1'}),
      );
      verifyNever(() => payments.recordGesture(any(), any()));
    });

    test('un dû périmé se revoit ; vide ou à 0 ne part pas', () async {
      Future<PayrollPaymentRule?> of(List<PayrollPaymentLine> lines) async {
        final p = _payment('p-1', PayrollPaymentStatus.draft, lines);
        return _rule(await submit(p, _context(payments: [p])));
      }

      expect(await of([_line('m-1', 100, due: 900)]), PayrollPaymentRule.stale);
      expect(await of(const []), PayrollPaymentRule.empty);
      expect(await of([_line('m-1', 0, due: 10000)]), PayrollPaymentRule.empty);
    });

    test('l ordre des mois', () async {
      final p = _payment('p-1', PayrollPaymentStatus.draft, [
        _line('m-1', 100, due: 100),
      ]);
      Future<PayrollPaymentRule?> withMonth(
        String month,
        PayrollStatus status,
      ) async => _rule(
        await submit(p, _context(payments: [p], months: {month: status})),
      );
      expect(
        await withMonth('2026-07', PayrollStatus.submitted),
        PayrollPaymentRule.previousNotValidated,
      );
      expect(
        await withMonth('2026-09', PayrollStatus.submitted),
        PayrollPaymentRule.laterPayrollLocked,
      );
      // Un mois d'avant revenu au brouillon ne bloque plus.
      expect(
        await withMonth('2026-07', PayrollStatus.draft),
        PayrollPaymentRule.exceedsAvailable,
      );
    });
  });

  test('refuser et signaler veulent leur motif', () async {
    final useCase = RecordPayrollPaymentGestureUseCase(payments);
    final submitted = _payment('p', PayrollPaymentStatus.submitted, const []);
    expect(
      _rule(
        await useCase(
          _context(payments: [submitted]),
          submitted,
          PayrollPaymentGestureKind.reject,
          reason: 'non',
        ),
      ),
      PayrollPaymentRule.reasonRequired,
    );
    final declared = _payment(
      'p',
      PayrollPaymentStatus.paid,
      const [],
      review: PayrollReviewStatus.toReview,
    );
    const settings = PayrollPaymentSettings(
      flagReasons: [
        PayrollChoice(code: 'OLD', label: 'Ancien', archived: true),
        PayrollChoice(code: 'AMOUNT_DIFFERS', label: 'Montant'),
      ],
    );
    for (final (code, rule) in [
      ('OLD', PayrollPaymentRule.flagReasonRequired),
      ('AMOUNT_DIFFERS', null),
    ]) {
      expect(
        _rule(
          await useCase(
            _context(payments: [declared], settings: settings),
            declared,
            PayrollPaymentGestureKind.reviewFlag,
            flagReasonCode: code,
          ),
        ),
        rule,
      );
    }
  });

  group('verser', () {
    DisbursePayrollPaymentUseCase useCase() =>
        DisbursePayrollPaymentUseCase(payments);
    final approved = _payment('p-1', PayrollPaymentStatus.approved, [
      _line('m-1', 6000, due: 10000),
    ]);

    test('par défaut, tout le reste ; un versement v1 le réduit', () async {
      expect(
        _rule(
          await useCase()(
            _context(payments: [approved], disbursements: [_paid('m-1', 7000)]),
            approved,
            'm-1',
            _cash,
          ),
        ),
        isNull,
      );
      final draft =
          verify(() => payments.disburse(captureAny())).captured.single
              as PayrollPaymentPayoutDraft;
      expect(draft.amounts, [3000]);
      expect(draft.validationGestureIds, {_month: 'v-$_month'});
    });

    test(
      'au-delà du reste, sans signature, mois pas descendu : refusé',
      () async {
        final context = _context(payments: [approved]);
        expect(
          _rule(
            await useCase()(context, approved, 'm-1', _cash, amounts: [6001]),
          ),
          PayrollPaymentRule.exceedsBalance,
        );
        expect(
          _rule(
            await useCase()(
              context,
              approved,
              'm-1',
              const PayrollPayout(mode: PayoutMode.cash),
            ),
          ),
          PayrollPaymentRule.signatureRequired,
        );
        expect(
          _rule(
            await useCase()(
              _context(payments: [approved], months: const {}),
              approved,
              'm-1',
              _cash,
            ),
          ),
          PayrollPaymentRule.notValidated,
        );
      },
    );
  });

  group('déclarer', () {
    const settings = PayrollPaymentSettings(
      declarationEnabled: true,
      declarationLimits: {'USD': 10000},
      approvalMethods: [PayrollChoice(code: 'PHONE', label: 'Téléphone')],
    );
    Future<PayrollPaymentRule?> declare(
      PayrollPaymentContext context, {
      int amount = 5000,
      String method = 'PHONE',
      Map<String, PayrollPayout>? paid,
    }) async => _rule(
      await DeclarePayrollPaymentUseCase(payments)(
        context,
        PayrollPaymentDraft(
          kind: PayrollPaymentKind.salaries,
          month: _month,
          currency: 'USD',
          lines: [_line('m-2', amount, due: 5000)],
        ),
        PayrollDeclarationInput(approvalMethodCode: method, alreadyPaid: paid),
      ),
    );

    test('coupée au départ', () async {
      expect(await declare(_context()), PayrollPaymentRule.declarationDisabled);
    });

    test('le plafond compte les déclarations pas encore conformes', () async {
      PayrollPayment other(PayrollReviewStatus review) => _payment(
        'p-0',
        PayrollPaymentStatus.paid,
        [_line('m-1', 6000, due: 10000)],
        review: review,
      );
      for (final (review, rule) in [
        (
          PayrollReviewStatus.toReview,
          PayrollPaymentRule.declarationLimitExceeded,
        ),
        (
          PayrollReviewStatus.flagged,
          PayrollPaymentRule.declarationLimitExceeded,
        ),
        (PayrollReviewStatus.conform, null),
      ]) {
        expect(
          await declare(
            _context(payments: [other(review)], settings: settings),
          ),
          rule,
          reason: review.name,
        );
      }
    });

    test('façon inconnue, preuve exigée, agent payé sans détail', () async {
      final context = _context(settings: settings);
      expect(
        await declare(context, method: 'SMS'),
        PayrollPaymentRule.approvalMethodUnknown,
      );
      expect(await declare(context, paid: {}), PayrollPaymentRule.invalid);
      expect(await declare(context, paid: {'m-2': _cash}), isNull);
      expect(
        await declare(
          _context(
            settings: const PayrollPaymentSettings(
              declarationEnabled: true,
              declarationProofRequired: true,
              approvalMethods: [PayrollChoice(code: 'PHONE', label: 'T')],
            ),
          ),
        ),
        PayrollPaymentRule.proofRequired,
      );
    });
  });

  group('avancement et dette', () {
    test('60 % puis la moitié du reste ; hors paiement : non payé', () {
      final ledger = _context(
        payments: [
          _payment('p-2', PayrollPaymentStatus.approved, [
            _line('m-1', 2000, due: 4000),
          ], at: '2026-09-03T00:00:00Z'),
          _payment('p-1', PayrollPaymentStatus.paid, [
            _line('m-1', 6000, due: 10000),
          ]),
        ],
        disbursements: [_paid('m-1', 6000, paymentId: 'p-1')],
      ).ledger;
      final first = ledger.progressOf(ledger.frozenLine(_month, 'M-1')!);
      expect(
        (first.paidInCents, first.deferredInCents, first.unpaidInCents),
        (6000, 2000, 2000),
      );
      final other = ledger.progressOf(ledger.frozenLine(_month, 'm-2')!);
      expect((other.deferredInCents, other.unpaidInCents), (0, 5000));
      expect(ledger.activeOn(_month).map((p) => p.id), ['p-2']);
    });

    test('la dette : salaires des mois verrouillés et arriérés approuvés', () {
      ManualArrear arrear(String id, ManualArrearStatus status) => ManualArrear(
        id: id,
        nature: ManualArrearNature.openingBalance,
        originMonth: '2025-06',
        currency: 'USD',
        amountPerStaffInCents: 1000,
        staffMemberIds: const ['m-1', 'm-2'],
        serverStatus: status,
        paidByStaff: const {'m-1': 400},
        clientUpdatedAt: '',
      );
      final ledger = _context(
        arrears: [
          arrear('a', ManualArrearStatus.approved),
          arrear('b', ManualArrearStatus.submitted),
        ],
        disbursements: [_paid('m-1', 6000)],
      ).ledger;
      expect(ledger.totalDueInCents('USD'), 9000 + 1600);
      expect(ledger.totalDueInCents('CDF'), 0);
    });
  });

  test('un arriéré : nature, période et motif', () async {
    final repository = _Arrears();
    when(
      () => repository.submit(any()),
    ).thenAnswer((_) async => const Right('a'));
    final useCase = SendManualArrearUseCase(
      repository,
      now: () => DateTime.utc(2026, 9, 5),
    );
    Future<PayrollPaymentRule?> send(
      String month,
      ManualArrearNature nature, {
      String? reason,
    }) async => _rule(
      await useCase(
        _context(),
        ManualArrearDraft(
          nature: nature,
          originMonth: month,
          currency: 'USD',
          amountPerStaffInCents: 1000,
          staffMemberIds: const ['m-1'],
          reason: reason,
        ),
      ),
    );
    const opening = ManualArrearNature.openingBalance;
    expect(await send('2026-08', opening), isNull);
    expect(await send('2026-10', opening), PayrollPaymentRule.invalid);
    expect(await send('2024-02', opening), PayrollPaymentRule.invalid);
    expect(
      await send('2026-08', ManualArrearNature.other),
      PayrollPaymentRule.reasonRequired,
    );
    expect(
      await send('2026-08', ManualArrearNature.other, reason: 'prime oubliée'),
      isNull,
    );
  });

  group('un arriéré déjà connu', () {
    ManualArrear known(
      ManualArrearStatus status, {
      PayrollReviewStatus? review,
    }) => ManualArrear(
      id: 'a',
      nature: ManualArrearNature.openingBalance,
      originMonth: '2025-12',
      currency: 'USD',
      amountPerStaffInCents: 1000,
      staffMemberIds: const ['m-1'],
      serverStatus: status,
      circuit: review == null
          ? PayrollCircuitKind.validation
          : PayrollCircuitKind.declaration,
      reviewStatus: review,
      clientUpdatedAt: '2026-09-01T00:00:00.123456Z',
    );

    test('soumis, il ne se réécrit plus ; retiré ou refusé, si', () async {
      final repository = _Arrears();
      when(
        () => repository.submit(any()),
      ).thenAnswer((_) async => const Right('a'));
      final useCase = SendManualArrearUseCase(
        repository,
        now: () => DateTime.utc(2026, 9, 5),
      );
      Future<PayrollPaymentRule?> resend(ManualArrearStatus status) async =>
          _rule(
            await useCase(
              _context(arrears: [known(status)]),
              const ManualArrearDraft(
                id: 'a',
                nature: ManualArrearNature.openingBalance,
                originMonth: '2025-12',
                currency: 'USD',
                amountPerStaffInCents: 1000,
                staffMemberIds: ['m-1'],
              ),
            ),
          );
      expect(
        await resend(ManualArrearStatus.submitted),
        PayrollPaymentRule.notApplicable,
      );
      expect(await resend(ManualArrearStatus.withdrawn), isNull);
      expect(await resend(ManualArrearStatus.rejected), isNull);
    });

    test('approuver dit toujours quelle version a été vue', () async {
      final repository = _Arrears();
      when(
        () => repository.recordGesture(any(), any()),
      ).thenAnswer((_) async => const Right('g'));
      final arrear = known(ManualArrearStatus.submitted);
      await RecordManualArrearGestureUseCase(repository)(
        _context(arrears: [arrear]),
        arrear,
        PayrollPaymentGestureKind.approve,
      );
      final sent =
          verify(
                () => repository.recordGesture('a', captureAny()),
              ).captured.single
              as PayrollGestureInput;
      expect(sent.expectedClientUpdatedAt, arrear.clientUpdatedAt);
    });

    test('une preuve : soumis, refusé, ou déclaré pas encore conforme', () {
      PayrollActionGate gate(
        ManualArrearStatus status, {
        PayrollReviewStatus? review,
        PayrollRights rights = _all,
      }) => AddManualArrearProofUseCase.gate(
        known(status, review: review),
        rights,
      );
      expect(gate(ManualArrearStatus.submitted), PayrollActionGate.allowed);
      expect(gate(ManualArrearStatus.rejected), PayrollActionGate.allowed);
      expect(
        gate(ManualArrearStatus.approved, review: PayrollReviewStatus.toReview),
        PayrollActionGate.allowed,
      );
      expect(
        gate(ManualArrearStatus.approved, review: PayrollReviewStatus.conform),
        PayrollActionGate.notApplicable,
      );
      expect(
        gate(ManualArrearStatus.approved),
        PayrollActionGate.notApplicable,
      );
      expect(
        gate(
          ManualArrearStatus.submitted,
          rights: const PayrollRights(canRead: true),
        ),
        PayrollActionGate.forbidden,
      );
    });
  });
}
