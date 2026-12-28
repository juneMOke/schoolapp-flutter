import 'package:school_app_flutter/features/classes/data/models/offline/classroom_dto.dart';
import 'package:school_app_flutter/features/classes/data/models/offline/classroom_member_dto.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';

/// Un niveau du référentiel, avec son cycle.
typedef LevelRow = ({
  String id,
  String name,
  String code,
  String? catalogCode,
  String cycleId,
  String cycleName,
  String cycleCode,
});

/// Un inscrit de l'année, avec ce que les listes montrent.
typedef EnrolledRow = ({
  String studentId,
  String enrollmentId,
  String levelId,
  String lastName,
  String surname,
  String firstName,
  String? gender,
  String? matricule,
  DateTime? birthDate,
  BoardGuardian? guardian,
});

/// Où un geste en attente met un élève.
typedef PendingMove = ({String classroomId, MovementKind? kind});

/// Tout ce qu'il faut pour composer les trois onglets.
class ClassesBoardRows {
  final String academicYearId;
  final List<LevelRow> levels;
  final List<ClassroomDto> classrooms;
  final List<ClassroomMemberDto> members;
  final List<EnrolledRow> enrolled;

  /// Désactivations ouvertes, par élève.
  final Map<String, BoardSuspension> suspensions;

  /// Changements de classe en attente, par élève.
  final Map<String, PendingMove> pending;

  /// Élèves qu'un geste en attente concerne.
  final Set<String> awaiting;

  /// Élèves dont **toutes** les inscriptions de l'année sont annulées : hors
  /// des trois onglets, sans attendre le serveur (contrat F7).
  final Set<String> cancelled;

  const ClassesBoardRows({
    required this.academicYearId,
    required this.levels,
    required this.classrooms,
    required this.members,
    this.enrolled = const [],
    this.suspensions = const {},
    this.pending = const {},
    this.awaiting = const {},
    this.cancelled = const {},
  });
}
