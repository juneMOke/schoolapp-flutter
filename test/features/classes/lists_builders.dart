import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';

BoardStudent student(
  String id, {
  String last = 'BANZA',
  String surname = 'NTUMBA',
  String first = 'Judith',
  ClassGender gender = ClassGender.female,
  String? matricule,
  DateTime? birth,
  BoardGuardian? guardian,
  bool suspended = false,
  bool enrolled = true,
}) => BoardStudent(
  id: id,
  enrollmentId: enrolled ? 'e-$id' : null,
  lastName: last,
  surname: surname,
  firstName: first,
  gender: gender,
  matricule: matricule ?? 'M-$id',
  birthDate: birth,
  guardian: guardian,
  suspension: suspended ? const BoardSuspension() : null,
);

const guardianBanza = BoardGuardian(
  lastName: 'BANZA',
  surname: '',
  firstName: 'Christian',
  relationship: 'FATHER',
  phone: '+243896558945',
);

BoardClass classroom(
  String id,
  String name,
  List<BoardStudent> students, {
  String? room,
  BoardTeacher? teacher,
}) => BoardClass(
  id: id,
  name: name,
  students: students,
  room: room,
  teacher: teacher,
);

BoardLevel level(
  String id,
  String name,
  List<BoardClass> classes, {
  List<BoardStudent> unplaced = const [],
  String cycleName = 'Primaire',
}) => BoardLevel(
  id: id,
  name: name,
  cycleId: 'cy-$cycleName',
  cycleName: cycleName,
  classes: classes,
  unplaced: unplaced,
);

const teacherKasongo = BoardTeacher(
  id: 't1',
  lastName: 'KASONGO',
  surname: '',
  firstName: 'Mwamba',
  gender: ClassGender.male,
);

const _lastNames = [
  'BANZA',
  'ILUNGA',
  'KABONGO',
  'KABWE',
  'KAPINGA',
  'KASENGA',
  'KAZADI',
  'LUBOYA',
  'MAVINGA',
  'MWEPU',
];

/// [count] élèves de noms variés, filles et garçons en alternance.
List<BoardStudent> roster(String prefix, int count) => [
  for (var i = 0; i < count; i++)
    student(
      '$prefix$i',
      last: _lastNames[i % _lastNames.length],
      surname: _lastNames[(i ~/ _lastNames.length + 3) % _lastNames.length],
      first: i.isEven ? 'Gloria' : 'Christian',
      gender: i.isEven ? ClassGender.female : ClassGender.male,
      matricule: 'ET-26-${24000 + i}',
      birth: DateTime(2020, 1 + i % 12, 5),
      guardian: guardianBanza,
    ),
];

/// Deux cycles : une maternelle à classe unique, un primaire avec une classe
/// de 26, une classe vide, une classe de 3 dont un désactivé, et deux élèves
/// à placer.
ClassesBoard schoolBoard() => ClassesBoard(
  academicYearId: 'year-1',
  cycles: [
    BoardCycle(
      family: CycleFamily.maternelle,
      name: 'Maternelle',
      levels: [
        level('m1', '1ère maternelle', [
          classroom('m1-A', '1ère maternelle', roster('m', 8)),
        ], cycleName: 'Maternelle'),
      ],
    ),
    BoardCycle(
      family: CycleFamily.primaire,
      name: 'Primaire',
      levels: [
        level(
          'p1',
          '1ère primaire',
          [
            classroom(
              'p1-A',
              '1ère primaire A',
              roster('a', 26),
              room: '105',
              teacher: teacherKasongo,
            ),
            classroom('p1-B', '1ère primaire B', const []),
            classroom('p1-C', '1ère primaire C', [
              student('c1', last: 'ÉLONGA', guardian: guardianBanza),
              student('c2', last: 'ZOLA', gender: ClassGender.male),
              student('c3', last: 'MBUYI', suspended: true),
            ]),
          ],
          unplaced: [
            student('u1', last: 'NGOYI', first: 'David'),
            student('u2', last: 'NKULU', first: 'Daniel'),
          ],
        ),
      ],
    ),
  ],
);
