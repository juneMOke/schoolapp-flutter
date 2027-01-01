import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_fields.dart';
import 'package:school_app_flutter/features/class_journal/domain/entities/journal_lesson.dart';
import 'package:school_app_flutter/features/class_journal/presentation/widgets/seance/journal_seance_draft.dart';

void main() {
  late List<JournalSeanceInput> saved;
  late bool accept;

  JournalSeanceDraft draft([JournalFields fields = JournalFields.empty]) =>
      JournalSeanceDraft(
        fields: fields,
        save: (input) async {
          saved.add(input);
          return accept;
        },
      );

  setUp(() {
    saved = [];
    accept = true;
  });

  testWidgets('une rafale de frappe ne fait qu\'une écriture', (tester) async {
    final d = draft();
    for (final text in ['F', 'Fr', 'Fra']) {
      d.update(fields: JournalFields(contenu: text));
      await tester.pump(AppMotion.fast);
    }
    expect(saved, isEmpty);
    await tester.pump(AppMotion.autosaveDebounce);
    expect(saved.single.fields.contenu, 'Fra');
    expect(d.isDirty, isFalse);
  });

  testWidgets('fermer écrit ce qui attendait', (tester) async {
    draft()
      ..update(fields: const JournalFields(contenu: 'Fra'))
      ..dispose();
    expect(saved, hasLength(1));
    await tester.pump(AppMotion.autosaveDebounce);
    expect(saved, hasLength(1));
  });

  testWidgets('ouverte puis fermée, une séance vide ne crée rien', (
    tester,
  ) async {
    draft()
      ..update(fields: const JournalFields(contenu: 'F'))
      ..update(fields: JournalFields.empty)
      ..dispose();
    await tester.pump(AppMotion.autosaveDebounce);
    expect(saved, isEmpty);
  });

  test('changer de chapitre oublie la leçon', () async {
    final d = draft()
      ..update(chapitreId: () => 'c1', lesson: () => const JournalLesson('l1'));
    await d.flush();
    expect(saved.last.lesson, const JournalLesson('l1'));
    d.update(lesson: () => const JournalLesson('l1', done: true));
    expect(d.isDirty, isTrue);
    d.update(chapitreId: () => 'c2');
    await d.flush();
    expect(saved.last, (
      fields: JournalFields.empty,
      chapitreId: 'c2',
      lesson: null,
    ));
  });

  test('un échec reste à écrire', () async {
    accept = false;
    final d = draft()..update(fields: const JournalFields(contenu: 'F'));
    await d.flush();
    expect(d.isDirty, isTrue);
    accept = true;
    await d.flush();
    expect(saved, hasLength(2));
    expect(d.isDirty, isFalse);
  });
}
