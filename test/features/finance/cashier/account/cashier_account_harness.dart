import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/exchange_rate.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_account.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_account_repository.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/bloc/cashier_account_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/account/pages/cashier_account_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class _MockYear
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class FakeAccountRepository implements CashierAccountRepository {
  Either<Failure, CashierAccount> answer;
  int loads = 0;

  FakeAccountRepository(this.answer);

  @override
  Future<Either<Failure, CashierAccount>> load(String s, String y) async {
    loads++;
    return answer;
  }

  @override
  Future<List<ExchangeRate>> rates() async => [
    ExchangeRate(
      base: 'USD',
      quote: 'CDF',
      rateMicros: 2850 * ExchangeRate.scale,
      effectiveFrom: DateTime.utc(2026),
    ),
  ];
}

AccountInstallment _i(
  String id,
  int? rank,
  int expected,
  int paid,
  String currency,
  String due,
) => AccountInstallment(
  chargeId: id,
  rank: rank,
  label: id,
  expectedCents: expected,
  paidCents: paid,
  currency: currency,
  dueAt: due,
);

/// Le compte de la maquette : Banza Kasongo Josué, 1ère primaire, au samedi
/// 5 septembre 2026 ; 300 $ + 85 000 FC, deux retards (120 $).
CashierAccount josue({bool settled = false}) {
  int left(int expected) => settled ? expected : 0;
  return CashierAccount(
    student: const AccountStudent(
      studentId: 's1',
      lastName: 'Banza',
      surname: 'Kasongo',
      firstName: 'Josué',
      matricule: 'GO-26-0114',
      levelName: '1ère primaire',
      cycleCode: 'PRIMAIRE',
    ),
    guardianName: 'Banza Wembo Sarah',
    guardianPhone: '+243845983765',
    fees: [
      AccountFee(
        key: 'insc',
        name: 'Frais d’inscription',
        feeCode: 'REGISTRATION',
        currency: 'CDF',
        installments: [_i('c1', 1, 8500000, 8500000, 'CDF', '2026-08-20')],
      ),
      AccountFee(
        key: 'sco',
        name: 'Frais de scolarité',
        feeCode: 'TUITION',
        currency: 'USD',
        installments: [
          _i('c2', 1, 8000, left(8000), 'USD', '2026-09-01'),
          _i('c3', 2, 8000, left(8000), 'USD', '2027-01-15'),
          _i('c4', 3, 8000, left(8000), 'USD', '2027-04-15'),
        ],
      ),
      AccountFee(
        key: 'fourn',
        name: 'Fournitures scolaires',
        feeCode: 'SUPPLIES',
        currency: 'USD',
        installments: [_i('c5', 1, 4000, left(4000), 'USD', '2026-09-01')],
      ),
      AccountFee(
        key: 'act',
        name: 'Activités parascolaires',
        feeCode: 'ACTIVITIES',
        currency: 'USD',
        installments: [
          _i('c6', 1, 1000, 1000, 'USD', '2026-10-01'),
          _i('c7', 2, 1000, 1000, 'USD', '2027-02-01'),
        ],
      ),
    ],
    payments: [
      AccountPayment(
        id: 'p2',
        receiptNumber: 'FA-2026-0125',
        paidAt: DateTime(2026, 9, 3, 11, 31),
        amounts: MoneyBag.of(const [Money(2000, 'USD')]),
        payerName: 'Banza Wembo Sarah',
        collectedByName: 'Bofunda Alain',
        cancelled: false,
        allocations: const [
          AccountAllocation(
            feeKey: 'act',
            feeName: 'Activités parascolaires',
            settled: true,
          ),
        ],
      ),
      AccountPayment(
        id: 'p1',
        receiptNumber: 'FA-2026-0146',
        paidAt: DateTime(2026, 8, 29, 7, 52),
        amounts: MoneyBag.of(const [Money(8500000, 'CDF')]),
        payerName: 'Banza Tshiala Daniel',
        collectedByName: 'Moke Junior',
        cancelled: false,
        allocations: const [
          AccountAllocation(
            feeKey: 'insc',
            feeName: 'Frais d’inscription',
            settled: true,
          ),
        ],
      ),
    ],
  );
}

/// La page du compte, sans routeur.
class AccountHarness {
  final year = _MockYear();
  final FakeAccountRepository repository;

  AccountHarness({Either<Failure, CashierAccount>? answer})
    : repository = FakeAccountRepository(answer ?? Right(josue())) {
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
    dispose();
    getIt.registerFactory<CashierAccountCubit>(
      () => CashierAccountCubit(
        repository,
        schoolToday: () => DateTime(2026, 9, 5),
        now: () => DateTime(2026, 9, 5, 10),
      ),
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    required Size window,
    double textScale = 1,
    bool animations = false,
  }) async {
    await tester.binding.setSurfaceSize(window);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: MediaQuery(
          data: MediaQueryData(
            size: window,
            disableAnimations: !animations,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: BlocProvider<AcademicYearContextBloc>.value(
              value: year,
              child: const TightTextTheme(
                child: CashierAccountPage(studentId: 's1'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void dispose() {
    if (getIt.isRegistered<CashierAccountCubit>()) {
      getIt.unregister<CashierAccountCubit>();
    }
  }
}
