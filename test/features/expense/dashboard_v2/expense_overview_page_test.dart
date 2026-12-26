import 'dart:io';
import 'dart:ui' as ui;

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/domain/expense_overview_repository.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/bloc/expense_overview_cubit.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/pages/expense_overview_page.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_bar_column.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_bar_tooltip.dart';
import 'package:school_app_flutter/features/expense/dashboard_v2/presentation/widgets/evolution/expense_cumulative_chart.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_snapshot_source.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_period.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../register_v2/expense_v2_harness.dart';
import 'overview_fixtures.dart';

class _Repository extends Mock implements ExpenseOverviewRepository {}

class _Source extends Mock implements ExpenseSnapshotSource {}

const _shots = String.fromEnvironment('CAPTURES');

void main() {
  late ExpenseRegisterMemory memory;
  final boundary = GlobalKey();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(
      const ExpenseRegisterPeriod(ExpenseRegisterScope.year),
    );
    registerFallbackValue(overviewToday);
    await loadExpenseFonts();
  });

  Future<ExpenseOverviewCubit> pump(
    WidgetTester tester, {
    Size size = const Size(1148, 1900),
    double scale = 1,
    ExpenseRegisterScope scope = ExpenseRegisterScope.year,
    bool cumulative = false,
    Either<Failure, ExpenseOverview>? reply,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    memory = ExpenseRegisterMemory()
      ..period = ExpenseRegisterPeriod(scope)
      ..cumulative = cumulative;
    final repository = _Repository();
    when(
      () => repository.overview(any(), today: any(named: 'today')),
    ).thenAnswer(
      (_) async =>
          reply ??
          Right(
            overviewOf(overviewJson(daily: scope != ExpenseRegisterScope.year)),
          ),
    );
    final source = _Source();
    when(() => source.watch(any())).thenReturn(() {});
    when(
      source.read,
    ).thenAnswer((_) async => const Right(ExpenseRegisterSnapshot.empty));
    final cubit = ExpenseOverviewCubit(
      repository: repository,
      source: source,
      memory: memory,
      today: () => overviewToday,
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MaterialApp(
          key: UniqueKey(),
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: Scaffold(
            body: BlocProvider.value(
              value: cubit,
              child: const TightTextTheme(child: ExpenseOverviewScreen()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    if (_shots.isEmpty) return;
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await render.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$_shots/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
    });
  }

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  for (final MapEntry(key: name, value: size) in kExpenseFormats.entries) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('tient sur $name, texte ×$scale', (tester) async {
        for (final (scope, cumulative) in [
          (ExpenseRegisterScope.year, false),
          (ExpenseRegisterScope.year, true),
          (ExpenseRegisterScope.month, false),
        ]) {
          await pump(
            tester,
            size: size,
            scale: scale,
            scope: scope,
            cumulative: cumulative,
          );
          expect(tester.takeException(), isNull);
          // La page entière, pas seulement ce que l'écran montre d'abord.
          await tester.drag(
            find.byType(Scrollable).first,
            const Offset(0, -9000),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  testWidgets('captures', (tester) async {
    await pump(tester);
    await shoot(tester, 'tdb-annee');
    await tapOn(tester, find.text('Achats et consommables'));
    await shoot(tester, 'tdb-famille');
    await pump(tester, cumulative: true);
    await shoot(tester, 'tdb-cumul');
    await pump(tester, scope: ExpenseRegisterScope.month);
    await shoot(tester, 'tdb-mois');
    await pump(tester, size: const Size(360, 4600));
    await shoot(tester, 'tdb-tel');
    await pump(tester, size: const Size(800, 2600));
    await shoot(tester, 'tdb-800');
    await pump(tester, reply: Right(overviewOf(emptyOverviewJson())));
    await shoot(tester, 'tdb-vide');
    await pump(
      tester,
      reply: Right(overviewOf(overviewJson(todo: const [])).cached()),
    );
    await shoot(tester, 'tdb-horsligne');
  });

  testWidgets('une barre : le détail d’abord, puis ses sorties', (
    tester,
  ) async {
    await pump(tester);
    final august = find.byType(ExpenseBarColumn).first;
    await tapOn(tester, august);
    expect(find.byType(ExpenseBarTooltip), findsOneWidget);
    expect(memory.takeHandoff(), isNull);
    await shoot(tester, 'tdb-bulle');
    await tapOn(tester, august);
    final handoff = memory.takeHandoff()!;
    expect(handoff.period.range!.from, DateTime(2026, 8));
    expect(handoff.period.range!.to, DateTime(2026, 8, 31));
  });

  testWidgets('un mois à venir le dit et n’ouvre rien', (tester) async {
    await pump(tester);
    final last = find.byType(ExpenseBarColumn).at(11);
    await tapOn(tester, last);
    expect(find.text('Mois à venir'), findsOneWidget);
    await tapOn(tester, last);
    expect(memory.takeHandoff(), isNull);
  });

  testWidgets('une rubrique ouvre le Registre filtré', (tester) async {
    await pump(tester);
    await tapOn(tester, find.text('Achats et consommables'));
    await tapOn(tester, find.text('Électricité & eau'));
    final handoff = memory.takeHandoff()!;
    expect(handoff.filter.typeIds, {'elec'});
    expect(handoff.label, 'Électricité & eau');
  });

  testWidgets('la tuile « à viser » règle Validations sur ce onglet', (
    tester,
  ) async {
    await pump(tester);
    await tapOn(tester, find.text('Déclarations à viser'));
    expect(memory.visaTab, isTrue);
  });

  testWidgets('« Cumulé » n’existe que sur l’année', (tester) async {
    await pump(tester);
    await tapOn(tester, find.text('Cumulé'));
    expect(find.byType(ExpenseCumulativeChart), findsNWidgets(2));
    await pump(tester, scope: ExpenseRegisterScope.month, cumulative: true);
    expect(find.text('Cumulé'), findsNothing);
    expect(find.byType(ExpenseCumulativeChart), findsNothing);
  });

  testWidgets('sans le droit de la paie, le chiffre dit « hors salaires »', (
    tester,
  ) async {
    await pump(tester, reply: Right(overviewOf(overviewJson(salaries: false))));
    expect(find.textContaining('hors salaires'), findsOneWidget);
    expect(find.text('Salaires (personnel)'), findsNothing);
  });

  testWidgets('hors ligne, les chiffres sont datés', (tester) async {
    await pump(tester, reply: Right(overviewOf(overviewJson()).cached()));
    expect(find.textContaining('Hors ligne : chiffres calculés'), findsOne);
  });

  testWidgets('sans réseau ni photo : une erreur, et réessayer', (
    tester,
  ) async {
    await pump(tester, reply: const Left(NetworkFailure('coupure')));
    expect(find.text('Réessayer'), findsOneWidget);
  });

  testWidgets('rien à traiter : la phrase, pas un bloc vide', (tester) async {
    await pump(tester, reply: Right(overviewOf(overviewJson(todo: const []))));
    expect(find.textContaining('Rien n\'attend'), findsOneWidget);
  });
}
