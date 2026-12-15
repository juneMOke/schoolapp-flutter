import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/data/dashboard_v2/enrollment_overview_wire.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_classes_table.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/classes/ins_tdb_classes_panel.dart';
import 'package:school_app_flutter/features/treasury/domain/entities/cash_report.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../dashboard_v2/enrollment_dashboard_v2_fixtures.dart';

EnrollmentClassesTable _table({bool arrears = true, int extraClasses = 0}) {
  final json = overviewJson(arrearsAvailable: arrears);
  final cycles = (json['classes'] as Map)['cycles'] as List;
  final primary = cycles[1] as Map;
  final classes = primary['classes'] as List;
  for (var i = 0; i < extraClasses; i++) {
    classes.add({
      'classroomId': 'x-$i',
      'name': 'Classe $i',
      'counts': rowCounts(1, 1, 1, 0, 0, arrears ? 0 : null),
    });
  }
  return EnrollmentOverviewWire.fromJson(json).classes;
}

class _Spy {
  final classes = <ClassRow>[];
  final exports = <CashReportFormat>[];
}

Future<_Spy> _pump(
  WidgetTester tester, {
  required Size size,
  double textScale = 1,
  EnrollmentClassesTable? table,
  bool arrears = true,
  bool offline = false,
}) async {
  final spy = _Spy();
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
            child: LayoutBuilder(
              builder: (context, c) => InsTdbClassesPanel(
                table: table ?? _table(arrears: arrears),
                arrears: arrears,
                compact: c.maxWidth < 760,
                offline: offline,
                onClass: spy.classes.add,
                onExport: spy.exports.add,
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

  for (final size in formats) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('tient à ${size.width.toInt()}×${size.height.toInt()}, '
          'texte ×$scale', (tester) async {
        await _pump(tester, size: size, textScale: scale);
        expect(tester.takeException(), isNull);
        expect(find.text('Maternelle'), findsOneWidget);
      });
    }
  }

  testWidgets('8 classes ou moins : dépliés à l’arrivée (R6)', (tester) async {
    await _pump(tester, size: const Size(1440, 900));
    expect(find.text('1ère A'), findsOneWidget);
    expect(find.text('Tout replier'), findsOneWidget);
  });

  testWidgets('plus de 8 classes : repliés, puis Tout déplier', (tester) async {
    await _pump(
      tester,
      size: const Size(1440, 900),
      table: _table(extraClasses: 6),
    );
    expect(find.text('1ère A'), findsNothing);
    await tester.tap(find.text('Tout déplier'));
    await tester.pumpAndSettle();
    expect(find.text('1ère A'), findsOneWidget);
    // Un cycle se replie seul.
    await tester.tap(find.text('Primaire'));
    await tester.pumpAndSettle();
    expect(find.text('1ère A'), findsNothing);
    expect(find.text('1ère M'), findsOneWidget);
  });

  testWidgets('une classe ouvre ses élèves (I4)', (tester) async {
    final spy = await _pump(tester, size: const Size(1440, 900));
    await tester.tap(find.text('2ème A'));
    expect(spy.classes.single.classroomId, 'k-2a');
  });

  testWidgets('un zéro s’écrit « — », les non-affectés en dernier', (
    tester,
  ) async {
    await _pump(tester, size: const Size(1440, 900));
    expect(find.text('—'), findsWidgets);
    final unassigned = tester.getTopLeft(find.text('Non affectés')).dy;
    expect(unassigned, greaterThan(tester.getTopLeft(find.text('2ème A')).dy));
    expect(
      tester.getTopLeft(find.text('Total école')).dy,
      greaterThan(unassigned),
    );
  });

  testWidgets('la colonne Arriérés seulement avec des arriérés (§6)', (
    tester,
  ) async {
    await _pump(tester, size: const Size(1440, 900));
    expect(find.text('Arriérés'), findsOneWidget);
    await _pump(tester, size: const Size(1440, 900), arrears: false);
    expect(find.text('Arriérés'), findsNothing);
  });

  testWidgets('sous 760 : cycle, filles/garçons, effectif et la note', (
    tester,
  ) async {
    await _pump(tester, size: const Size(360, 740));
    expect(find.text('Nouveaux'), findsNothing);
    expect(find.text('École'), findsOneWidget);
    expect(find.textContaining('sur un écran plus large'), findsOneWidget);
  });

  testWidgets('les exports partent, et attendent le réseau hors ligne', (
    tester,
  ) async {
    final spy = await _pump(tester, size: const Size(1440, 900));
    await tester.tap(find.text('PDF'));
    await tester.tap(find.text('Excel'));
    expect(spy.exports, [CashReportFormat.pdf, CashReportFormat.xlsx]);

    final offline = await _pump(
      tester,
      size: const Size(1440, 900),
      offline: true,
    );
    await tester.tap(find.text('PDF'), warnIfMissed: false);
    expect(offline.exports, isEmpty);
  });
}
