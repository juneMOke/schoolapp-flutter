import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_rhythm_wire.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/reenrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_dashboard_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_reenrollment_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/reenrollment/ins_tdb_re_look.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/reenrollment/ins_tdb_reenrollment_tab.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../dashboard_v2/enrollment_dashboard_v2_fixtures.dart';

class _Repo extends Mock implements EnrollmentDashboardRepository {}

Map<String, dynamic> _overview({bool passed = false, int? days = 10}) {
  final j = reenrollmentJson();
  j['deadlinePassed'] = passed;
  j['daysToDeadline'] = days;
  if (passed) j['counts'] = reCounts(160, 120, 0, 30, 10);
  return j;
}

class _Spy {
  var exports = 0;
  var opened = 0;
  final classes = <String?>[];
}

Future<(_Spy, _Repo, EnrollmentReenrollmentCubit)> _pump(
  WidgetTester tester, {
  required Size size,
  double textScale = 1,
  Map<String, dynamic>? overview,
  bool emptyPending = false,
  bool nothing = false,
  Failure? failure,
}) async {
  final spy = _Spy();
  final repo = _Repo();
  when(() => repo.reenrollment()).thenAnswer(
    (_) async => failure != null
        ? Left(failure)
        : nothing
        ? const Right(null)
        : Right(
            EnrollmentRhythmWire.reenrollmentFromJson(overview ?? _overview()),
          ),
  );
  when(() => repo.pendingReenrollment(any())).thenAnswer((_) async {
    final j = pendingJson();
    if (emptyPending) {
      j['content'] = [];
      j['totalElements'] = 0;
      j['totalPages'] = 0;
    }
    return Right(EnrollmentRhythmWire.pendingFromJson(j));
  });
  final cubit = EnrollmentReenrollmentCubit(repo);
  addTearDown(cubit.close);
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: MediaQuery(
        data: MediaQueryData(
          size: size,
          textScaler: TextScaler.linear(textScale),
          disableAnimations: true,
        ),
        child: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: BlocProvider.value(
              value: cubit,
              child: LayoutBuilder(
                builder: (context, c) => InsTdbReenrollmentTab(
                  compact: c.maxWidth < 760,
                  currentYearName: '2026-2027',
                  onExport: () => spy.exports++,
                  onOpenModule: () => spy.opened++,
                  // La page écrit l'adresse, puis règle le cubit.
                  onClass: (id) {
                    spy.classes.add(id);
                    cubit.selectClass(id);
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.runAsync(() => cubit.load());
  await tester.pumpAndSettle();
  return (spy, repo, cubit);
}

void main() {
  setUpAll(
    () => registerFallbackValue(
      const PendingReenrollmentQuery(deadlinePassed: false),
    ),
  );

  const formats = [
    Size(360, 740),
    Size(740, 360),
    Size(600, 960),
    Size(800, 1280),
    Size(960, 600),
    Size(1280, 800),
    Size(1440, 900),
    Size(1920, 1080),
  ];

  group('formats', () {
    for (final size in formats) {
      for (final scale in const [1.0, 1.3]) {
        testWidgets('${size.width.toInt()}×${size.height.toInt()} ×$scale', (
          tester,
        ) async {
          await _pump(tester, size: size, textScale: scale);
          expect(tester.takeException(), isNull);
          expect(find.text('Taux de réinscription'), findsOneWidget);
          expect(find.text('À relancer'), findsOneWidget);
        });
      }
    }
  });

  test('couleur du taux : vert dès 80, rouge sous 60', () {
    expect(insTdbReRateColor(80), AppColors.vertSavane);
    expect(insTdbReRateColor(79), AppColors.insOcre);
    expect(insTdbReRateColor(60), AppColors.insOcre);
    expect(insTdbReRateColor(59), AppColors.error);
  });

  testWidgets('compte à rebours, situations, lignes par classe', (
    tester,
  ) async {
    await _pump(tester, size: const Size(1440, 900));
    expect(find.text('J – 10'), findsOneWidget);
    expect(find.text('Pas encore réinscrits'), findsOneWidget);
    expect(find.text('70/90 · 15 à relancer · 5 ajournés'), findsOneWidget);
    expect(find.text('KASONGO MWAMBA Ruth'), findsOneWidget);
    expect(
      find.text('1ère primaire en 2025-2026 → 2ème primaire'),
      findsOneWidget,
    );
  });

  testWidgets('échéance passée : Passage effectué, Non réinscrits', (
    tester,
  ) async {
    final (_, repo, _) = await _pump(
      tester,
      size: const Size(1440, 900),
      overview: _overview(passed: true, days: null),
    );
    expect(find.text('Passage effectué'), findsOneWidget);
    expect(find.text('Non réinscrits'), findsOneWidget);
    final query =
        verify(() => repo.pendingReenrollment(captureAny())).captured.last
            as PendingReenrollmentQuery;
    expect(query.toQuery()['status'], 'NOT_REENROLLED');
  });

  testWidgets('le jour J : « Aujourd’hui »', (tester) async {
    await _pump(
      tester,
      size: const Size(1440, 900),
      overview: _overview(days: 0),
    );
    expect(find.text('Aujourd’hui'), findsOneWidget);
  });

  testWidgets('toucher une classe filtre, la retoucher retire (I9)', (
    tester,
  ) async {
    final (spy, repo, cubit) = await _pump(tester, size: const Size(1440, 900));
    final line = find.textContaining('1ère primaire', findRichText: true);
    await tester.ensureVisible(line.first);
    await tester.tap(line.first);
    await tester.pumpAndSettle();
    expect(cubit.state.classFilter, 'k-1a-25');
    expect(find.textContaining('· 1ère A'), findsOneWidget);
    await tester.ensureVisible(line.first);
    await tester.tap(line.first);
    await tester.pumpAndSettle();
    expect(spy.classes, ['k-1a-25', null]);
    expect(cubit.state.classFilter, isNull);
    final queries = verify(
      () => repo.pendingReenrollment(captureAny()),
    ).captured.cast<PendingReenrollmentQuery>();
    expect(queries.map((q) => q.previousClassroomId), [null, 'k-1a-25', null]);
    expect(queries.every((q) => q.size == 10), isTrue);
  });

  testWidgets('Excel et Ouvrir la Réinscription', (tester) async {
    final (spy, _, _) = await _pump(tester, size: const Size(1440, 900));
    await tester.ensureVisible(find.text('Ouvrir la Réinscription'));
    await tester.tap(find.text('Ouvrir la Réinscription'));
    await tester.tap(find.text('Excel'));
    expect(spy.opened, 1);
    expect(spy.exports, 1);
  });

  testWidgets('liste vide : « Aucun élève à relancer. »', (tester) async {
    await _pump(tester, size: const Size(1440, 900), emptyPending: true);
    expect(find.text('Aucun élève à relancer.'), findsOneWidget);
  });

  testWidgets('erreur : Réessayer', (tester) async {
    await _pump(
      tester,
      size: const Size(1440, 900),
      failure: const NetworkFailure(),
    );
    expect(find.text('Réessayer'), findsWidgets);
  });

  testWidgets('pas d’année précédente : « Aucune réinscription à suivre »', (
    tester,
  ) async {
    await _pump(tester, size: const Size(1440, 900), nothing: true);
    expect(find.text('Aucune réinscription à suivre'), findsOneWidget);
  });

  test('une page devenue hors bornes relit la dernière page', () async {
    final repo = _Repo();
    when(() => repo.reenrollment()).thenAnswer(
      (_) async =>
          Right(EnrollmentRhythmWire.reenrollmentFromJson(_overview())),
    );
    when(() => repo.pendingReenrollment(any())).thenAnswer((i) async {
      final q = i.positionalArguments.first as PendingReenrollmentQuery;
      final j = pendingJson();
      j['totalPages'] = 6;
      j['totalElements'] = 60;
      if (q.page > 5) j['content'] = [];
      j['page'] = q.page;
      return Right(EnrollmentRhythmWire.pendingFromJson(j));
    });
    final cubit = EnrollmentReenrollmentCubit(repo);
    addTearDown(cubit.close);
    await cubit.load();
    await cubit.goToPage(6);
    expect(cubit.state.pendingQuery!.page, 5);
    expect(cubit.state.pending!.rows, isNotEmpty);
  });

  test('deux lectures simultanées : un seul appel', () async {
    final repo = _Repo();
    when(() => repo.reenrollment()).thenAnswer(
      (_) async =>
          Right(EnrollmentRhythmWire.reenrollmentFromJson(_overview())),
    );
    when(() => repo.pendingReenrollment(any())).thenAnswer(
      (_) async => Right(EnrollmentRhythmWire.pendingFromJson(pendingJson())),
    );
    final cubit = EnrollmentReenrollmentCubit(repo);
    addTearDown(cubit.close);
    await Future.wait([cubit.load(), cubit.load()]);
    verify(() => repo.reenrollment()).called(1);
  });
}
