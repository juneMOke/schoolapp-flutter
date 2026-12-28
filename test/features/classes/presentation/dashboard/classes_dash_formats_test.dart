import 'package:dartz/dartz.dart' hide State;
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_class_cards.dart';
import 'package:school_app_flutter/features/classes/presentation/dashboard/widgets/class_dash_class_table.dart';

import '../../../../test_helpers/reference_formats.dart';
import 'class_dash_harness.dart';

void main() {
  testAtReferenceFormats('Tableau de bord des classes', (tester, format) async {
    await ClassDashBench().pump(
      tester,
      size: null,
      location: '/home/classes-dashboard?cycle=humanites&niveaux=humanites',
    );
    final cards = format.size.width < 760;
    expect(
      find.byType(ClassDashClassCards),
      cards ? findsOneWidget : findsNothing,
    );
    expect(
      find.byType(ClassDashClassTable),
      cards ? findsNothing : findsOneWidget,
    );
    expect(
      find.text('CYCLE'),
      format.size.width >= 1000 ? findsOneWidget : findsNothing,
    );
  });

  testAtReferenceFormats('Fenêtres du tableau de bord des classes', (
    tester,
    format,
  ) async {
    await ClassDashBench().pump(tester, size: null);
    await tester.ensureVisible(find.text('INACTIFS').first);
    await tester.tap(find.text('INACTIFS').first);
    await tester.pumpAndSettle();
    expect(find.text('13 élèves inactifs'), findsOneWidget);
    await tester.ensureVisible(find.text('2ème primaire A').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('2ème primaire A').last);
    await tester.pumpAndSettle();
    expect(find.text('2ÈME PRIMAIRE'), findsOneWidget);
    expect(find.text('Fermer'), findsOneWidget);
  });

  testAtReferenceFormats('Erreur du tableau de bord des classes', (
    tester,
    format,
  ) async {
    await ClassDashBench(
      boards: FakeBoards(current: const Left(ServerFailure())),
    ).pump(tester, size: null);
    expect(find.text('Erreur du serveur'), findsOneWidget);
  });
}
