import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/finance/domain/entities/student_charge.dart';
import 'package:school_app_flutter/features/recouvrement/domain/entities/recovery_students_page.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/presentation/widgets/v2/students/recovery_student_follow_up.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Le suivi d'une ligne de la liste nominative (Recouvrement v3, lot 2).
void main() {
  RecoveryStudentRow row({
    bool marked = false,
    DateTime? markedAt,
    String? markedBy,
    RecoveryRowPromise? promise,
  }) => RecoveryStudentRow(
    studentId: 's',
    displayName: 'MUKENDI Paul',
    due: const [],
    paid: const [],
    outstanding: const [],
    situation: StudentChargeStatus.partial,
    inOrder: false,
    marked: marked,
    markState: marked ? RecoveryMarkState.active : null,
    markedAt: markedAt,
    markedBy: markedBy,
    promise: promise,
  );

  RecoveryRowPromise promise(PaymentPromiseState state) => RecoveryRowPromise(
    id: 'p',
    promisedFor: DateTime(2026, 12, 15),
    state: state,
  );

  Future<void> pump(WidgetTester tester, RecoveryStudentRow r) async {
    tester.view.physicalSize = const Size(360, 400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 400),
            textScaler: TextScaler.linear(1.3),
          ),
          child: Scaffold(
            body: SizedBox(width: 200, child: RecoveryStudentFollowUp(row: r)),
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  }

  testWidgets('rien sans marque ni promesse', (tester) async {
    await pump(tester, row());
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('marqué : le jour et l\'auteur', (tester) async {
    await pump(
      tester,
      row(
        marked: true,
        markedAt: DateTime(2026, 12, 9, 10),
        markedBy: 'Mme KABILA',
      ),
    );
    expect(
      find.text('À renvoyer · marqué le 09/12/2026 par Mme KABILA'),
      findsOneWidget,
    );
  });

  testWidgets('marqué sans date : « À renvoyer »', (tester) async {
    await pump(tester, row(marked: true));
    expect(find.text('À renvoyer'), findsOneWidget);
  });

  testWidgets('promesse : en vigueur, non tenue, tenue', (tester) async {
    await pump(tester, row(promise: promise(PaymentPromiseState.inForce)));
    expect(find.text('Promis pour le 15/12/2026'), findsOneWidget);

    await pump(tester, row(promise: promise(PaymentPromiseState.broken)));
    expect(find.text('Promesse non tenue'), findsOneWidget);

    await pump(tester, row(promise: promise(PaymentPromiseState.kept)));
    expect(find.text('Promesse tenue'), findsOneWidget);
  });

  testWidgets('relancé : le jour de la dernière relance et leur nombre', (
    tester,
  ) async {
    await pump(
      tester,
      RecoveryStudentRow(
        studentId: 's',
        displayName: 'MUKENDI Paul',
        due: const [],
        paid: const [],
        outstanding: const [],
        situation: StudentChargeStatus.partial,
        inOrder: false,
        lastReminderAt: DateTime(2026, 12, 8, 10),
        reminderCount: 2,
      ),
    );
    expect(find.text('Relancé le 08/12/2026 · 2 relances'), findsOneWidget);
  });
}
