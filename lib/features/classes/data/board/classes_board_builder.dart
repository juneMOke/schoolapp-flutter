import 'package:school_app_flutter/core/helpers/person_name_comparator.dart';
import 'package:school_app_flutter/features/classes/data/board/classes_board_rows.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_dto.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_member_dto.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';

/// Compose la lecture commune. Pur : les mêmes lignes rendent la même page,
/// qu'elles viennent de la base ou d'une année passée.
abstract final class ClassesBoardBuilder {
  static final _byName = PersonNameComparator.by<BoardStudent>(
    lastName: (s) => s.lastName,
    surname: (s) => s.surname,
    firstName: (s) => s.firstName,
    id: (s) => s.id,
  );

  static ClassesBoard build(ClassesBoardRows rows) {
    final enrolled = <String, EnrolledRow>{};
    for (final row in rows.enrolled) {
      enrolled.putIfAbsent(row.studentId, () => row);
    }
    final members = _currentMembers(rows);
    final roster = <String, List<BoardStudent>>{};
    for (final m in members.values) {
      final classroomId = rows.pending[m.studentId]?.classroomId;
      (roster[classroomId ?? m.classroomId] ??= []).add(
        _placed(m, enrolled[m.studentId], rows),
      );
    }
    final unplaced = <String, List<BoardStudent>>{};
    for (final row in enrolled.values) {
      if (members.containsKey(row.studentId)) continue;
      if (rows.suspensions.containsKey(row.studentId)) continue;
      (unplaced[row.levelId] ??= []).add(_unplaced(row, rows));
    }
    final classes = <String, List<BoardClass>>{};
    for (final c in rows.classrooms) {
      (classes[c.schoolLevelId ?? ''] ??= []).add(
        _class(c, roster[c.id] ?? const []),
      );
    }
    return ClassesBoard(
      academicYearId: rows.academicYearId,
      cycles: _cycles([
        for (final row in rows.levels)
          (
            row,
            BoardLevel(
              id: row.id,
              name: row.name,
              catalogCode: catalogCodeOf(row),
              cycleId: row.cycleId,
              cycleName: row.cycleName,
              classes: _sortedClasses(classes[row.id] ?? const []),
              unplaced: (unplaced[row.id] ?? const []).toList()..sort(_byName),
            ),
          ),
      ]),
    );
  }

  /// Une appartenance par élève : l'active d'abord, puis la plus récente.
  static Map<String, ClassroomMemberDto> _currentMembers(
    ClassesBoardRows rows,
  ) {
    final current = <String, ClassroomMemberDto>{};
    for (final m in rows.members) {
      if (rows.cancelled.contains(m.studentId)) continue;
      final known = current[m.studentId];
      if (known == null || _isMoreCurrent(m, known)) current[m.studentId] = m;
    }
    return current;
  }

  static bool _isMoreCurrent(ClassroomMemberDto a, ClassroomMemberDto b) {
    final aActive = a.status == 'ACTIVE', bActive = b.status == 'ACTIVE';
    if (aActive != bActive) return aActive;
    return (a.updatedAt ?? 0) > (b.updatedAt ?? 0);
  }

  static BoardStudent _placed(
    ClassroomMemberDto m,
    EnrolledRow? row,
    ClassesBoardRows rows,
  ) {
    final move = rows.pending[m.studentId];
    return BoardStudent(
      id: m.studentId,
      enrollmentId: row?.enrollmentId,
      // La fiche d'inscription fait foi quand l'appareil la tient : la copie
      // portée par le membre suit une correction d'identité avec retard.
      lastName: row?.lastName ?? m.studentLastName,
      surname: row?.surname ?? m.studentMiddleName ?? '',
      firstName: row?.firstName ?? m.studentFirstName,
      gender: ClassGender.fromWire(row?.gender ?? m.studentGender),
      matricule: row?.matricule ?? m.annualMatriculationNumber,
      birthDate: row?.birthDate,
      guardian: row?.guardian,
      placement: move == null
          ? StudentPlacement.fromWire(m.placement)
          : move.kind?.placementOf,
      suspension:
          rows.suspensions[m.studentId] ??
          // Sans le détail de la période, le statut du membre dit au moins que
          // l'élève est désactivé.
          (m.status == 'INACTIVE' ? const BoardSuspension() : null),
      isPending: rows.awaiting.contains(m.studentId),
    );
  }

  static BoardStudent _unplaced(EnrolledRow row, ClassesBoardRows rows) =>
      BoardStudent(
        id: row.studentId,
        enrollmentId: row.enrollmentId,
        lastName: row.lastName,
        surname: row.surname,
        firstName: row.firstName,
        gender: ClassGender.fromWire(row.gender),
        matricule: row.matricule,
        birthDate: row.birthDate,
        guardian: row.guardian,
        isPending: rows.awaiting.contains(row.studentId),
      );

  static BoardClass _class(ClassroomDto c, List<BoardStudent> students) {
    final teacherId = c.teacherId;
    return BoardClass(
      id: c.id,
      name: c.name,
      room: c.room,
      teacher: teacherId == null
          ? null
          : BoardTeacher(
              id: teacherId,
              lastName: c.teacherLastName ?? '',
              surname: c.teacherMiddleName ?? '',
              firstName: c.teacherFirstName ?? '',
              gender: ClassGender.fromWire(c.teacherSex),
            ),
      students: students.toList()..sort(_byName),
    );
  }

  static List<BoardClass> _sortedClasses(List<BoardClass> classes) =>
      classes.toList()..sort((a, b) {
        final byName = PersonNameComparator.comparePart(a.name, b.name);
        return byName != 0 ? byName : a.id.compareTo(b.id);
      });

  /// Les cycles dans l'ordre du référentiel, les options réunies sous
  /// « Humanités ».
  static List<BoardCycle> _cycles(List<(LevelRow, BoardLevel)> levels) {
    final groups = <String, List<(LevelRow, BoardLevel)>>{};
    for (final entry in levels) {
      final family = familyOf(entry.$1);
      final key = family == CycleFamily.humanites
          ? family.name
          : entry.$1.cycleId;
      (groups[key] ??= []).add(entry);
    }
    return [
      for (final group in groups.values)
        BoardCycle(
          family: familyOf(group.first.$1),
          name: group.first.$1.cycleName,
          levels: [for (final (_, level) in group) level],
        ),
    ];
  }

  static final _catalogShape = RegExp(r'^[A-Z]+\d?(-[A-Z]+)*(-\d)?$');

  /// Le code du catalogue. Le référentiel ne l'envoie pas toujours à part : le
  /// code du niveau est alors le même (« CTEB7 »), sauf pour un niveau créé
  /// hors catalogue (« G1-dfdb »).
  static String? catalogCodeOf(LevelRow row) =>
      row.catalogCode ?? (_catalogShape.hasMatch(row.code) ? row.code : null);

  static final _nationalLevel = RegExp(r'^([MP])\d');

  static CycleFamily familyOf(LevelRow row) {
    final level = (row.catalogCode ?? row.code).toUpperCase();
    final cycle = row.cycleCode.toUpperCase();
    if (level.startsWith('CTEB') || cycle.contains('CTEB')) {
      return CycleFamily.cteb;
    }
    if (_isOption(level) || _isOption(cycle) || cycle.contains('HUM')) {
      return CycleFamily.humanites;
    }
    if (cycle.startsWith('MAT')) return CycleFamily.maternelle;
    if (cycle.startsWith('PRIM')) return CycleFamily.primaire;
    return switch (_nationalLevel.firstMatch(level)?.group(1)) {
      'M' => CycleFamily.maternelle,
      'P' => CycleFamily.primaire,
      _ => CycleFamily.other,
    };
  }

  static bool _isOption(String code) =>
      code == 'HG' ||
      code == 'HT' ||
      code.startsWith('HG-') ||
      code.startsWith('HT-');
}
