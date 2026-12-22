import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academic_year/presentation/bloc/academic_year_context_bloc.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';

import '../../../../test_helpers/reference_formats.dart';
import 'fin_dash_harness.dart';

void main() {
  setUpAll(() {
    registerFallbackValue(const AcademicYearContextRequested());
  });

  testWidgets('la page demande l année, puis lit l année scolaire', (
    tester,
  ) async {
    final h = FinDashHarness();
    addTearDown(h.dispose);
    setTestWindow(tester, const Size(1280, 800));
    await tester.pumpWidget(h.app());
    await tester.pump();

    verify(
      () => h.years.add(any(that: isA<AcademicYearContextRequested>())),
    ).called(1);
    expect(h.repository.dashboardCalls, isEmpty);

    h.answerYear();
    await tester.pumpAndSettle();
    expect(h.repository.dashboardCalls.single.$1, 'y1');
    expect(h.repository.dashboardCalls.single.$2, FinDashWindow.schoolYear);
    expect(find.text('Argent encaissé'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la tuile mobile money ouvre le journal method=MOBILE_MONEY', (
    tester,
  ) async {
    final h = FinDashHarness();
    addTearDown(h.dispose);
    setTestWindow(tester, const Size(1280, 800));
    await tester.pumpWidget(h.app());
    await tester.pump();
    h.answerYear();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mobile money').first);
    await tester.pumpAndSettle();
    final call = h.repository.journalCalls.last;
    expect(call.$2.toQuery()['method'], 'MOBILE_MONEY');
    expect(tester.takeException(), isNull);
  });

  testWidgets('une lecture en échec ne montre jamais zéro', (tester) async {
    final h = FinDashHarness();
    addTearDown(h.dispose);
    h.repository.dashboardAnswer = () => const Left(NetworkFailure('x'));
    setTestWindow(tester, const Size(1280, 800));
    await tester.pumpWidget(h.app());
    await tester.pump();
    h.answerYear();
    await tester.pumpAndSettle();
    expect(find.text('—'), findsWidgets);
    expect(find.textContaining(RegExp(r'^0\s')), findsNothing);
    expect(find.textContaining('non saisi'), findsNothing);
  });

  testWidgets('une relecture en échec se dit au-dessus des chiffres', (
    tester,
  ) async {
    final h = FinDashHarness();
    addTearDown(h.dispose);
    setTestWindow(tester, const Size(1280, 800));
    await tester.pumpWidget(h.app());
    await tester.pump();
    h.answerYear();
    await tester.pumpAndSettle();
    h.repository.dashboardAnswer = () => const Left(NetworkFailure('x'));
    await h.dashboard.load('y1', h.dashboard.state.window!);
    await tester.pumpAndSettle();
    expect(find.textContaining('Relecture impossible'), findsOneWidget);
  });

  testWidgets('un refus 403 dit l accès refusé sans « Réessayer »', (
    tester,
  ) async {
    final h = FinDashHarness();
    addTearDown(h.dispose);
    h.repository.dashboardAnswer = () => const Left(UnauthorizedFailure('403'));
    setTestWindow(tester, const Size(1280, 800));
    await tester.pumpWidget(h.app());
    await tester.pump();
    h.answerYear();
    await tester.pumpAndSettle();
    expect(
      find.textContaining('droits pour consulter les finances'),
      findsOneWidget,
    );
    expect(find.text('Réessayer'), findsNothing);
  });

  group('formats de référence', () {
    for (final format in [...kReferenceFormats]) {
      testWidgets('vue d ensemble sans débordement — $format', (tester) async {
        final h = FinDashHarness();
        addTearDown(h.dispose);
        applyReferenceFormat(tester, format);
        await tester.pumpWidget(h.app());
        await tester.pump();
        h.answerYear();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });

      testWidgets('journal sans débordement — $format', (tester) async {
        final h = FinDashHarness();
        addTearDown(h.dispose);
        applyReferenceFormat(tester, format);
        await tester.pumpWidget(h.app());
        await tester.pump();
        h.answerYear();
        await tester.pumpAndSettle();
        // Sur téléphone, les onglets sont sous le bandeau : on y descend.
        final tab = find.byIcon(Icons.receipt_long_outlined).first;
        await tester.ensureVisible(tab);
        await tester.pumpAndSettle();
        await tester.tap(tab);
        await tester.pumpAndSettle();
        expect(h.repository.journalCalls, isNotEmpty);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
