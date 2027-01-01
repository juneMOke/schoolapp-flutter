import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/school_programmes/domain/entities/programme_detail.dart';
import 'package:school_app_flutter/features/teacher_courses/data/sync/teacher_programme_pull_handlers.dart';

import '../teacher_courses_world.dart';

void main() {
  late TeacherCoursesWorld w;
  const a = TeacherCoursesWorld.a;

  setUp(() async => w = await TeacherCoursesWorld.open());
  tearDown(() => w.db.close());

  Future<dynamic> read([String uid = 'u1']) =>
      w.reader(uid).read(today: TeacherCoursesWorld.today);

  test('programmes jamais descendus : ce n’est pas une liste vide', () async {
    final before = await w.reader().read(today: TeacherCoursesWorld.today);
    expect(before.courses, isEmpty);
    expect(before.awaitingFirstPull, isTrue);
    // Un compte sans aucun cours, lui, n'attend rien.
    expect((await read('u2')).awaitingFirstPull, isFalse);
  });

  test('un cours pour deux classes, chapitres rangés par période', () async {
    await w.programme();
    await w.followed();
    final data = await w.reader().read(today: TeacherCoursesWorld.today);
    final course = data.courses.single;
    final p = course.programme;
    expect(p.summary.subject, 'Mathématiques');
    expect(p.levelName, '7e CTEB');
    expect([for (final c in p.classes) c.id], ['ca', 'cb']);
    expect([for (final c in p.chapters) c.id], ['ch1', 'ch2', 'ch3']);
    expect(p.periods.first.name, 'Étape 1');
    expect(p.summary.lessons, 6);
    expect(p.lastChange?.message, 'Les fractions d’abord');
    expect(course.classChapter('ch1', 'ca'), (coursId: a, chapitreId: 'ch1-a'));
  });

  test('l’avancement de chaque classe suit son journal', () async {
    await w.programme();
    await w.followed();
    await w.seance(
      a,
      '2026-09-15',
      chapter: 'ch1-a',
      lesson: 'ch1-l1',
      finished: true,
    );
    await w.seance(a, '2026-09-22', chapter: 'ch1-a', lesson: 'ch1-l2');
    final data = await w.reader().read(today: TeacherCoursesWorld.today);
    final p = data.courses.single.programme;
    final ch1 = p.chapter('ch1')!;
    expect(ch1.of('ca'), ChapterProgress.ongoing);
    expect(ch1.of('cb'), ChapterProgress.coming);
    expect(ch1.lessons.first.of('ca').progress, LessonProgress.done);
    expect(ch1.lessons.last.of('ca').progress, LessonProgress.ongoing);
    expect(p.summary.of('ca')!.currentLessonId, 'ch1-l2');
    expect(p.summary.of('ca')!.lessonsDone, 1);
    expect(p.summary.of('cb')!.started, isFalse);
  });

  test('journal pas encore descendu : aucun retard annoncé', () async {
    await w.programme();
    final late = DateTime(2027, 2, 20);
    final before = await w.reader().read(today: late);
    expect(before.lateOnes, isEmpty);
    await w.followed();
    final after = await w.reader().read(today: late);
    expect(after.lateOnes, hasLength(1));
  });

  test('une leçon laissée de côté porte son motif', () async {
    await w.programme();
    await w.insert('lecon_suivi', {
      'id': 's',
      'cours_id': a,
      'lecon_id': 'ch1-l1',
      'non_traitee': 1,
      'motif': 'Déjà vue en 6e',
    });
    final data = await w.reader().read(today: TeacherCoursesWorld.today);
    final lesson = data.courses.single.programme.chapter('ch1')!.lessons.first;
    expect(lesson.of('ca').progress, LessonProgress.untreated);
    expect(lesson.of('ca').reason, 'Déjà vue en 6e');
    expect(lesson.of('cb').progress, LessonProgress.coming);
  });

  test('une version vide n’est pas une leçon prête', () async {
    await w.programme();
    for (final (id, blocs) in [('ch1-l1', '[{"id":"b"}]'), ('ch1-l2', '[]')]) {
      await w.insert('lecon_version', {
        'lecon_id': id,
        'owner_uid': 'u1',
        'blocs_json': blocs,
      });
    }
    final data = await w.reader().read(today: TeacherCoursesWorld.today);
    expect(data.courses.single.readyCount, 1);
  });

  test('le préfixe des marques est bien celui de la descente', () {
    expect(kLeconSuivisResourcePrefix, 'academics_lecon_suivis');
  });
}
