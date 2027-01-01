import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/school_programmes/data/school_programmes_wire.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/entities/teacher_course.dart';
import 'package:school_app_flutter/features/teacher_courses/domain/services/journal_programmes.dart';

import '../../school_programmes/programmes_fixture.dart';

void main() {
  final course = TeacherCourse(
    programme: SchoolProgrammesWire.detail(
      detailJson(
        chapters: [
          chapterJson('c1', 1, 'Un', 'p1', started: ['a'], state: 'TERMINE'),
          chapterJson('c2', 2, 'Deux', 'p1', started: ['a'], state: 'EN_COURS'),
          {...chapterJson('c3', 3, 'Trois', 'p2'), 'ligneBaremeId': 'l2'},
        ],
      ),
    ),
    courses: const [
      (coursId: 'algA', classroomId: 'a', branchId: 'l1'),
      (coursId: 'geoA', classroomId: 'a', branchId: 'l2'),
      (coursId: 'algB', classroomId: 'b', branchId: 'l1'),
    ],
    classChapters: const {
      'c1': {'algA': 'a1', 'algB': 'b1'},
      'c2': {'algA': 'a2', 'algB': 'b2'},
      'c3': {'geoA': 'g3'},
    },
  );
  final read = JournalProgrammes.of(TeacherCourses(courses: [course]));

  test('chaque cours cite ses chapitres, au numéro de Mes cours', () {
    expect(read['algA']!.chapters.keys, ['a1', 'a2']);
    expect(read['geoA']!.chapters['g3']!.number, 3);
  });

  test('au programme : là où en est cette classe, dans cette branche', () {
    expect(read['algA']!.planned!.id, 'a2');
    expect(read['algB']!.planned!.id, 'b1');
    expect(read['geoA']!.planned!.id, 'g3');
  });

  test('la leçon à faire saute les faites et les laissées de côté', () {
    // Dans la classe a : 1 faite, 2 en cours, 3 non traitée, 4 à venir.
    final planned = read['algA']!.planned!;
    expect(planned.lessons.map((l) => l.settled), [true, false, true, false]);
    expect(planned.nextLesson!.id, 'c2-2');
    expect(planned.lessons.first.goal, 'Comprendre la notion');
    expect(read['algB']!.planned!.nextLesson!.id, 'c1-1');
  });

  test('un chapitre terminé partout ne laisse rien au programme', () {
    final done = TeacherCourse(
      programme: SchoolProgrammesWire.detail(
        detailJson(
          chapters: [
            chapterJson('c1', 1, 'Un', 'p1', started: ['a'], state: 'TERMINE'),
          ],
        ),
      ),
      courses: const [(coursId: 'algA', classroomId: 'a', branchId: 'l1')],
      classChapters: const {
        'c1': {'algA': 'a1'},
      },
    );
    final one = JournalProgrammes.of(TeacherCourses(courses: [done]))['algA']!;
    expect(one.planned, isNull);
    expect(one.chapters['a1']!.nextLesson, isNull);
  });

  test('une fraction du titre se lit en clair', () {
    final chapter = chapterJson('c1', 1, 'Un', 'p1');
    (chapter['lecons'] as List).first['titre'] = 'Prendre [[1/2]] d\'un tout';
    final one = JournalProgrammes.of(
      TeacherCourses(
        courses: [
          TeacherCourse(
            programme: SchoolProgrammesWire.detail(
              detailJson(chapters: [chapter]),
            ),
            courses: const [
              (coursId: 'algA', classroomId: 'a', branchId: 'l1'),
            ],
            classChapters: const {
              'c1': {'algA': 'a1'},
            },
          ),
        ],
      ),
    )['algA']!;
    expect(one.planned!.lessons.first.title, 'Prendre 1/2 d\'un tout');
  });
}
