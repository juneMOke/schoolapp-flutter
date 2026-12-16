import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';

/// Filtres de la liste nominative du tableau de bord (R29, TDB-02).
enum DirectoryType { newStudent, formerStudent }

enum DirectoryDossier { complete, incomplete, deactivated, noGuardian }

enum DirectoryArrears { withArrears, upToDate }

/// Avec ou sans tuteur joignable : `WITHOUT` = aucun tuteur avec un numéro
/// complet (v2, décision 3).
enum DirectoryGuardian { withGuardian, withoutGuardian }

/// L'ordre de la liste : alphabétique (v1) ou les dernières inscriptions
/// d'abord (v2).
enum DirectorySort { name, newest }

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

  /// v2 : les dossiers à qui manque ce motif.
  final DossierGap? missing;
  final DirectoryGuardian? guardian;
  final DirectorySort sort;

  /// v2 : la colonne Arriérés suit la disponibilité des données de l'an
  /// dernier (`arrearsColumn=AUTO`), pour que l'export dise ce que l'écran
  /// montre. Faux, le serveur garde son comportement v1.
  final bool arrearsAuto;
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
    this.missing,
    this.guardian,
    this.sort = DirectorySort.name,
    this.arrearsAuto = false,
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
    'list': ?_list,
    if (arrears != null)
      'arrears': arrears == DirectoryArrears.withArrears
          ? 'WITH'
          : 'UP_TO_DATE',
    'missing': ?missing?.wire,
    if (guardian != null && !_guardianInList)
      'guardian': guardian == DirectoryGuardian.withGuardian
          ? 'WITH'
          : 'WITHOUT',
    if (sort == DirectorySort.newest) 'sort': 'newest',
    if (arrearsAuto) 'arrearsColumn': 'AUTO',
    if (paged) ...{'page': page, 'size': size},
  };

  /// L'état exclusif de Première inscription (R2, avenant U8) : le filtre
  /// Dossier, un motif (qui ne vaut que sur « à compléter ») ou « sans
  /// tuteur » seul y deviennent `list=`, pour annoncer le même nombre que
  /// les points « À traiter » et le tableau par classe (désactivés exclus).
  String? get _list {
    if (missing != null) return 'INCOMPLETE';
    return switch (dossier) {
      DirectoryDossier.complete => 'COMPLETE',
      DirectoryDossier.incomplete => 'INCOMPLETE',
      DirectoryDossier.deactivated => 'DEACTIVATED',
      DirectoryDossier.noGuardian => 'WITHOUT_GUARDIAN',
      null => _guardianInList ? 'WITHOUT_GUARDIAN' : null,
    };
  }

  /// « Sans tuteur » sans autre état : c'est la liste `WITHOUT_GUARDIAN`.
  bool get _guardianInList =>
      guardian == DirectoryGuardian.withoutGuardian &&
      dossier == null &&
      missing == null;

  StudentDirectoryQuery copyWith({
    Map<String, String>? window,
    String? q,
    Object? classroomId = _keep,
    Object? type = _keep,
    Object? gender = _keep,
    Object? dossier = _keep,
    Object? arrears = _keep,
    Object? missing = _keep,
    Object? guardian = _keep,
    DirectorySort? sort,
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
    missing: identical(missing, _keep) ? this.missing : missing as DossierGap?,
    guardian: identical(guardian, _keep)
        ? this.guardian
        : guardian as DirectoryGuardian?,
    sort: sort ?? this.sort,
    arrearsAuto: arrearsAuto,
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
    missing,
    guardian,
    sort,
    arrearsAuto,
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

  /// v2 : aucun tuteur avec un numéro complet. `noGuardian` garde son sens v1.
  final int withoutGuardian;
  final int? withArrears;

  const StudentDirectoryCounts({
    this.total = 0,
    this.incomplete = 0,
    this.deactivated = 0,
    this.noGuardian = 0,
    this.withoutGuardian = 0,
    this.withArrears,
  });

  @override
  List<Object?> get props => [
    total,
    incomplete,
    deactivated,
    noGuardian,
    withoutGuardian,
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
