import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';

/// Filtres de la liste nominative du tableau de bord (R29, TDB-02).
enum DirectoryType { newStudent, formerStudent }

enum DirectoryDossier { complete, incomplete, deactivated, noGuardian }

enum DirectoryArrears { withArrears, upToDate }

/// Une page demandée de la liste nominative. [window] porte les paramètres
/// de fenêtre de l'agrégat (`period`, `date`, `from`, `to`), tels quels.
class StudentDirectoryQuery extends Equatable {
  final Map<String, String> window;
  final String q;
  final String? classroomId;
  final DirectoryType? type;
  final String? gender;
  final DirectoryDossier? dossier;
  final DirectoryArrears? arrears;
  final int page;
  final int size;

  const StudentDirectoryQuery({
    this.window = const {},
    this.q = '',
    this.classroomId,
    this.type,
    this.gender,
    this.dossier,
    this.arrears,
    this.page = 0,
    this.size = 8,
  });

  /// Paramètres du serveur ; [paged] faux pour un export (sans page ni
  /// taille).
  Map<String, dynamic> toQuery({bool paged = true}) => {
    ...window,
    if (q.trim().isNotEmpty) 'q': q.trim(),
    'classroomId': ?classroomId,
    if (type != null)
      'type': type == DirectoryType.newStudent ? 'NEW' : 'FORMER',
    'gender': ?gender,
    if (dossier != null)
      'dossier': switch (dossier!) {
        DirectoryDossier.complete => 'COMPLETE',
        DirectoryDossier.incomplete => 'INCOMPLETE',
        DirectoryDossier.deactivated => 'DEACTIVATED',
        DirectoryDossier.noGuardian => 'NO_GUARDIAN',
      },
    if (arrears != null)
      'arrears': arrears == DirectoryArrears.withArrears
          ? 'WITH'
          : 'UP_TO_DATE',
    if (paged) ...{'page': page, 'size': size},
  };

  StudentDirectoryQuery copyWith({
    Map<String, String>? window,
    String? q,
    Object? classroomId = _keep,
    Object? type = _keep,
    Object? gender = _keep,
    Object? dossier = _keep,
    Object? arrears = _keep,
    int? page,
  }) => StudentDirectoryQuery(
    window: window ?? this.window,
    q: q ?? this.q,
    classroomId: identical(classroomId, _keep)
        ? this.classroomId
        : classroomId as String?,
    type: identical(type, _keep) ? this.type : type as DirectoryType?,
    gender: identical(gender, _keep) ? this.gender : gender as String?,
    dossier: identical(dossier, _keep)
        ? this.dossier
        : dossier as DirectoryDossier?,
    arrears: identical(arrears, _keep)
        ? this.arrears
        : arrears as DirectoryArrears?,
    page: page ?? this.page,
    size: size,
  );

  @override
  List<Object?> get props => [
    window,
    q,
    classroomId,
    type,
    gender,
    dossier,
    arrears,
    page,
    size,
  ];
}

const _keep = Object();

/// Une ligne de la liste nominative. Le nom se compose côté appareil (R33).
class StudentDirectoryRow extends Equatable {
  final String studentId;
  final String? enrollmentId;
  final String lastName;
  final String? surname;
  final String? firstName;
  final String? gender;
  final String? classroomName;
  final String? cycleLabel;
  final String? levelLabel;
  final DirectoryType? type;

  /// `yyyy-MM-dd`.
  final String? enrollmentDate;
  final String? guardianName;
  final String? guardianPhone;
  final List<DossierGap> missing;
  final bool deactivated;

  /// Reste dû N-1 par devise ; `null` = colonne non servie (droit absent).
  final MoneyBag? arrears;

  const StudentDirectoryRow({
    required this.studentId,
    this.enrollmentId,
    required this.lastName,
    this.surname,
    this.firstName,
    this.gender,
    this.classroomName,
    this.cycleLabel,
    this.levelLabel,
    this.type,
    this.enrollmentDate,
    this.guardianName,
    this.guardianPhone,
    this.missing = const [],
    this.deactivated = false,
    this.arrears,
  });

  @override
  List<Object?> get props => [studentId, enrollmentId, missing, arrears];
}

class StudentDirectoryCounts extends Equatable {
  final int total;
  final int incomplete;
  final int deactivated;
  final int noGuardian;
  final int? withArrears;

  const StudentDirectoryCounts({
    this.total = 0,
    this.incomplete = 0,
    this.deactivated = 0,
    this.noGuardian = 0,
    this.withArrears,
  });

  @override
  List<Object?> get props => [
    total,
    incomplete,
    deactivated,
    noGuardian,
    withArrears,
  ];
}

class StudentDirectoryPage extends Equatable {
  final List<StudentDirectoryRow> rows;
  final StudentDirectoryCounts counts;
  final int page;
  final int totalPages;
  final int totalElements;

  /// La colonne Arriérés est servie (droit `finance.charge.read`).
  final bool arrearsServed;
  final String? academicYearName;

  const StudentDirectoryPage({
    required this.rows,
    required this.counts,
    required this.page,
    required this.totalPages,
    required this.totalElements,
    required this.arrearsServed,
    this.academicYearName,
  });

  @override
  List<Object?> get props => [
    rows,
    counts,
    page,
    totalPages,
    totalElements,
    arrearsServed,
    academicYearName,
  ];
}
