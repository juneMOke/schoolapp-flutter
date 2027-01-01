import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/charts/stacked_bar_line_layout.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_rhythm_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

const _zero = KindSplit(newStudents: 0, formerStudents: 0);

RhythmBucket _week(String start, String end) => RhythmBucket(
  key: start,
  start: start,
  end: end,
  enrolled: _zero,
  headcountAtEnd: 0,
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('fr'));
  final rhythm = EnrollmentRhythm(
    situationAt: DateTime(2026, 12, 15),
    period: RhythmPeriodKind.opening,
    from: '2026-08-01',
    to: '2026-12-15',
    granularity: RhythmGranularity.week,
    buckets: [
      _week('2026-08-01', '2026-08-02'),
      _week('2026-08-03', '2026-08-09'),
      _week('2026-08-10', '2026-08-16'),
    ],
    totals: _zero,
    latest: const [],
    studentsQuery: const {},
  );

  group('Semaines du rythme (maquette « Sem. 1 »)', () {
    test(
      'sous l’axe, la semaine se numérote depuis le début de la période',
      () {
        expect(
          [
            for (final b in rhythm.buckets)
              InsTdbRhythmLabels.slot(b, rhythm, l10n),
          ],
          ['Sem. 1', 'Sem. 2', 'Sem. 3'],
        );
      },
    );

    test('l’infobulle garde la date de la semaine', () {
      final lines = InsTdbRhythmLabels.tooltip(rhythm.buckets[2], rhythm, l10n);
      expect(lines.first, 'Sem. 3 · semaine du 10/08');
    });
  });

  test('l’écart des libellés suit le plus large, jamais sous le plancher', () {
    const style = StackedBarLineStyle(
      segmentColors: [],
      currentSegmentColors: [],
      lineColor: Color(0xFF000000),
      accentColor: Color(0xFF000000),
      axisStyle: TextStyle(fontSize: 12),
      valueStyle: TextStyle(fontSize: 12),
      accentStyle: TextStyle(fontSize: 12),
      textScaler: TextScaler.noScaling,
      textDirection: TextDirection.ltr,
    );
    expect(
      style.axisLabelSpacing(['7h']),
      AppDimensions.chartAxisLabelMinSpacing,
    );
    final wide = style.axisLabelSpacing(['sem. 01/08 — très large']);
    expect(wide, greaterThan(AppDimensions.chartAxisLabelMinSpacing));
  });
}
