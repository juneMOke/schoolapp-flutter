import 'package:dartz/dartz.dart' show Left, Right, unit;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journal_sheet.dart';
import 'package:school_app_flutter/features/teacher_journals/domain/entities/teacher_journals_week.dart';
import 'package:school_app_flutter/features/teacher_journals/presentation/cubit/teacher_journals_cubit.dart';

import '../../helpers/capture_bench.dart';
import 'teacher_journals_fixture.dart';

void main() {
  final bench = TjBench();

  setUpAll(TjBench.setUp);

  final ready = tjReady;
  final screens = {
    'tous': ready,
    'relancer': ready.copyWith(view: JournalsView.toRemind),
    'viser': ready.copyWith(view: JournalsView.toSign),
    'reponses': ready.copyWith(
      view: JournalsView.replies,
      repliesLoad: JournalsLoad.ready,
      replies: [tjReply],
    ),
    'vide': ready.copyWith(
      week: () => TeacherJournalsWeek(today: tjMonday, monday: tjMonday),
    ),
    'charge': const TeacherJournalsState(),
    'panne': const TeacherJournalsState(
      load: JournalsLoad.failure,
      failure: NetworkFailure(),
    ),
  };

  for (final (name, size, scale) in tjFormats) {
    testWidgets('tient en $name', (tester) async {
      for (final MapEntry(:key, :value) in screens.entries) {
        await bench.show(tester, value, size: size, scale: scale);
        expect(tester.takeException(), isNull, reason: '$name $key');
        await CaptureBench.shoot(tester, 'tj_${name}_$key');
        if (key == 'tous') {
          await bench.tap(tester, find.text('M. Mbuyi Kanku'));
          expect(tester.takeException(), isNull, reason: '$name aperçu');
          await CaptureBench.shoot(tester, 'tj_${name}_apercu');
        }
        await bench.close(tester);
      }
    });
  }

  testWidgets('ceux à qui il manque le plus de séances viennent d\'abord', (
    tester,
  ) async {
    await bench.show(tester, ready);
    double y(String name) => tester.getTopLeft(find.text(name)).dy;
    expect(y('Kashala Ngalula'), lessThan(y('M. Mbuyi Kanku')));
    expect(y('M. Mbuyi Kanku'), lessThan(y('Mme Banza Mujinga')));
    expect(y('Mme Banza Mujinga'), lessThan(y('M. Ngoy Kasongo')));
    expect(find.text('12 sur 15 séances remplies'), findsOneWidget);
    expect(
      find.text('2 séances à remplir, relance envoyée le 9 juin'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(
        RegExp('Lundi 8 juin : Modifiée depuis le visa, 2 sur 2 séances'),
      ),
      findsOneWidget,
    );
    await bench.close(tester);
  });

  testWidgets('chercher par matière, sans les accents', (tester) async {
    await bench.show(tester, ready);
    await tester.enterText(find.byType(TextField), 'geographie');
    await tester.pumpAndSettle();
    expect(find.text('Kashala Ngalula'), findsOneWidget);
    expect(find.text('M. Mbuyi Kanku'), findsNothing);
    await tester.enterText(find.byType(TextField), 'chimie');
    await tester.pumpAndSettle();
    expect(find.textContaining('ne correspond'), findsOneWidget);
    await bench.close(tester);
  });

  testWidgets('les tuiles : les séances manquantes, les journées à viser', (
    tester,
  ) async {
    await bench.show(tester, ready);
    await bench.tap(tester, find.bySemanticsLabel(RegExp('À relancer. 2')));
    expect(find.text('Mar 10:20, Anglais 8e A'), findsOneWidget);
    expect(find.text('Mme Banza Mujinga'), findsNothing);
    await bench.tap(tester, find.bySemanticsLabel(RegExp('À viser. 2')));
    expect(find.text('Mme Banza Mujinga'), findsNWidgets(2));
    expect(find.text('Lundi 8 juin'), findsOneWidget);
    expect(find.text('Mardi 9 juin'), findsOneWidget);
    await bench.close(tester);
  });

  testWidgets('l\'aperçu dit qui a visé, et passe au suivant', (tester) async {
    await bench.show(tester, ready);
    await bench.tap(tester, find.text('Kashala Ngalula'));
    expect(find.text('2 séances passées ne sont pas remplies'), findsOneWidget);
    expect(
      find.textContaining('visée par MOKE Junior le 9 juin'),
      findsOneWidget,
    );
    await bench.tap(tester, find.byTooltip('Enseignant suivant'));
    expect(find.text('1 séance passée n’est pas remplie'), findsOneWidget);
    await bench.tap(tester, find.text('Ouvrir le journal'));
    expect(bench.cubit.state.teacherId, 't2');
    expect(find.text('Tous les enseignants'), findsOneWidget);
    await bench.close(tester);
  });

  testWidgets('la semaine d\'avant, puis retour à celle en cours', (
    tester,
  ) async {
    await bench.show(tester, ready);
    expect(find.text('Cette semaine'), findsOneWidget);
    await bench.tap(tester, find.byTooltip('Semaine précédente'));
    verify(() => bench.repository.week(monday: DateTime(2026, 6))).called(1);
    expect(find.textContaining('du 1 au 6 juin'), findsOneWidget);
    await bench.tap(tester, find.text('Cette semaine'));
    expect(find.textContaining('du 8 au 13 juin'), findsOneWidget);
    await bench.close(tester);
  });

  testWidgets('relancer : un seul départ, et un échec se réessaie', (
    tester,
  ) async {
    await bench.show(tester, ready.copyWith(view: JournalsView.toRemind));
    final ids = <String>[];
    var fails = true;
    when(
      () => bench.repository.remind(
        id: any(named: 'id'),
        monday: any(named: 'monday'),
        teacherIds: any(named: 'teacherIds'),
        message: any(named: 'message'),
      ),
    ).thenAnswer((call) async {
      ids.add(call.namedArguments[#id] as String);
      expect(call.namedArguments[#teacherIds], ['t2']);
      expect(call.namedArguments[#monday], tjMonday);
      return fails
          ? const Left(NetworkFailure())
          : const Right({'t2': ReminderResult.sent});
    });
    // L'autre a déjà été relancé aujourd'hui : plus de bouton pour lui.
    expect(find.text('Relancé aujourd’hui'), findsOneWidget);
    await bench.tap(tester, find.text('Relancer'));
    expect(find.text('Relancer M. Mbuyi Kanku'), findsOneWidget);
    await CaptureBench.shoot(tester, 'tj_relance');
    await bench.tap(tester, find.text('Relancer').last);
    expect(find.textContaining('Rien n’a été envoyé'), findsOneWidget);
    fails = false;
    await tester.tap(find.text('Relancer').last);
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(ids, hasLength(2));
    expect(ids.toSet(), hasLength(1));
    expect(find.text('Relancer M. Mbuyi Kanku'), findsNothing);
    await bench.close(tester);
  });

  testWidgets('une réponse : la ranger, ou répondre', (tester) async {
    await bench.show(
      tester,
      ready.copyWith(
        view: JournalsView.replies,
        repliesLoad: JournalsLoad.ready,
        replies: [tjReply],
      ),
    );
    when(
      () => bench.repository.markRead('p'),
    ).thenAnswer((_) async => const Right(unit));
    when(() => bench.repository.remark(any())).thenAnswer(
      (_) async => Right(
        JournalRemark(id: 'n', date: tjMonday, text: 'x', at: DateTime(2026)),
      ),
    );
    await bench.tap(tester, find.text('Répondre'));
    await tester.enterText(find.byType(TextField), 'Merci');
    await tester.pumpAndSettle();
    await bench.tap(tester, find.text('Répondre'));
    final draft = verify(
      () => bench.repository.remark(captureAny()),
    ).captured.single;
    expect(draft.text, 'Merci');
    expect(draft.timeSlotId, 's1');
    verify(() => bench.repository.markRead('p')).called(1);
    await bench.close(tester);
  });
}
