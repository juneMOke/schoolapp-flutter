import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_rhythm_wire.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/domain/repositories/enrollment_dashboard_repository.dart';
import 'package:school_app_flutter/features/enrollment/presentation/bloc/dashboard_v2/enrollment_rhythm_cubit.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_rhythm_labels.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_filter.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/rhythm/ins_tdb_rhythm_panel.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

import '../../dashboard_v2/enrollment_dashboard_v2_fixtures.dart';

class _Repo extends Mock implements EnrollmentDashboardRepository {}

class _Fixed extends EnrollmentRhythmCubit {
  _Fixed(EnrollmentRhythmState state) : super(_Repo()) {
    emit(state);
  }
}

EnrollmentRhythm _rhythm([void Function(Map<String, dynamic>)? edit]) {
  final json = rhythmWeekJson();
  edit?.call(json);
  return EnrollmentRhythmWire.rhythmFromJson(json);
}

class _Spy {
  final periods = <RhythmPeriod>[];
  final seen = <EnrollmentRhythm>[];
  var retries = 0;
}

Future<_Spy> _pump(
  WidgetTester tester, {
  required Size size,
  double textScale = 1,
  EnrollmentRhythmState? state,
}) async {
  final spy = _Spy();
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final cubit = _Fixed(
    state ??
        EnrollmentRhythmState(
          period: const RhythmPeriod(RhythmPeriodKind.week),
          rhythm: _rhythm(),
        ),
  );
  addTearDown(cubit.close);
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
            child: BlocProvider<EnrollmentRhythmCubit>.value(
              value: cubit,
              child: LayoutBuilder(
                builder: (context, c) => InsTdbRhythmPanel(
                  compact: c.maxWidth < 760,
                  onPeriod: spy.periods.add,
                  onSeeAll: spy.seen.add,
                  onRetry: () => spy.retries++,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return spy;
}

void main() {
  final l10n = AppLocalizationsFr();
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

  group('libellés', () {
    test('sous-titre jour par jour, aujourd’hui en relief', () {
      expect(
        InsTdbRhythmLabels.subtitle(_rhythm(), l10n),
        'Jour par jour, du 31/08/2026 au 05/09/2026 · aujourd’hui en relief',
      );
    });

    test('heure par heure : jour de la semaine et date longue', () {
      final r = _rhythm((j) {
        j['granularity'] = 'HOUR';
        j['from'] = '2026-09-05';
        j['to'] = '2026-09-05';
      });
      expect(
        InsTdbRhythmLabels.subtitle(r, l10n),
        'Heure par heure, samedi 5 septembre 2026',
      );
    });

    test('tranche d’une semaine : « lun 31 »', () {
      final r = _rhythm();
      expect(InsTdbRhythmLabels.slot(r.buckets.first, r, l10n), 'lun 31');
    });

    test('dernière inscription : date en semaine, heure en journée', () {
      final week = _rhythm();
      expect(InsTdbRhythmLabels.when(week.latest.first, week, l10n), '05/09');
      final day = _rhythm((j) => j['granularity'] = 'HOUR');
      // 13:40 UTC = 14h40 à l’heure de l’école.
      expect(InsTdbRhythmLabels.when(day.latest.first, day, l10n), '14h40');
    });
  });

  group('formats', () {
    for (final size in formats) {
      for (final scale in const [1.0, 1.3]) {
        testWidgets('${size.width.toInt()}×${size.height.toInt()} ×$scale', (
          tester,
        ) async {
          await _pump(tester, size: size, textScale: scale);
          expect(tester.takeException(), isNull);
          expect(find.text('Rythme des inscriptions'), findsOneWidget);
          final menu = size.width - 32 < 760;
          expect(
            find.byType(EteeloSelectInput<RhythmPeriodKind>),
            menu ? findsOneWidget : findsNothing,
          );
        });
      }
    }
  });

  testWidgets('choisir une période la remonte', (tester) async {
    final spy = await _pump(tester, size: const Size(1440, 900));
    await tester.tap(find.text('Ce mois'));
    expect(spy.periods.single.kind, RhythmPeriodKind.month);
  });

  testWidgets('Période précise propose les bornes affichées', (tester) async {
    final spy = await _pump(tester, size: const Size(1440, 900));
    await tester.tap(find.text('Période précise'));
    expect(
      spy.periods.single,
      const RhythmPeriod.custom(from: '2026-08-31', to: '2026-09-05'),
    );
  });

  testWidgets('Période précise ouvre les champs Du / Au', (tester) async {
    await _pump(
      tester,
      size: const Size(1440, 900),
      state: EnrollmentRhythmState(
        period: const RhythmPeriod.custom(from: '2026-08-31', to: '2026-09-05'),
        rhythm: _rhythm(),
      ),
    );
    expect(find.text('31/08/2026'), findsWidgets);
  });

  testWidgets('chiffres, dernières inscriptions, lien vers la liste', (
    tester,
  ) async {
    final spy = await _pump(tester, size: const Size(1440, 900));
    expect(find.text('Inscrits'), findsOneWidget);
    expect(find.text('57'), findsNWidgets(2));
    expect(find.text('MBUYI KABEYA Grâce'), findsOneWidget);
    expect(find.text('1ère primaire · Nouvel élève'), findsOneWidget);
    expect(find.text('Ancien élève'), findsOneWidget);
    final link = find.text('Voir les 57 inscriptions de la période');
    await tester.ensureVisible(link);
    await tester.tap(link);
    final window = spy.seen.single.studentsQuery;
    expect(window['period'], 'custom');
    final filter = InsTdbStudentFilter(window: window);
    expect(InsTdbStudentFilter.fromParams(filter.toParams()), filter);
  });

  testWidgets('période vide : phrase et liste vide, pas de lien', (
    tester,
  ) async {
    final empty = _rhythm((j) {
      for (final b in j['buckets'] as List) {
        (b as Map)['newStudents'] = 0;
      }
      j['totals'] = {'enrolled': 0, 'newStudents': 0, 'formerStudents': 0};
      j['latest'] = [];
    });
    await _pump(
      tester,
      size: const Size(1440, 900),
      state: EnrollmentRhythmState(rhythm: empty),
    );
    expect(find.text('Aucune inscription sur cette période.'), findsOneWidget);
    expect(find.text('Aucune sur la période.'), findsOneWidget);
    expect(find.textContaining('Voir les'), findsNothing);
  });

  testWidgets('inscriptions sans heure connue', (tester) async {
    final r = _rhythm((j) {
      j['granularity'] = 'HOUR';
      j['unknownHour'] = {'newStudents': 2, 'formerStudents': 1};
    });
    await _pump(
      tester,
      size: const Size(1440, 900),
      state: EnrollmentRhythmState(rhythm: r),
    );
    expect(find.text('3 inscriptions sans heure connue'), findsOneWidget);
  });

  testWidgets('erreur : état partagé et Réessayer', (tester) async {
    final spy = await _pump(
      tester,
      size: const Size(1440, 900),
      state: const EnrollmentRhythmState(failure: NetworkFailure()),
    );
    expect(find.text('Rythme des inscriptions'), findsOneWidget);
    final retry = find.text('Réessayer');
    expect(retry, findsWidgets);
    await tester.tap(retry.first);
    expect(spy.retries, 1);
  });
}
