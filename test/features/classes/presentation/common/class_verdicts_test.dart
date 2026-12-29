import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/features/classes/data/movement/classroom_movement_change_bus.dart';
import 'package:school_app_flutter/features/classes/presentation/common/class_verdicts.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

void main() {
  late ClassroomMovementChangeBus bus;

  setUp(() {
    bus = ClassroomMovementChangeBus(schoolId: () => 'e1');
    getIt.registerSingleton(bus);
  });
  tearDown(() => getIt.unregister<ClassroomMovementChangeBus>());

  for (final (name, verdict, text) in [
    (
      'laissés ailleurs',
      const MovementVerdict(movementId: 'm', schoolLevelId: 'l', skipped: 2),
      'laissé 2 élèves dans une autre classe',
    ),
    (
      'inscription refusée',
      const MovementVerdict(
        movementId: 'm',
        schoolLevelId: 'l',
        enrollmentRefused: 1,
      ),
      'son inscription a été refusée',
    ),
    (
      'mouvement refusé',
      const MovementVerdict(
        movementId: 'm',
        schoolLevelId: 'l',
        refusal: 'LEVEL_MISMATCH',
      ),
      'refusé un mouvement',
    ),
  ]) {
    testWidgets('$name : dit à l’ouverture de l’onglet', (tester) async {
      bus.announce(verdict);
      await tester.pumpWidget(
        const MaterialApp(
          locale: Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: ClassVerdicts(child: SizedBox())),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.textContaining(text), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 1));
    });
  }
}
