import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_dashboard.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_reports_repository.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/cash_reports_cubit.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_refusal.dart';
import 'package:school_app_flutter/features/treasury/domain/repositories/treasury_dashboard_repository.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_evolution_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/bloc/treasury_overview_cubit.dart';
import 'package:school_app_flutter/features/treasury/presentation/helpers/treasury_format.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/treasury_currency.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/dashboard_screen.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/register_balance_chart.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/dashboard/treasury_balance_line.dart';

import '../../../../test_helpers/reference_formats.dart';
import '../../treasury_fixtures.dart';

class _MockRepository extends Mock implements TreasuryDashboardRepository {}

class _MockReports extends Mock implements TreasuryReportsRepository {}

Future<_MockRepository> _pump(
  WidgetTester tester, {
  TreasuryOverview? overview,
  ValueChanged<String?>? onOpenClosing,
  bool withCdf = false,
  bool online = true,
  bool reportsTab = false,
  _MockReports? reportsRepository,
}) async {
  final repo = _MockRepository();
  final reports = reportsRepository ?? _MockReports();
  when(() => reports.list(any(), any())).thenAnswer(
    (_) async => Right(
      CashReportPage(
        items: [
          cashReport(),
          cashReport(
            id: 'RJ-20261021',
            status: CashReportStatus.finalReport,
            title: 'Mercredi 21 octobre 2026',
          ),
        ],
        number: 0,
        totalPages: 1,
      ),
    ),
  );
  when(
    () => repo.overview(),
  ).thenAnswer((_) async => Right(overview ?? treasuryOverview()));
  when(
    () => repo.evolution(
      any(),
      from: any(named: 'from'),
      to: any(named: 'to'),
    ),
  ).thenAnswer((_) async => Right(treasuryEvolution(withCdf: withCdf)));
  await tester.pumpWidget(
    treasuryHost(
      BlocProvider(
        create: (_) => TreasuryOverviewCubit(repo)..load(),
        child: TreasuryDashboardScreen(
          onOpenClosing: onOpenClosing ?? (_) {},
          online: online,
          evolutionCubit: (today) => TreasuryEvolutionCubit(repo, today: today),
          reportsCubit: (today) => CashReportsCubit(reports, today: today),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  if (reportsTab) {
    final tab = find.textContaining('Rapports').last;
    await tester.ensureVisible(tab);
    await tester.tap(tab);
    await tester.pumpAndSettle();
  }
  return repo;
}

void main() {
  setUpAll(() {
    registerFallbackValue(EvolutionPeriod.month);
    registerFallbackValue(CashReportKind.daily);
  });

  testAtReferenceFormats('deux caisses et leur évolution', (tester, _) async {
    await _pump(tester, onOpenClosing: (_) {}, withCdf: true);
    expect(find.text('Combien avons-nous en caisse ?'), findsOneWidget);
    expect(find.textContaining('2026-2027'), findsOneWidget);
  });

  testWidgets('chaque caisse dans sa devise, montants exacts', (tester) async {
    setTestWindow(tester, const Size(1280, 1600));
    await _pump(tester);
    expect(
      find.text(TreasuryFormat.money(481900, TreasuryCurrency.usd)),
      findsOneWidget,
    );
    expect(
      find.text(TreasuryFormat.money(344500000, TreasuryCurrency.cdf)),
      findsOneWidget,
    );
    expect(find.textContaining('à clôturer'), findsOneWidget);
    expect(find.textContaining('clôturée à 17:45'), findsOneWidget);
  });

  testWidgets('le bandeau dit la granularité retenue par le serveur', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1600));
    await _pump(tester);
    expect(find.textContaining('19 jours de caisse'), findsOneWidget);
    expect(
      find.textContaining('affichage semaine par semaine'),
      findsOneWidget,
    );
    expect(find.textContaining('▼ -8 %'), findsOneWidget);
  });

  testWidgets('poste : les deux courbes côte à côte ; tablette : l une sous '
      'l autre', (tester) async {
    setTestWindow(tester, const Size(1440, 1600));
    await _pump(tester, withCdf: true);
    var charts = find.byType(RegisterBalanceChart);
    expect(charts, findsNWidgets(2));
    expect(
      tester.getTopLeft(charts.first).dy,
      tester.getTopLeft(charts.last).dy,
    );

    setTestWindow(tester, const Size(800, 2400));
    await tester.pumpAndSettle();
    charts = find.byType(RegisterBalanceChart);
    expect(
      tester.getTopLeft(charts.last).dy,
      greaterThan(tester.getBottomLeft(charts.first).dy),
    );
  });

  testWidgets('la hauteur de la courbe suit aussi la hauteur de l écran', (
    tester,
  ) async {
    Future<double> chartHeight(Size window) async {
      setTestWindow(tester, window);
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(TreasuryBalanceLine).first).height;
    }

    await _pump(tester);
    expect(await chartHeight(const Size(1280, 800)), 208);
    expect(await chartHeight(const Size(360, 740)), 162);
    // Téléphone en paysage : large, mais bas.
    expect(await chartHeight(const Size(740, 360)), 160);
  });

  testWidgets('au téléphone hors ligne, le nom de la caisse se coupe sans '
      'rapetisser', (tester) async {
    setTestWindow(tester, const Size(360, 740));
    await _pump(tester, online: false);
    final label = find.text('Caisse USD · provisoire');
    expect(label, findsOneWidget);
    expect(
      find.ancestor(of: label, matching: find.byType(FittedBox)),
      findsNothing,
    );
  });

  testWidgets('une tuile de caisse ouvre la clôture sur elle ; la journée, '
      'sans caisse ; les rapports provisoires, leur onglet', (tester) async {
    setTestWindow(tester, const Size(1280, 1600));
    final opened = <String?>[];
    await _pump(tester, onOpenClosing: opened.add);
    await tester.tap(find.text('Caisse USD').first);
    await tester.tap(find.text('1 / 2'));
    expect(opened, [usdRegister.id, null]);
    expect(find.text('Évolution des caisses'), findsOneWidget);
    await tester.tap(find.text('Rapports provisoires'));
    await tester.pumpAndSettle();
    expect(find.text('Évolution des caisses'), findsNothing);
    expect(find.text('Journaliers'), findsOneWidget);
  });

  testWidgets('changer d onglet ne redemande rien', (tester) async {
    setTestWindow(tester, const Size(1280, 1600));
    final repo = await _pump(tester, reportsTab: true);
    await tester.tap(find.text("Vue d'ensemble"));
    await tester.pumpAndSettle();
    verify(
      () => repo.evolution(
        any(),
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).called(1);
  });

  testWidgets('hors ligne : la liste se lit, rien ne s ouvre', (tester) async {
    setTestWindow(tester, const Size(1280, 2400));
    await _pump(tester, online: false, reportsTab: true);
    expect(find.textContaining('ils attendent le réseau'), findsOneWidget);
    expect(find.text('Mercredi 21 octobre 2026'), findsOneWidget);
    await tester.tap(find.text('Mercredi 21 octobre 2026'));
    await tester.pumpAndSettle();
    expect(find.byType(Dialog), findsNothing);
  });

  testAtReferenceFormats('les rapports, à tous les formats', (tester, _) async {
    await _pump(tester, reportsTab: true);
    expect(find.text('Mercredi 21 octobre 2026'), findsOneWidget);
  });

  testWidgets('entre 600 et 760 reçus, sans « Période couverte »', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 2400));
    await _pump(tester, reportsTab: true);
    expect(find.text('PÉRIODE COUVERTE'), findsOneWidget);
    setTestWindow(tester, const Size(720, 2400));
    await tester.pumpAndSettle();
    expect(find.text('PÉRIODE COUVERTE'), findsNothing);
    expect(find.text('CONSULTER'), findsOneWidget);
  });

  testWidgets('aucune caisse : l état vide, sans courbe', (tester) async {
    setTestWindow(tester, const Size(1280, 1600));
    await _pump(tester, overview: treasuryOverview(registers: const []));
    expect(find.text('Aucune caisse'), findsOneWidget);
    expect(find.text('Évolution des caisses'), findsNothing);
  });

  group('TreasuryEvolutionCubit', () {
    test(
      'une période libre dont la fin précède le début : aucun appel',
      () async {
        final repo = _MockRepository();
        when(
          () => repo.evolution(
            any(),
            from: any(named: 'from'),
            to: any(named: 'to'),
          ),
        ).thenAnswer((_) async => Right(treasuryEvolution()));
        final cubit = TreasuryEvolutionCubit(repo, today: demoDay);
        addTearDown(cubit.close);
        await cubit.periodChanged(EvolutionPeriod.custom);
        clearInteractions(repo);
        await cubit.customRangeChanged(
          DateTime(2026, 10, 20),
          DateTime(2026, 10, 1),
        );
        expect(cubit.state.rangeError, isTrue);
        verifyNever(
          () => repo.evolution(
            any(),
            from: any(named: 'from'),
            to: any(named: 'to'),
          ),
        );
      },
    );

    test('ce mois par défaut, 30 derniers jours pour la période libre', () {
      final cubit = TreasuryEvolutionCubit(_MockRepository(), today: demoDay);
      addTearDown(cubit.close);
      expect(cubit.state.period, EvolutionPeriod.month);
      expect(cubit.state.customFrom, DateTime(2026, 9, 23));
      expect(cubit.state.customTo, demoDay);
    });
  });

  testWidgets('les tranches à venir gardent leur place sur l axe', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 1600));
    await _pump(tester);
    // Cinq semaines au mois, la dernière à venir : son libellé reste.
    expect(find.text('S5'), findsOneWidget);
  });

  test(
    'INVALID_RANGE sur une période libre : recalage sur le jour du serveur',
    () async {
      final repo = _MockRepository();
      final ahead = DateTime(2026, 10, 25);
      when(
        () => repo.evolution(
          any(),
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((invocation) async {
        final to = invocation.namedArguments[#to] as DateTime?;
        if (to == ahead) {
          return const Left(
            TreasuryRefusalFailure(
              TreasuryRefusal.invalidRange,
              details: {'businessDate': '2026-10-22'},
            ),
          );
        }
        return Right(treasuryEvolution());
      });
      final cubit = TreasuryEvolutionCubit(repo, today: ahead);
      addTearDown(cubit.close);
      await cubit.periodChanged(EvolutionPeriod.custom);
      expect(cubit.state.customTo, demoDay);
      expect(cubit.state.status, TreasuryEvolutionStatus.ready);
    },
  );

  testWidgets('les rapports : statut, référence, devises', (tester) async {
    setTestWindow(tester, const Size(1280, 2400));
    await _pump(tester, reportsTab: true);
    expect(find.text('Rapports de caisse'), findsWidgets);
    expect(find.text('Provisoire · non clôturé'), findsOneWidget);
    expect(find.text('Définitif'), findsOneWidget);
    expect(find.text('RJ-20261022 · USD · CDF'), findsOneWidget);
  });

  testWidgets('F5 garde les rapports « Période » générés pendant la session', (
    tester,
  ) async {
    setTestWindow(tester, const Size(1280, 2400));
    final reports = _MockReports();
    when(() => reports.period(any(), any())).thenAnswer(
      (_) async => Right(
        cashReport(id: 'RP-20261009-1022', kind: CashReportKind.period),
      ),
    );
    final repo = await _pump(
      tester,
      reportsRepository: reports,
      reportsTab: true,
    );
    Future<void> openPeriod() async {
      // Celui des rapports : l'évolution est dans l'autre onglet.
      await tester.tap(find.text('Période').last);
      await tester.pumpAndSettle();
    }

    await openPeriod();
    await tester.tap(find.text('Générer le rapport'));
    await tester.pumpAndSettle();
    expect(find.text('RP-20261009-1022 · USD · CDF'), findsOneWidget);

    // F5 : le tableau de bord se relit, les chiffres restent à l'écran.
    final reload = Completer<Either<Failure, TreasuryOverview>>();
    when(() => repo.overview()).thenAnswer((_) => reload.future);
    final loading = BlocProvider.of<TreasuryOverviewCubit>(
      tester.element(find.byType(TreasuryDashboardScreen)),
    ).load();
    await tester.pump();
    expect(find.text('RP-20261009-1022 · USD · CDF'), findsOneWidget);
    reload.complete(Right(treasuryOverview()));
    await loading;
    await tester.pumpAndSettle();
    expect(find.text('RP-20261009-1022 · USD · CDF'), findsOneWidget);
    // L'évolution s'est relue avec la page.
    verify(
      () => repo.evolution(
        any(),
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).called(2);
  });

  group('CashReportsCubit', () {
    test(
      '« Période » : le rapport généré s ajoute en tête, sans doublon',
      () async {
        final reports = _MockReports();
        final period = cashReport(
          id: 'RP-20261009-1022',
          kind: CashReportKind.period,
        );
        when(
          () => reports.period(any(), any()),
        ).thenAnswer((_) async => Right(period));
        final cubit = CashReportsCubit(reports, today: demoDay);
        addTearDown(cubit.close);
        await cubit.kindChanged(CashReportKind.period);
        await cubit.generatePeriod();
        await cubit.generatePeriod();
        expect(cubit.state.periodReports, [period]);
        verifyNever(() => reports.list(any(), any()));
      },
    );

    test('366 jours bornes comprises passent ; 367, non', () async {
      final reports = _MockReports();
      final cubit = CashReportsCubit(reports, today: demoDay);
      addTearDown(cubit.close);
      cubit.rangeChanged(DateTime(2025, 10, 22), DateTime(2026, 10, 22));
      expect(cubit.state.rangeTooLong, isFalse);
      cubit.rangeChanged(DateTime(2025, 10, 21), DateTime(2026, 10, 22));
      expect(cubit.state.rangeTooLong, isTrue);
      expect(await cubit.generatePeriod(), isNull);
      verifyNever(() => reports.period(any(), any()));
    });

    test('une fin avant le début ne génère rien', () async {
      final reports = _MockReports();
      final cubit = CashReportsCubit(reports, today: demoDay);
      addTearDown(cubit.close);
      cubit.rangeChanged(DateTime(2026, 10, 20), DateTime(2026, 10, 1));
      expect(await cubit.generatePeriod(), isNull);
      verifyNever(() => reports.period(any(), any()));
    });
  });

  test('« Réessayer » redemande la page qui a échoué', () async {
    final reports = _MockReports();
    when(() => reports.list(any(), 0)).thenAnswer(
      (_) async => Right(
        CashReportPage(items: [cashReport()], number: 0, totalPages: 2),
      ),
    );
    when(
      () => reports.list(any(), 1),
    ).thenAnswer((_) async => const Left(NetworkFailure()));
    final cubit = CashReportsCubit(reports, today: demoDay);
    addTearDown(cubit.close);
    await cubit.load();
    await cubit.load(1);
    expect(cubit.state.status, CashReportsStatus.failure);
    expect(cubit.state.requestedPage, 1);
  });
}
