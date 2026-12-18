import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year.dart';
import 'package:school_app_flutter/features/academic_year/domain/entities/academic_year_context.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/entities/cashier_student.dart';
import 'package:school_app_flutter/features/finance/cashier/domain/repositories/cashier_repository.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/bloc/cashier_search_cubit.dart';
import 'package:school_app_flutter/features/finance/cashier/presentation/pages/cashier_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class _MockYear
    extends MockBloc<AcademicYearContextEvent, AcademicYearContextState>
    implements AcademicYearContextBloc {}

class FakeCashierRepository implements CashierRepository {
  Either<Failure, CashierSnapshot> answer;
  int loads = 0;

  FakeCashierRepository(this.answer);

  @override
  Future<Either<Failure, CashierSnapshot>> load(
    String academicYearId, {
    required DateTime schoolToday,
  }) async {
    loads++;
    return answer;
  }
}

const _last = ['Banza', 'Ilunga', 'Kalonji', 'Kapinga', 'Kasenda', 'Kayembe'];
const _middle = ['Kasongo', 'Lwanga', 'Ntumba', 'Wembo', 'Kalala', 'Nsimba'];
const _first = [
  'Josué',
  'Grâce',
  'Emmanuel',
  'Éric',
  'Michel',
  'Patrick',
  'Sarah',
];

/// Les élèves de la maquette : 40 en 1ère primaire, quelques autres classes
/// et une maternelle ; dollars et francs, un élève soldé.
List<CashierStudent> demoStudents() {
  CashierStudent one(
    int i,
    String level,
    String levelName,
    int order, {
    String cycle = 'primaire',
    String cycleName = 'Primaire',
  }) {
    final paidUsd = (i * 20) % 300;
    final paidCdf = i.isEven ? 85000 : 29000;
    return CashierStudent(
      studentId: 's$level$i',
      enrollmentId: 'e$level$i',
      lastName: _last[i % _last.length],
      surname: _middle[(i ~/ 2) % _middle.length],
      firstName: _first[i % _first.length],
      matricule: 'GO-26-${(100 + i).toString().padLeft(4, '0')}',
      levelId: level,
      levelName: levelName,
      levelOrder: order,
      cycleId: cycle,
      cycleName: cycleName,
      cycleCode: cycle.toUpperCase(),
      cycleOrder: cycle == 'primaire' ? 2 : 1,
      suspended: false,
      paid: MoneyBag.of([
        if (paidUsd > 0) Money(paidUsd * 100, 'USD'),
        Money(paidCdf * 100, 'CDF'),
      ]),
      remaining: i == 3
          ? MoneyBag.empty
          : MoneyBag.of([
              Money((300 - paidUsd) * 100, 'USD'),
              Money((85000 - paidCdf) * 100, 'CDF'),
            ]),
    );
  }

  return [
    for (var i = 0; i < 40; i++) one(i, 'p1', '1ère primaire', 1),
    for (var i = 0; i < 12; i++) one(i + 40, 'p2', '2ème primaire', 2),
    for (var i = 0; i < 8; i++)
      one(
        i + 60,
        'm1',
        '1ère maternelle',
        1,
        cycle: 'maternelle',
        cycleName: 'Maternelle',
      ),
  ];
}

CashierSnapshot demoSnapshot() => CashierSnapshot(
  students: demoStudents(),
  receiptsToday: 61,
  collectedToday: MoneyBag.of([
    const Money(422600, 'USD'),
    const Money(867500000, 'CDF'),
  ]),
);

/// La page entière, sans routeur ; la tablette répond par [repository].
class CashierHarness {
  final year = _MockYear();
  final FakeCashierRepository repository;

  CashierHarness({Either<Failure, CashierSnapshot>? answer})
    : repository = FakeCashierRepository(answer ?? Right(demoSnapshot())) {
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
    if (getIt.isRegistered<CashierSearchCubit>()) {
      getIt.unregister<CashierSearchCubit>();
    }
    getIt.registerFactory<CashierSearchCubit>(
      () => CashierSearchCubit(
        repository,
        schoolToday: () => DateTime(2026, 9, 5),
      ),
    );
  }

  Future<void> pump(
    WidgetTester tester, {
    required Size window,
    double textScale = 1,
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
            disableAnimations: true,
            textScaler: TextScaler.linear(textScale),
          ),
          child: Scaffold(
            body: BlocProvider<AcademicYearContextBloc>.value(
              value: year,
              child: const CashierPage(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void dispose() {
    if (getIt.isRegistered<CashierSearchCubit>()) {
      getIt.unregister<CashierSearchCubit>();
    }
  }
}
