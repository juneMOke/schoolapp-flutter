import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_search.dart';

enum RosterGender {
  all,
  girls,
  boys;

  bool accepts(ClassGender gender) => switch (this) {
    RosterGender.all => true,
    RosterGender.girls => gender == ClassGender.female,
    RosterGender.boys => gender == ClassGender.male,
  };
}

enum RosterSort { name, gender, birth }

/// Ce que la page d'une classe montre : filtres, tri et page.
class RosterQuery extends Equatable {
  static const defaultPageSize = 25;
  static const pageSizes = [10, 25, 50];

  final String text;
  final RosterGender gender;
  final bool includeSuspended;
  final RosterSort sort;
  final bool descending;

  /// À partir de 0.
  final int page;
  final int pageSize;

  const RosterQuery({
    this.text = '',
    this.gender = RosterGender.all,
    this.includeSuspended = false,
    this.sort = RosterSort.name,
    this.descending = false,
    this.page = 0,
    this.pageSize = defaultPageSize,
  });

  bool get isFiltered => text.trim().isNotEmpty || gender != RosterGender.all;

  /// Tout changement autre que la page ramène à la première.
  RosterQuery copyWith({
    String? text,
    RosterGender? gender,
    bool? includeSuspended,
    RosterSort? sort,
    bool? descending,
    int page = 0,
    int? pageSize,
  }) => RosterQuery(
    text: text ?? this.text,
    gender: gender ?? this.gender,
    includeSuspended: includeSuspended ?? this.includeSuspended,
    sort: sort ?? this.sort,
    descending: descending ?? this.descending,
    page: page,
    pageSize: pageSize ?? this.pageSize,
  );

  @override
  List<Object?> get props => [
    text,
    gender,
    includeSuspended,
    sort,
    descending,
    page,
    pageSize,
  ];
}

/// Une ligne : l'élève et son numéro, celui de l'ordre alphabétique de la
/// liste imprimée, quel que soit le tri à l'écran.
class RosterRow extends Equatable {
  final int number;
  final BoardStudent student;

  const RosterRow(this.number, this.student);

  @override
  List<Object?> get props => [number, student];
}

class ClassRoster {
  /// Les lignes de la page.
  final List<RosterRow> rows;

  /// Celles que les filtres gardent, toutes pages confondues.
  final List<RosterRow> matching;

  /// Les élèves de la classe, avant recherche et sexe.
  final int total;

  /// La page réellement montrée, rebornée.
  final int page;
  final int pageCount;
  final int pageSize;

  const ClassRoster._({
    required this.rows,
    required this.matching,
    required this.total,
    required this.page,
    required this.pageCount,
    required this.pageSize,
  });

  int get firstShown => matching.isEmpty ? 0 : page * pageSize + 1;
  int get lastShown => page * pageSize + rows.length;

  factory ClassRoster.of(
    BoardClass classroom,
    RosterQuery query, {
    required bool withPhone,
  }) {
    final numbered = _numbered(classroom, query.includeSuspended);
    final matching = [
      for (final row in numbered)
        if (query.gender.accepts(row.student.gender) &&
            StudentSearch.matches(
              row.student,
              query.text,
              withPhone: withPhone,
            ))
          row,
    ]..sort((a, b) => _compare(a, b, query));
    final pageCount = matching.isEmpty
        ? 1
        : (matching.length / query.pageSize).ceil();
    final page = query.page.clamp(0, pageCount - 1);
    return ClassRoster._(
      rows: matching.skip(page * query.pageSize).take(query.pageSize).toList(),
      matching: matching,
      total: numbered.length,
      page: page,
      pageCount: pageCount,
      pageSize: query.pageSize,
    );
  }

  /// La page de l'élève sous [query] ; `null` s'il n'y est pas.
  static int? pageOf(
    BoardClass classroom,
    String studentId,
    RosterQuery query,
  ) {
    final all = ClassRoster.of(classroom, query, withPhone: true).matching;
    final index = all.indexWhere((row) => row.student.id == studentId);
    return index < 0 ? null : index ~/ query.pageSize;
  }

  static List<RosterRow> _numbered(BoardClass classroom, bool withSuspended) {
    final students = [
      for (final s in classroom.students)
        if (withSuspended || !s.isSuspended) s,
    ]..sort(StudentSearch.byName);
    return [for (final (i, s) in students.indexed) RosterRow(i + 1, s)];
  }

  /// À égalité, l'ordre alphabétique, dans le même sens quel que soit le tri.
  static int _compare(RosterRow a, RosterRow b, RosterQuery query) {
    final sign = query.descending ? -1 : 1;
    final births = (a.student.birthDate, b.student.birthDate);
    final first = switch (query.sort) {
      RosterSort.name => sign * a.number.compareTo(b.number),
      RosterSort.gender =>
        sign * a.student.gender.index.compareTo(b.student.gender.index),
      // Une date inconnue reste en dernier dans les deux sens.
      RosterSort.birth => switch (births) {
        (null, null) => 0,
        (null, _) => 1,
        (_, null) => -1,
        (final x?, final y?) => sign * x.compareTo(y),
      },
    };
    return first != 0 ? first : a.number.compareTo(b.number);
  }
}

/// Le parcours d'une classe à l'autre : les classes sans élève n'y sont pas.
class ClassSequence {
  final List<BoardClass> _all;

  ClassSequence(ClassesBoard board) : _all = board.classes.toList();

  static bool hasStudents(BoardClass classroom) =>
      classroom.students.isNotEmpty;

  int get length => _all.where(hasStudents).length;

  /// Le rang de la classe, à partir de 1 ; `null` pour une classe vide.
  int? rankOf(String classroomId) {
    final index = _all
        .where(hasStudents)
        .toList()
        .indexWhere((c) => c.id == classroomId);
    return index < 0 ? null : index + 1;
  }

  BoardClass? previousOf(String classroomId) =>
      _all.takeWhile((c) => c.id != classroomId).where(hasStudents).lastOrNull;

  BoardClass? nextOf(String classroomId) => _all
      .skipWhile((c) => c.id != classroomId)
      .skip(1)
      .where(hasStudents)
      .firstOrNull;
}
