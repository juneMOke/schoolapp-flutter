import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/entities/dashboard_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_blocks.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/domain/entities/fin_dash_window.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/helpers/fin_dash_address.dart';
import 'package:school_app_flutter/features/finance/dashboard_v2/presentation/pages/fin_dash_targets.dart';

/// Les vecteurs V4 partagés avec le serveur (copie exacte de
/// `src/test/resources/finance/v2/period-window-vectors.json`).
///
/// La tablette ne calcule **ni** les bornes d'une période nommée, **ni** la
/// comparaison, **ni** le pas : elle les lit du serveur (`context`,
/// `comparison`, `rhythm.step`). Elle calcule seulement :
/// - les paramètres envoyés (avenant C1 : `period`, et `from` / `to` pour
///   une période libre, sans ancre) ;
/// - la plage libre acceptée (bornes remises dans l'ordre, 366 jours au plus) ;
/// - la plage d'une barre du rythme qu'on touche (avenant C5) ;
/// - le libellé de la règle de comparaison, qui doit la reconnaître.
void main() {
  final vectors =
      jsonDecode(
            File(
              'test/fixtures/finance/v2/period-window-vectors.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
  final cases = (vectors['cases'] as List).cast<Map<String, dynamic>>();
  final errors = (vectors['errors'] as List).cast<Map<String, dynamic>>();

  DateTime day(Object? iso) => DateTime.parse(iso! as String);

  group('paramètres envoyés (C1)', () {
    for (final v in cases) {
      test(v['name'], () {
        final period = FinDashPeriod.fromApi(v['period'] as String)!;
        final window = period == FinDashPeriod.custom
            ? FinDashWindow.custom(day(v['from']), day(v['to']))
            : FinDashWindow.of(period);
        expect(window.toQuery(), {
          'period': v['period'],
          if (period == FinDashPeriod.custom) 'from': v['from'],
          if (period == FinDashPeriod.custom) 'to': v['to'],
        });
        if (period == FinDashPeriod.custom) {
          final expected = v['expected'] as Map<String, dynamic>;
          expect(window.from, day(expected['from']));
          expect(window.to, day(expected['to']));
          expect(window.dayCount, lessThanOrEqualTo(366));
        }
      });
    }
  });

  group('comparaison reconnue (C3)', () {
    for (final v in cases) {
      final c = (v['expected'] as Map<String, dynamic>)['comparison'];
      if (c == null) continue;
      test(v['name'], () {
        expect(
          FinComparisonKind.fromWire((c as Map)['label'] as String),
          isNot(FinComparisonKind.unknown),
        );
      });
    }
  });

  group('barres du rythme (C5)', () {
    for (final v in cases) {
      final expected = v['expected'] as Map<String, dynamic>;
      final from = day(expected['from']);
      final to = day(expected['to']);
      final step = expected['step'] == 'WEEK'
          ? FinRhythmStep.week
          : FinRhythmStep.day;
      test(v['name'], () {
        final starts = expected['bucketStarts'] == null
            ? [
                for (
                  var d = from;
                  !d.isAfter(to);
                  d = DateTime(d.year, d.month, d.day + 1)
                )
                  d,
              ]
            : (expected['bucketStarts'] as List).map(day).toList();
        // Chaque barre ouvre exactement ses jours : bout à bout, elles
        // couvrent la période, sans en déborder, la dernière pouvant être
        // courte.
        var next = from;
        for (final start in starts) {
          final w = FinDashTargets.barWindow(start, step, periodEnd: to);
          expect(w.from, next, reason: 'barre du $start');
          expect(
            w.dayCount,
            lessThanOrEqualTo(step == FinRhythmStep.week ? 7 : 1),
          );
          next = DateTime(w.to!.year, w.to!.month, w.to!.day + 1);
        }
        expect(next, DateTime(to.year, to.month, to.day + 1));
      });
    }
  });

  group('plages refusées par le serveur', () {
    Map<String, String?> address(Map<String, dynamic> e) => {
      FinDashAddress.periodParam: 'periode',
      FinDashAddress.fromParam: e['from'] as String?,
      FinDashAddress.toParam: e['to'] as String?,
    };

    test(errors[0]['name'], () {
      expect(
        FinDashAddress.fromParams(address(errors[0])).window,
        FinDashWindow.schoolYear,
      );
    });

    test(
      '${errors[1]['name']} : la tablette remet les bornes dans l ordre',
      () {
        final w = FinDashAddress.fromParams(address(errors[1])).window;
        expect(w.isCustom, isTrue);
        expect(w.toQuery()['from'], errors[1]['to']);
        expect(w.toQuery()['to'], errors[1]['from']);
      },
    );

    test(errors[2]['name'], () {
      final e = errors[2];
      expect(
        DashboardWindow(from: day(e['from']), to: day(e['to'])).dayCount,
        DashboardWindow.maxDayCount + 1,
      );
      expect(
        FinDashAddress.fromParams(address(e)).window,
        FinDashWindow.schoolYear,
      );
    });
  });
}
