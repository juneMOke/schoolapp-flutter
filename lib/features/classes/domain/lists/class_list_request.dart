import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/classes/domain/board/class_gender.dart';
import 'package:school_app_flutter/features/classes/domain/board/classes_board.dart';
import 'package:school_app_flutter/features/classes/domain/lists/class_roster.dart';
import 'package:school_app_flutter/features/classes/domain/lists/student_search.dart';

enum ClassListFormat { pdf, xlsx }

enum ClassListModel {
  simple('SIMPLE'),
  rollCall('ROLL_CALL'),
  signature('SIGNATURE');

  final String wire;

  const ClassListModel(this.wire);
}

/// Les colonnes au choix, dans l'ordre où le serveur les imprime.
enum ClassListColumn {
  matricule('MATRICULE'),
  gender('GENDER'),
  birthDate('BIRTH_DATE', personal: true),
  guardian('GUARDIAN', personal: true),
  phone('PHONE', personal: true);

  final String wire;

  /// Réservée à qui lit les inscriptions.
  final bool personal;

  const ClassListColumn(this.wire, {this.personal = false});

  static List<ClassListColumn> allowed({required bool personal}) => [
    for (final column in values)
      if (personal || !column.personal) column,
  ];
}

enum ClassListOrder {
  alphabetical('ALPHABETICAL'),
  girlsFirst('GIRLS_FIRST');

  final String wire;

  const ClassListOrder(this.wire);
}

/// Les choix de la fenêtre « Télécharger la liste ».
class ClassListOptions extends Equatable {
  final ClassListFormat format;
  final ClassListModel model;
  final Set<ClassListColumn> columns;
  final ClassListOrder order;
  final bool includeSuspended;

  const ClassListOptions({
    this.format = ClassListFormat.pdf,
    this.model = ClassListModel.simple,
    required this.columns,
    this.order = ClassListOrder.alphabetical,
    this.includeSuspended = false,
  });

  /// Matricule, sexe et naissance ; sans droit, matricule et sexe.
  factory ClassListOptions.initial({
    required bool personal,
    ClassListFormat format = ClassListFormat.pdf,
  }) => ClassListOptions(
    format: format,
    columns: {
      ClassListColumn.matricule,
      ClassListColumn.gender,
      if (personal) ClassListColumn.birthDate,
    },
  );

  ClassListOptions copyWith({
    ClassListFormat? format,
    ClassListModel? model,
    Set<ClassListColumn>? columns,
    ClassListOrder? order,
    bool? includeSuspended,
  }) => ClassListOptions(
    format: format ?? this.format,
    model: model ?? this.model,
    columns: columns ?? this.columns,
    order: order ?? this.order,
    includeSuspended: includeSuspended ?? this.includeSuspended,
  );

  ClassListOptions toggle(ClassListColumn column) => copyWith(
    columns: columns.contains(column)
        ? ({...columns}..remove(column))
        : {...columns, column},
  );

  List<ClassListColumn> get orderedColumns => [
    for (final column in ClassListColumn.values)
      if (columns.contains(column)) column,
  ];

  /// Les élèves de [classroom] que le document porte, dans son ordre.
  List<RosterRow> rowsOf(BoardClass classroom) {
    final students =
        [
          for (final s in classroom.students)
            if (includeSuspended || !s.isSuspended) s,
        ]..sort((a, b) {
          final rank = order == ClassListOrder.girlsFirst
              ? _genderRank(a.gender).compareTo(_genderRank(b.gender))
              : 0;
          return rank != 0 ? rank : StudentSearch.byName(a, b);
        });
    return [for (final (i, s) in students.indexed) RosterRow(i + 1, s)];
  }

  static int _genderRank(ClassGender gender) => switch (gender) {
    ClassGender.female => 0,
    ClassGender.male => 1,
    ClassGender.other => 2,
  };

  /// Les classes de [classrooms] qui auront une page.
  List<BoardClass> printable(Iterable<BoardClass> classrooms) => [
    for (final c in classrooms)
      if (c.students.any((s) => includeSuspended || !s.isSuspended)) c,
  ];

  @override
  List<Object?> get props => [format, model, columns, order, includeSuspended];
}

class ClassListRequest extends Equatable {
  /// Le plafond du serveur par document.
  static const maxClassrooms = 100;

  final String academicYearId;

  /// Dans l'ordre affiché : c'est celui des pages et des onglets.
  final List<String> classroomIds;
  final ClassListOptions options;

  const ClassListRequest({
    required this.academicYearId,
    required this.classroomIds,
    required this.options,
  });

  Map<String, Object?> toJson() => {
    'academicYearId': academicYearId,
    'classroomIds': classroomIds,
    'model': options.model.wire,
    'columns': [for (final c in options.orderedColumns) c.wire],
    'order': options.order.wire,
    'includeSuspended': options.includeSuspended,
  };

  @override
  List<Object?> get props => [academicYearId, classroomIds, options];
}

/// Des changements de ces classes ne sont pas encore partis : le document du
/// serveur ne dirait pas ce que l'écran montre.
class ClassListHeldFailure extends Failure {
  /// Les élèves dont ce compte enverra le changement.
  final int students;

  /// Les classes où un autre compte a laissé un changement : lui seul peut
  /// l'envoyer, en se reconnectant ici.
  final List<String> foreignClassroomIds;

  const ClassListHeldFailure(
    this.students, {
    this.foreignClassroomIds = const [],
  }) : super('Changements en attente dans les classes choisies');

  @override
  List<Object?> get props => [...super.props, students, foreignClassroomIds];
}

/// La personne n'a plus voulu attendre : rien à annoncer.
class ClassListCancelledFailure extends Failure {
  const ClassListCancelledFailure() : super('Téléchargement abandonné');
}

/// De quoi abandonner un téléchargement en cours.
class ClassListCancel {
  final _asked = Completer<void>();

  bool get isAsked => _asked.isCompleted;
  Future<void> get asked => _asked.future;

  void ask() {
    if (!isAsked) _asked.complete();
  }
}
