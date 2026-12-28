import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_load.dart';
import 'package:school_app_flutter/features/classes/domain/movement/classroom_movement.dart';
import 'package:school_app_flutter/features/enrollment_suspension/domain/entities/suspension_reason.dart';

/// La désactivation ouverte d'un élève. Sans droit de lire les inscriptions,
/// l'appareil sait que l'élève est désactivé, pas pourquoi ni depuis quand.
class BoardSuspension extends Equatable {
  final DateTime? since;
  final SuspensionReason? reason;
  final String? precision;

  const BoardSuspension({this.since, this.reason, this.precision});

  @override
  List<Object?> get props => [since, reason, precision];
}

/// Le responsable principal, pour les listes de classe.
class BoardGuardian extends Equatable {
  final String lastName;
  final String surname;
  final String firstName;

  /// Lien stocké (`FATHER`, `UNCLE`…).
  final String? relationship;
  final String? phone;

  const BoardGuardian({
    required this.lastName,
    required this.surname,
    required this.firstName,
    this.relationship,
    this.phone,
  });

  @override
  List<Object?> get props => [
    lastName,
    surname,
    firstName,
    relationship,
    phone,
  ];
}

/// Un élève inscrit de l'année, placé ou non.
class BoardStudent extends Equatable {
  final String id;

  /// Nul pour un profil qui ne lit pas les inscriptions.
  final String? enrollmentId;
  final String lastName;
  final String surname;
  final String firstName;
  final ClassGender gender;

  /// Matricule annuel (décision du 28/12).
  final String? matricule;
  final DateTime? birthDate;
  final BoardGuardian? guardian;
  final StudentPlacement? placement;
  final BoardSuspension? suspension;

  /// Un geste de ce poste sur cet élève attend encore le serveur.
  final bool isPending;

  const BoardStudent({
    required this.id,
    required this.lastName,
    required this.surname,
    required this.firstName,
    required this.gender,
    this.enrollmentId,
    this.matricule,
    this.birthDate,
    this.guardian,
    this.placement,
    this.suspension,
    this.isPending = false,
  });

  bool get isSuspended => suspension != null;

  @override
  List<Object?> get props => [
    id,
    enrollmentId,
    lastName,
    surname,
    firstName,
    gender,
    matricule,
    birthDate,
    guardian,
    placement,
    suspension,
    isPending,
  ];
}

class BoardTeacher extends Equatable {
  final String id;
  final String lastName;
  final String surname;
  final String firstName;
  final ClassGender gender;

  const BoardTeacher({
    required this.id,
    required this.lastName,
    required this.surname,
    required this.firstName,
    required this.gender,
  });

  @override
  List<Object?> get props => [id, lastName, surname, firstName, gender];
}

class BoardClass extends Equatable {
  final String id;
  final String name;
  final String? room;
  final BoardTeacher? teacher;

  /// Dans l'ordre alphabétique, désactivés compris.
  final List<BoardStudent> students;

  const BoardClass({
    required this.id,
    required this.name,
    required this.students,
    this.room,
    this.teacher,
  });

  /// Ceux qui comptent dans l'effectif.
  Iterable<BoardStudent> get active => students.where((s) => !s.isSuspended);

  Iterable<BoardStudent> get suspended => students.where((s) => s.isSuspended);

  ClassLoad get load => ClassLoad.of(active.map((s) => s.gender));

  /// « A » de « 7ème CTEB A » ; la première lettre si le nom n'en porte pas.
  String get letter {
    final last = name.trim().split(RegExp(r'\s+')).last;
    if (last.isEmpty) return '';
    return last.length <= 2 ? last.toUpperCase() : last[0].toUpperCase();
  }

  @override
  List<Object?> get props => [id, name, room, teacher, students];
}

/// Où en est la répartition d'un niveau.
enum LevelDistribution {
  /// Aucune classe ouverte.
  noClass,

  /// « Classe unique ».
  single,

  /// « À répartir » : plusieurs classes, personne de placé.
  toDistribute,

  /// « Nouveaux à placer ».
  newcomers,

  /// « Réparti · équilibré ».
  balanced,

  /// « Réparti · écart de {n} ».
  uneven,
}

class BoardLevel extends Equatable {
  final String id;
  final String name;

  /// Code du catalogue national (`P6`, `CTEB7`), nul hors catalogue.
  final String? catalogCode;
  final String cycleId;
  final String cycleName;

  /// Dans l'ordre de leur nom.
  final List<BoardClass> classes;

  /// Inscrits sans classe, dans l'ordre alphabétique. Un élève désactivé n'y
  /// est pas : il ne se place pas.
  final List<BoardStudent> unplaced;

  const BoardLevel({
    required this.id,
    required this.name,
    required this.cycleId,
    required this.cycleName,
    required this.classes,
    required this.unplaced,
    this.catalogCode,
  });

  ClassLoad get placedLoad =>
      classes.fold(const ClassLoad(), (sum, c) => sum + c.load);

  /// Placés et à placer.
  ClassLoad get load =>
      placedLoad + ClassLoad.of(unplaced.map((s) => s.gender));

  static final _letter = RegExp(r'^\p{L}{1,2}$', unicode: true);

  /// « CTEB7A » : le code du niveau et la lettre. Nul hors catalogue, ou si
  /// l'école a nommé sa classe sans lettre.
  String? codeOf(BoardClass classroom) {
    final code = catalogCode;
    final last = classroom.name.trim().split(RegExp(r'\s+')).last;
    return code == null || !_letter.hasMatch(last)
        ? null
        : '${code.toUpperCase()}${last.toUpperCase()}';
  }

  int get gap => ClassLoad.gapOf(classes.map((c) => c.load));

  LevelDistribution get distribution {
    if (classes.isEmpty) return LevelDistribution.noClass;
    if (classes.length == 1) return LevelDistribution.single;
    if (classes.every((c) => c.students.isEmpty)) {
      return LevelDistribution.toDistribute;
    }
    if (unplaced.isNotEmpty) return LevelDistribution.newcomers;
    return gap <= 1 ? LevelDistribution.balanced : LevelDistribution.uneven;
  }

  /// Une répartition ou un rééquilibrage attend quelqu'un.
  bool get needsWork => switch (distribution) {
    LevelDistribution.toDistribute => unplaced.isNotEmpty,
    LevelDistribution.newcomers || LevelDistribution.uneven => true,
    LevelDistribution.single => unplaced.isNotEmpty,
    LevelDistribution.balanced || LevelDistribution.noClass => false,
  };

  @override
  List<Object?> get props => [
    id,
    name,
    catalogCode,
    cycleId,
    cycleName,
    classes,
    unplaced,
  ];
}

/// Le cycle d'un niveau, tel que les écrans le regroupent : toutes les
/// options du secondaire tiennent sous « Humanités ».
enum CycleFamily { maternelle, primaire, cteb, humanites, other }

class BoardCycle extends Equatable {
  final CycleFamily family;

  /// Nom du référentiel ; l'écran nomme lui-même les humanités.
  final String name;
  final List<BoardLevel> levels;

  const BoardCycle({
    required this.family,
    required this.name,
    required this.levels,
  });

  @override
  List<Object?> get props => [family, name, levels];
}

/// La lecture commune du tableau de bord, de la répartition et des listes :
/// les trois comptent donc toujours la même chose.
class ClassesBoard extends Equatable {
  final String academicYearId;
  final List<BoardCycle> cycles;

  const ClassesBoard({required this.academicYearId, required this.cycles});

  Iterable<BoardLevel> get levels => cycles.expand((c) => c.levels);

  Iterable<BoardClass> get classes => levels.expand((l) => l.classes);

  BoardLevel? level(String id) {
    for (final level in levels) {
      if (level.id == id) return level;
    }
    return null;
  }

  /// La même lecture, réduite aux classes d'un enseignant (décision 6). Les
  /// élèves sans classe n'y sont pas.
  ClassesBoard restrictedTo(Set<String> classroomIds) => ClassesBoard(
    academicYearId: academicYearId,
    cycles: [
      for (final cycle in cycles)
        if (_restrict(cycle, classroomIds) case final kept
            when kept.levels.isNotEmpty)
          kept,
    ],
  );

  static BoardCycle _restrict(BoardCycle cycle, Set<String> ids) => BoardCycle(
    family: cycle.family,
    name: cycle.name,
    levels: [
      for (final level in cycle.levels)
        if (level.classes.any((c) => ids.contains(c.id)))
          BoardLevel(
            id: level.id,
            name: level.name,
            catalogCode: level.catalogCode,
            cycleId: level.cycleId,
            cycleName: level.cycleName,
            classes: [
              for (final c in level.classes)
                if (ids.contains(c.id)) c,
            ],
            unplaced: const [],
          ),
    ],
  );

  @override
  List<Object?> get props => [academicYearId, cycles];
}
