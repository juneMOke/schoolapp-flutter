import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';

/// Les filtres de l'onglet Élèves : ceux qu'un point « À traiter » pose
/// (I2, I3), ceux qu'on choisit, et la recherche. Ils vivent dans
/// l'adresse : un F5 retrouve la liste filtrée (Q2). Une valeur retouchée
/// à la main est ignorée.
class InsTdbStudentFilter extends Equatable {
  static const guardianParam = 'tuteur';
  static const dossierParam = 'dossier';
  static const missingParam = 'manque';
  static const arrearsParam = 'arrieres';
  static const classroomParam = 'classe';
  static const windowParam = 'inscrits';
  static const searchParam = 'recherche';
  static const typeParam = 'type';
  static const genderParam = 'sexe';

  /// Une recherche plus longue est coupée : l'adresse reste lisible.
  static const searchMax = 80;

  static const keys = [
    windowParam,
    searchParam,
    typeParam,
    genderParam,
    classroomParam,
    guardianParam,
    dossierParam,
    missingParam,
    arrearsParam,
  ];

  static final _id = RegExp(r'^[A-Za-z0-9-]{1,64}$');

  /// Les clés de fenêtre que `/students` connaît (contrat §4).
  static const _windowKeys = ['period', 'date', 'from', 'to', 'month', 'week'];

  /// « period.custom_from.2026-08-31_to.2026-09-05 » : lisible dans
  /// l'adresse, relu clé par clé.
  static String? _writeWindow(Map<String, String> window) => window.isEmpty
      ? null
      : [
          for (final k in _windowKeys)
            if (window[k] != null) '$k.${window[k]}',
        ].join('_');

  static Map<String, String> _readWindow(String? raw) {
    if (raw == null) return const {};
    final out = <String, String>{};
    for (final part in raw.split('_')) {
      final dot = part.indexOf('.');
      if (dot <= 0) return const {};
      final key = part.substring(0, dot);
      final value = part.substring(dot + 1);
      if (!_windowKeys.contains(key) || !_id.hasMatch(value)) return const {};
      out[key] = value;
    }
    return out.containsKey('period') ? out : const {};
  }

  static const _typeWords = {
    DirectoryType.newStudent: 'nouveau',
    DirectoryType.formerStudent: 'ancien',
  };

  static const _genderWords = {'FEMALE': 'fille', 'MALE': 'garcon'};

  static String _clip(String? q) {
    final t = (q ?? '').trim();
    return t.length > searchMax ? t.substring(0, searchMax) : t;
  }

  static const _guardianWords = {
    DirectoryGuardian.withGuardian: 'avec',
    DirectoryGuardian.withoutGuardian: 'sans',
  };

  static const _dossierWords = {
    DirectoryDossier.complete: 'complet',
    DirectoryDossier.incomplete: 'incomplet',
    DirectoryDossier.deactivated: 'desactive',
  };

  static const _missingWords = {
    DossierGap.guardian: 'tuteur',
    DossierGap.address: 'adresse',
    DossierGap.previousYear: 'annee-precedente',
    DossierGap.firstName: 'prenom',
    DossierGap.birthDate: 'date-de-naissance',
    DossierGap.birthPlace: 'lieu-de-naissance',
    DossierGap.nationality: 'nationalite',
  };

  static const _arrearsWords = {
    DirectoryArrears.withArrears: 'avec',
    DirectoryArrears.upToDate: 'a-jour',
  };

  final DirectoryGuardian? guardian;
  final DirectoryDossier? dossier;
  final DossierGap? missing;
  final DirectoryArrears? arrears;

  /// Une classe de l'effectif par classe (I4).
  final String? classroomId;

  /// « Inscrits {période} » : la fenêtre du rythme (`studentsQuery`, I7).
  final Map<String, String> window;

  /// « Élève ou tuteur ».
  final String q;
  final DirectoryType? type;

  /// `FEMALE` ou `MALE`.
  final String? gender;

  const InsTdbStudentFilter({
    this.window = const {},
    this.q = '',
    this.type,
    this.gender,
    this.classroomId,
    this.guardian,
    this.dossier,
    this.missing,
    this.arrears,
  });

  static const none = InsTdbStudentFilter();

  bool get isEmpty =>
      window.isEmpty &&
      q.isEmpty &&
      type == null &&
      gender == null &&
      classroomId == null &&
      guardian == null &&
      dossier == null &&
      missing == null &&
      arrears == null;

  /// Sans le filtre Arriérés : le serveur le refuse (422) quand il n'a pas
  /// d'arriérés à servir (§6).
  InsTdbStudentFilter withoutArrears() => copyWith(arrears: null);

  static const Object _keep = Object();

  InsTdbStudentFilter copyWith({
    Map<String, String>? window,
    String? q,
    Object? type = _keep,
    Object? gender = _keep,
    Object? classroomId = _keep,
    Object? guardian = _keep,
    Object? dossier = _keep,
    Object? missing = _keep,
    Object? arrears = _keep,
  }) => InsTdbStudentFilter(
    window: window ?? this.window,
    q: q == null ? this.q : _clip(q),
    type: identical(type, _keep) ? this.type : type as DirectoryType?,
    gender: identical(gender, _keep) ? this.gender : gender as String?,
    classroomId: identical(classroomId, _keep)
        ? this.classroomId
        : classroomId as String?,
    guardian: identical(guardian, _keep)
        ? this.guardian
        : guardian as DirectoryGuardian?,
    dossier: identical(dossier, _keep)
        ? this.dossier
        : dossier as DirectoryDossier?,
    missing: identical(missing, _keep) ? this.missing : missing as DossierGap?,
    arrears: identical(arrears, _keep)
        ? this.arrears
        : arrears as DirectoryArrears?,
  );

  Map<String, String?> toParams() => {
    windowParam: _writeWindow(window),
    searchParam: q.isEmpty ? null : q,
    typeParam: _typeWords[type],
    genderParam: _genderWords[gender],
    classroomParam: classroomId,
    guardianParam: _guardianWords[guardian],
    dossierParam: _dossierWords[dossier],
    missingParam: _missingWords[missing],
    arrearsParam: _arrearsWords[arrears],
  };

  factory InsTdbStudentFilter.fromParams(Map<String, String?> values) =>
      InsTdbStudentFilter(
        window: _readWindow(values[windowParam]),
        q: _clip(values[searchParam]),
        type: _read(_typeWords, values[typeParam]),
        gender: _read(_genderWords, values[genderParam]),
        classroomId: _id.hasMatch(values[classroomParam] ?? '')
            ? values[classroomParam]
            : null,
        guardian: _read(_guardianWords, values[guardianParam]),
        dossier: _read(_dossierWords, values[dossierParam]),
        missing: _read(_missingWords, values[missingParam]),
        arrears: _read(_arrearsWords, values[arrearsParam]),
      );

  static T? _read<T>(Map<T, String> words, String? word) =>
      words.entries.where((e) => e.value == word).map((e) => e.key).firstOrNull;

  /// La requête de la liste nominative, filtres posés, première page.
  StudentDirectoryQuery applyTo(StudentDirectoryQuery query) => query.copyWith(
    window: window,
    q: q,
    type: type,
    gender: gender,
    classroomId: classroomId,
    guardian: guardian,
    dossier: dossier,
    missing: missing,
    arrears: arrears,
    page: 0,
  );

  @override
  List<Object?> get props => [
    window,
    q,
    type,
    gender,
    classroomId,
    guardian,
    dossier,
    missing,
    arrears,
  ];
}
