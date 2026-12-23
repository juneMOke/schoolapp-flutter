import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/navigation/route_exit_guard.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_correction.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_plan.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/domain/usecases/get_student_charges_usecase.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_origin.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_reason.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payment_correction_target.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/search_payment_correction_targets_use_case.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/payment_correction_target_cubit.dart';

import 'package:school_app_flutter/features/finance/cashier/domain/collect/collect_recorder.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/bloc/cashier_collect_state.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/collect/pages/cashier_collect_page.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_payer_identity.dart';
import 'package:school_app_flutter/features/finance/offline/domain/usecases/get_payer_suggestions_use_case.dart';
import 'package:school_app_flutter/features/finance/offline/domain/payment_receipt_resolver.dart';
import 'package:school_app_flutter/features/finance/presentation/bloc/finance/ticket_print_status_cubit.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../account/cashier_account_harness.dart';

class _MockYear
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class _MockPayers extends Mock implements GetPayerSuggestionsUseCase {}

class FakeRecorder implements CollectRecorder {
  final records = <CollectPlan>[];
  Either<Failure, String> answer = const Right('pay-1');

  @override
  Either<Failure, CollectCash> preview({
    required String studentId,
    required String academicYearId,
    required CollectPlan plan,
  }) => Right(CollectCash(collected: plan.toReceive));

  @override
  Future<Either<Failure, String>> record({
    required String studentId,
    required String academicYearId,
    required CollectPlan plan,
    CollectPayerInput? payer,
  }) async {
    records.add(plan);
    return answer;
  }

  final replaced = <({CollectCorrection correction, String studentId})>[];

  @override
  Future<Either<Failure, String>> replace({
    required CollectCorrection correction,
    required String studentId,
    required String academicYearId,
    required CollectPlan plan,
    CollectPayerInput? payer,
  }) async {
    replaced.add((correction: correction, studentId: studentId));
    records.add(plan);
    return answer;
  }
}

class _MockSearch extends Mock
    implements SearchPaymentCorrectionTargetsUseCase {}

class _MockCharges extends Mock
    implements GetStudentChargesByAcademicYearUseCase {}

/// Le versement à corriger : 100 \$ de scolarité, 80 sur T1 et 20 sur T2.
const origin100 = PaymentCorrectionOrigin(
  paymentId: 'p-orig',
  studentId: 's1',
  academicYearId: 'ay',
  paidAt: '2026-09-03T09:31:00.000Z',
  payerLastName: 'Banza',
  payerMiddleName: 'Wembo',
  payerFirstName: 'Sarah',
  payerPhoneNumber: '+243845983765',
  allocations: [
    PaymentCorrectionOriginAllocation(
      studentChargeId: 'c2',
      feeCode: 'TUITION',
      amountInCents: 8000,
      currency: 'USD',
    ),
    PaymentCorrectionOriginAllocation(
      studentChargeId: 'c3',
      feeCode: 'TUITION',
      amountInCents: 2000,
      currency: 'USD',
    ),
  ],
  tenders: [
    PaymentCorrectionOriginTender(amountInCents: 10000, currency: 'USD'),
  ],
);

/// Le compte de Josué une fois ce versement encaissé.
CashierAccount josuePaid100() {
  final account = josue();
  return account.withFees([
    for (final fee in account.fees)
      fee.withInstallments([
        for (final i in fee.installments)
          i.lessPaid(0).paidMore(origin100.centsByCharge[i.chargeId] ?? 0),
      ]),
  ]);
}

extension on AccountInstallment {
  AccountInstallment paidMore(int cents) => AccountInstallment(
    chargeId: chargeId,
    feeTariffId: feeTariffId,
    rank: rank,
    label: label,
    expectedCents: expectedCents,
    paidCents: paidCents + cents,
    currency: currency,
    dueAt: dueAt,
  );
}

const correcting = CollectReplacing(
  paymentId: 'p-orig',
  reason: PaymentCorrectionReason.wrongAmount,
);

class FakeReceipts implements PaymentReceiptResolver {
  PaymentReceiptReference answer = const PaymentReceiptReference();

  @override
  Future<PaymentReceiptReference> resolve(String paymentId) async => answer;
}

class _MockPrintStatus extends MockCubit<TicketPrintStatusState>
    implements TicketPrintStatusCubit {}

/// La page « Encaisser », sans routeur, sur le compte de la maquette.
class CollectHarness {
  final year = _MockYear();
  final payers = _MockPayers();
  final recorder = FakeRecorder();
  final receipts = FakeReceipts();

  final search = _MockSearch();
  Either<Failure, PaymentCorrectionOrigin> origin = const Right(origin100);

  /// Ce que la page a rendu au compte en se fermant.
  String? returned;
  final FakeAccountRepository repository = FakeAccountRepository(
    Right(josue()),
  );

  CollectHarness() {
    whenListen(
      year,
      const Stream<AcademicYearContextState>.empty(),
      initialState: const AcademicYearContextState(
        status: AcademicYearContextLoadStatus.success,
        context: AcademicYearContext(
          academicYear: AcademicYear(
            id: 'ay',
            name: '2026–2027',
            current: true,
          ),
          schoolLevelGroups: [],
        ),
      ),
    );
    when(() => payers(any(), limit: any(named: 'limit'))).thenAnswer(
      (_) async => const Right([
        LocalPayerIdentity(
          lastName: 'Banza',
          middleName: 'Wembo',
          firstName: 'Sarah',
          phoneNumber: '+243845983765',
          origin: PayerOrigin.guardian,
          paymentCount: 0,
        ),
      ]),
    );
    dispose();
    getIt.registerFactory<PaymentReceiptResolver>(() => receipts);
    getIt.registerFactory<TicketPrintStatusCubit>(_MockPrintStatus.new);
    when(
      () => search(
        query: any(named: 'query'),
        academicYearId: any(named: 'academicYearId'),
        excludeStudentId: any(named: 'excludeStudentId'),
      ),
    ).thenAnswer(
      (_) async => const Right([
        PaymentCorrectionTarget(
          studentId: 's2',
          lastName: 'Ilunga',
          surname: 'Mbuyi',
          firstName: 'Grâce',
          levelName: '2ème primaire',
        ),
      ]),
    );
    getIt.registerFactory<PaymentCorrectionTargetCubit>(
      () => PaymentCorrectionTargetCubit(search, _MockCharges()),
    );
    getIt.registerFactory<CashierCollectCubit>(
      () => CashierCollectCubit(
        repository,
        payers,
        recorder,
        loadOrigin: (_) async => origin,
        schoolToday: () => DateTime(2026, 9, 5),
        now: () => DateTime(2026, 9, 5, 10),
      ),
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    required Size window,
    double textScale = 1,
    CollectPreset preset = const CollectLate(),
    bool animations = false,
  }) async {
    await tester.binding.setSurfaceSize(window);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Widget wrap(Widget child) => MediaQuery(
      data: MediaQueryData(
        size: window,
        disableAnimations: !animations,
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: BlocProvider<AcademicYearContextBloc>.value(
          value: year,
          child: child,
        ),
      ),
    );
    // Le compte dessous, l'encaissement poussé dessus : il rend l'id écrit.
    final router = GoRouter(
      initialLocation: '/compte',
      routes: [
        GoRoute(
          path: '/compte',
          builder: (_, _) => wrap(const Text('compte')),
          routes: [
            GoRoute(
              path: 'encaisser',
              onExit: RouteExitGuard.onExit,
              builder: (_, _) => wrap(
                TightTextTheme(
                  child: CashierCollectPage(studentId: 's1', preset: preset),
                ),
              ),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        routerConfig: router,
        // Les popins s'ouvrent au-dessus de la page : même média qu'elle.
        builder: (_, child) => MediaQuery(
          data: MediaQueryData(
            size: window,
            disableAnimations: !animations,
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
      ),
    );
    unawaited(
      router.push<String>('/compte/encaisser').then((id) => returned = id),
    );
    await tester.pumpAndSettle();
  }

  void dispose() {
    if (getIt.isRegistered<PaymentReceiptResolver>()) {
      getIt.unregister<PaymentReceiptResolver>();
    }
    if (getIt.isRegistered<TicketPrintStatusCubit>()) {
      getIt.unregister<TicketPrintStatusCubit>();
    }
    if (getIt.isRegistered<PaymentCorrectionTargetCubit>()) {
      getIt.unregister<PaymentCorrectionTargetCubit>();
    }
    if (getIt.isRegistered<CashierCollectCubit>()) {
      getIt.unregister<CashierCollectCubit>();
    }
  }
}
