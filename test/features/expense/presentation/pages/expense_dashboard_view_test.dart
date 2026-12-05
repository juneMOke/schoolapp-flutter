import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/expense/data/stats/expense_stats_wire.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_period.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_dashboard.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_stats_window.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_stats_repository.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_dashboard_cubit.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_period_memory.dart';
import 'package:school_app_flutter/features/expense/presentation/pages/expense_dashboard_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../../test_helpers/reference_formats.dart';
import '../../data/stats/expense_stats_fixture.dart';

class _MockRepository extends Mock implements ExpenseStatsRepository {}

const _types = {
  't-elec': ExpenseType(
    id: 't-elec',
    code: 'ELECTRICITE',
    label: 'Électricité & eau',
    shortLabel: 'Électricité',
    icon: 'power',
    colorHex: '#D9A24E',
    softColorHex: '#FBF3E3',
    defaultCurrency: 'CDF',
    sortOrder: 0,
    active: true,
  ),
};

Map<String, dynamic> _share(String id, String code, int amount, int percent) =>
    {
      'typeId': id,
      'code': code,
      'label': code == 'DIVERS' ? 'Divers' : 'Électricité & eau',
      'amount': amount,
      'count': 1,
      'sharePercent': percent,
      'rank': 1,
    };

/// DEP-01 : 264,50 $ accordés et rien de payé — de l'engagé, pas du décaissé.
final ExpenseStatsDashboard _busy = ExpenseStatsWire.dashboard(
  expenseStatsJson(
    usd: expenseBlockJson(
      'USD',
      committed: 26450,
      pending: 8000,
      transfers: 50000,
      byType: [
        _share('t-elec', 'ELECTRICITE', 20000, 76),
        _share('t-div', 'DIVERS', 6450, 24),
      ],
      miscPercent: 24,
    ),
    cdf: expenseBlockJson(
      'CDF',
      disbursed: 1250000,
      byType: [_share('t-elec', 'ELECTRICITE', 1250000, 100)],
    ),
  ),
);

final ExpenseStatsDashboard _empty = ExpenseStatsWire.dashboard(
  expenseStatsJson(
    backlog: {
      'currencies': [
        {'currency': 'CDF', 'amount': 0, 'count': 0},
        {'currency': 'USD', 'amount': 0, 'count': 0},
      ],
      'oldest': null,
    },
  ),
);

void main() {
  late _MockRepository repository;

  setUpAll(() {
    registerFallbackValue(
      ExpenseStatsWindow.of(
        const ExpensePeriod(),
        ExpenseDateRange(from: DateTime(2026, 12), to: DateTime(2026, 12, 31)),
      ),
    );
  });

  setUp(() {
    repository = _MockRepository();
    when(
      () => repository.previousAcademicYearId(),
    ).thenAnswer((_) async => null);
    when(() => repository.localTypes()).thenAnswer((_) async => _types);
  });

  Future<void> pump(
    WidgetTester tester,
    Either<Failure, ExpenseStatsDashboard> answer,
  ) async {
    when(() => repository.dashboard(any())).thenAnswer((_) async => answer);
    final cubit = ExpenseDashboardCubit(
      repository: repository,
      memory: ExpensePeriodMemory(),
      now: () => DateTime(2026, 12, 22),
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: BlocProvider<ExpenseDashboardCubit>.value(
            value: cubit,
            child: const ExpenseDashboardView(),
          ),
        ),
      ),
    );
    await cubit.load();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testAtReferenceFormats('tient sans débordement', (tester, format) async {
    await pump(tester, Right(_busy));
    expect(find.text('Décaissé'), findsWidgets);
  });

  testAtReferenceFormats('vide : tient sans débordement', (
    tester,
    format,
  ) async {
    await pump(tester, Right(_empty));
    expect(find.text('RESTE À PAYER'), findsOneWidget);
  });

  testWidgets('DEP-01 : l\'accordé non payé est engagé, pas décaissé ; les '
      'devises ne s\'additionnent pas', (tester) async {
    setTestWindow(tester, const Size(1440, 2400));
    await pump(tester, Right(_busy));

    expect(find.text('ENGAGÉ, NON PAYÉ'), findsOneWidget);
    expect(find.textContaining('264,50'), findsWidgets);
    // Une ligne par devise, jamais un total converti.
    expect(find.textContaining('FC'), findsWidgets);
    // « Situation à » l'heure du calcul.
    expect(find.textContaining('Situation'), findsOneWidget);
    // DEP-08 : Divers au-delà de 15 %.
    expect(find.textContaining('« Divers » pèse 24 %'), findsOneWidget);
    // Hors total : en attente et dépôts en banque.
    expect(find.textContaining('En attente de décision'), findsOneWidget);
    expect(find.textContaining('Dépôts en banque'), findsOneWidget);
    // Libellé court du référentiel local, libellé serveur en repli.
    expect(find.text('Électricité'), findsWidgets);
    expect(find.text('Divers'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('une fenêtre vide garde le bandeau et propose le registre', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1440, 2400));
    await pump(tester, Right(_empty));
    expect(find.text('TOTAL'), findsOneWidget);
    expect(find.text('Ouvrir le registre'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('hors ligne : l\'erreur réseau, avec « Réessayer »', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1440, 2400));
    await pump(tester, const Left(NetworkFailure('hors ligne')));
    expect(find.text('Réessayer'), findsOneWidget);
    expect(find.text('Décaissé'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
