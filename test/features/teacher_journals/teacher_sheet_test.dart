import 'package:dartz/dartz.dart' show Left, Right, unit;
import 'package:flutter/material.dart' show Text;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';

import '../../helpers/capture_bench.dart';
import 'teacher_journals_fixture.dart';

void main() {
  final bench = TjBench();
  final open = tjReady.copyWith(teacherId: () => 't3');
  final monday = open.copyWith(day: () => tjMonday);

  setUpAll(TjBench.setUp);

  for (final (name, size, scale) in tjFormats) {
    testWidgets('la fiche tient en $name', (tester) async {
      await bench.show(tester, open, size: size, scale: scale);
      expect(tester.takeException(), isNull, reason: '$name fiche');
      await CaptureBench.shoot(tester, 'tj_${name}_fiche');
      await bench.tap(tester, find.text('Faire une remarque'));
      expect(tester.takeException(), isNull, reason: '$name remarque');
      await CaptureBench.shoot(tester, 'tj_${name}_remarque');
      if (find.text('Voir le cahier').evaluate().isNotEmpty) {
        await bench.tap(tester, find.text('Voir le cahier'));
        expect(tester.takeException(), isNull, reason: '$name cahier');
        await CaptureBench.shoot(tester, 'tj_${name}_cahier');
      }
      await bench.close(tester);

      await bench.show(tester, monday, size: size, scale: scale);
      await CaptureBench.shoot(tester, 'tj_${name}_visee');
      await bench.tap(tester, find.text('Comparer deux fractions'));
      expect(tester.takeException(), isNull, reason: '$name séance');
      expect(find.textContaining('je les reprends jeudi'), findsOneWidget);
      await CaptureBench.shoot(tester, 'tj_${name}_seance');
      await bench.close(tester);
    });
  }

  testWidgets('elle s\'ouvre au premier jour à remplir', (tester) async {
    await bench.show(tester, open);
    expect(find.text('Mardi 9 juin'), findsOneWidget);
    expect(
      find.text('L’enseignant n’a pas rempli cette séance.'),
      findsOneWidget,
    );
    expect(find.textContaining('1 séance manque.'), findsOneWidget);
    // Le style des fenêtres est blanc : ici, le fond l'est aussi.
    final title = tester.widget<Text>(find.text('Journée à viser'));
    expect(title.style?.color, AppColors.textPrimary);
    // Déjà relancé aujourd'hui.
    expect(find.text('Relancer'), findsNothing);
    await bench.close(tester);
  });

  testWidgets('viser, puis retirer le visa', (tester) async {
    await bench.show(tester, monday, sheet: tjSheet(signed: false));
    when(() => bench.repository.sign('t3', tjMonday)).thenAnswer(
      (_) async => Right(JournalGesture(by: 'x', at: DateTime.utc(2026, 6, 9))),
    );
    when(
      () => bench.repository.sheet(any(), monday: any(named: 'monday')),
    ).thenAnswer((_) async => Right(tjSheet()));
    await bench.tap(tester, find.text('Viser la journée'));
    expect(find.text('MOKE Junior, le 9 juin'), findsOneWidget);
    verify(() => bench.repository.week(monday: null)).called(1);

    when(
      () => bench.repository.unsign('t3', tjMonday),
    ).thenAnswer((_) async => const Right(unit));
    await bench.tap(tester, find.text('Retirer le visa'));
    verify(() => bench.repository.unsign('t3', tjMonday)).called(1);
    await bench.close(tester);
  });

  testWidgets('la journée en cours ne se vise pas', (tester) async {
    await bench.show(tester, open.copyWith(day: () => DateTime(2026, 6, 10)));
    expect(find.textContaining('Attendez la fin'), findsOneWidget);
    expect(find.text('Viser la journée'), findsNothing);
    await bench.close(tester);
  });

  testWidgets('un visa refusé se dit, la journée reste à viser', (
    tester,
  ) async {
    await bench.show(tester, monday, sheet: tjSheet(signed: false));
    when(() => bench.repository.sign('t3', tjMonday)).thenAnswer(
      (_) async => const Left(
        ApiValidationFailure(
          code: ApiErrorCode.unprocessable,
          detailCode: 'JOURNAL_DAY_EMPTY',
        ),
      ),
    );
    await bench.tap(tester, find.text('Viser la journée'));
    expect(find.textContaining('rien à viser'), findsOneWidget);
    expect(find.text('Viser la journée'), findsOneWidget);
    await bench.close(tester);
  });

  testWidgets('une remarque sur une séance part au bon endroit', (
    tester,
  ) async {
    await bench.show(tester, monday);
    when(() => bench.repository.remark(any())).thenAnswer(
      (_) async => Right(
        JournalRemark(id: 'n', date: tjMonday, text: 'x', at: DateTime(2026)),
      ),
    );
    await bench.tap(tester, find.byTooltip('Voir la séance de Histoire'));
    await bench.tap(tester, find.text('Faire une remarque').last);
    await bench.tap(tester, find.text('Bien rempli, merci'));
    await bench.tap(tester, find.text('Envoyer'));
    final draft = verify(
      () => bench.repository.remark(captureAny()),
    ).captured.single;
    expect(draft.text, 'Bien rempli, merci');
    expect(draft.courseId, 'c');
    expect(draft.timeSlotId, 's1');
    expect(draft.date, tjMonday);
    expect(find.text('Bien rempli, merci'), findsNothing);
    await bench.close(tester);
  });

  testWidgets('revenir à la liste', (tester) async {
    await bench.show(tester, open);
    await bench.tap(tester, find.text('Tous les enseignants'));
    expect(bench.cubit.state.teacherId, isNull);
    expect(find.text('À relancer'), findsOneWidget);
    await bench.close(tester);
  });
}
