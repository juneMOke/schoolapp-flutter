import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_reason.dart';

const _names = [
  ('KABONGO', 'ILUNGA', 'Grâce'),
  ('MBUYI', 'TSHIALA', 'Ruth'),
  ('NGALULA', 'MPUTU', 'Esther'),
  ('KASONGO', 'BANZA', 'Daniel'),
  ('MWAMBA', 'KALALA', 'Josué'),
];

BoardStudent studentOf(
  String id, {
  ClassGender gender = ClassGender.female,
  BoardSuspension? suspension,
  String? enrollmentId,
  int name = 0,
}) => BoardStudent(
  id: id,
  enrollmentId: enrollmentId ?? 'e-$id',
  lastName: _names[name % _names.length].$1,
  surname: _names[name % _names.length].$2,
  firstName: _names[name % _names.length].$3,
  gender: gender,
  suspension: suspension,
);

BoardTeacher teacherOf(
  String id,
  String lastName, {
  String surname = '',
  ClassGender gender = ClassGender.male,
}) => BoardTeacher(
  id: id,
  lastName: lastName,
  surname: surname,
  firstName: 'Paul',
  gender: gender,
);

BoardClass classOf(
  String id,
  String name, {
  int girls = 0,
  int boys = 0,
  List<SuspensionReason> suspended = const [],
  BoardTeacher? teacher,
}) => BoardClass(
  id: id,
  name: name,
  teacher: teacher,
  students: [
    for (var i = 0; i < girls; i++) studentOf('$id-f$i', name: i),
    for (var i = 0; i < boys; i++)
      studentOf('$id-m$i', gender: ClassGender.male, name: i),
    for (final (i, reason) in suspended.indexed)
      studentOf(
        '$id-s$i',
        name: i,
        suspension: BoardSuspension(
          reason: reason,
          since: DateTime(2026, 12, 14 - i),
        ),
      ),
  ],
);

BoardLevel levelOf(
  String id,
  String name,
  List<BoardClass> classes, {
  String cycleId = 'c-1',
  String? code,
  List<BoardStudent> unplaced = const [],
}) => BoardLevel(
  id: id,
  name: name,
  catalogCode: code,
  cycleId: cycleId,
  cycleName: cycleId,
  classes: classes,
  unplaced: unplaced,
);

/// Les chiffres de la maquette : 21 classes, 324 actifs (183 F, 141 G) et
/// 13 inactifs dans 4 cycles.
ClassesBoard sampleBoard({String year = 'ay-1'}) {
  const abandon = SuspensionReason.droppedOut;
  const transfer = SuspensionReason.transferredOut;
  const discipline = SuspensionReason.disciplinary;
  const moved = SuspensionReason.relocated;
  BoardLevel level(
    String cycle,
    String code,
    String name,
    int girls,
    int boys, {
    List<SuspensionReason> out = const [],
    String teacher = 'Kalonji',
    ClassGender gender = ClassGender.male,
  }) => levelOf(
    code,
    name,
    [
      classOf(
        '$code-A',
        '$name A',
        girls: girls,
        boys: boys,
        suspended: out,
        teacher: teacherOf(
          't-$code',
          teacher,
          surname: 'BANZA',
          gender: gender,
        ),
      ),
    ],
    cycleId: cycle,
    code: code,
  );
  return ClassesBoard(
    academicYearId: year,
    cycles: [
      BoardCycle(
        family: CycleFamily.maternelle,
        name: 'Maternelle',
        levels: [
          level('mat', 'M1', '1ère maternelle', 7, 3),
          level('mat', 'M2', '2ème maternelle', 9, 6),
          level('mat', 'M3', '3ème maternelle', 11, 6, out: [moved]),
        ],
      ),
      BoardCycle(
        family: CycleFamily.primaire,
        name: 'Primaire',
        levels: [
          level('prim', 'P1', '1ère primaire', 9, 16),
          level('prim', 'P2', '2ème primaire', 15, 14, out: [abandon]),
          level('prim', 'P3', '3ème primaire', 12, 13),
          level('prim', 'P4', '4ème primaire', 11, 11, out: [transfer]),
          level(
            'prim',
            'P5',
            '5ème primaire',
            10,
            10,
            out: [discipline],
            teacher: 'Ngalula',
            gender: ClassGender.female,
          ),
          level('prim', 'P6', '6ème primaire', 9, 8, out: [abandon]),
        ],
      ),
      BoardCycle(
        family: CycleFamily.cteb,
        name: 'CTEB',
        levels: [
          level('cteb', 'CTEB7', '7ème CTEB', 22, 12, out: [abandon, transfer]),
          level('cteb', 'CTEB8', '8ème CTEB', 14, 9, out: [moved]),
        ],
      ),
      BoardCycle(
        family: CycleFamily.humanites,
        name: 'Secondaire',
        levels: [
          for (final (i, (name, girls, boys)) in const [
            ('1ère scientifique', 7, 4),
            ('2ème scientifique', 6, 4),
            ('3ème scientifique', 5, 3),
            ('4ème scientifique', 5, 2),
            ('1ère pédagogique', 8, 3),
            ('2ème pédagogique', 6, 3),
            ('3ème pédagogique', 5, 2),
            ('4ème pédagogique', 4, 3),
            ('1ère commerciale', 4, 5),
            ('2ème commerciale', 4, 4),
          ].indexed)
            level(
              'hum-$i',
              'HG-$i',
              name,
              girls,
              boys,
              out: i < 5 ? [i.isEven ? transfer : discipline] : const [],
            ),
        ],
      ),
    ],
  );
}
