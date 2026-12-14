import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';

/// Les filtres de l'onglet Élèves qu'un point « À traiter » peut poser
/// (I2, I3). Ils vivent dans l'adresse : un F5 retrouve la liste filtrée.
/// Une valeur retouchée à la main est ignorée.
class InsTdbStudentFilter extends Equatable {
  static const guardianParam = 'tuteur';
  static const dossierParam = 'dossier';
  static const missingParam = 'manque';
  static const arrearsParam = 'arrieres';
  static const classroomParam = 'classe';
  static const windowParam = 'inscrits';

  static const keys = [
    windowParam,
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

  const InsTdbStudentFilter({
    this.window = const {},
    this.classroomId,
    this.guardian,
    this.dossier,
    this.missing,
    this.arrears,
  });

  static const none = InsTdbStudentFilter();

  bool get isEmpty =>
      window.isEmpty &&
      classroomId == null &&
      guardian == null &&
      dossier == null &&
      missing == null &&
      arrears == null;

  /// Sans le filtre Arriérés : le serveur le refuse (422) quand il n'a pas
  /// d'arriérés à servir (§6).
  InsTdbStudentFilter withoutArrears() => InsTdbStudentFilter(
    window: window,
    classroomId: classroomId,
    guardian: guardian,
    dossier: dossier,
    missing: missing,
  );

  Map<String, String?> toParams() => {
    windowParam: _writeWindow(window),
    classroomParam: classroomId,
    guardianParam: _guardianWords[guardian],
    dossierParam: _dossierWords[dossier],
    missingParam: _missingWords[missing],
    arrearsParam: _arrearsWords[arrears],
  };

  factory InsTdbStudentFilter.fromParams(Map<String, String?> values) =>
      InsTdbStudentFilter(
        window: _readWindow(values[windowParam]),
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
    classroomId,
    guardian,
    dossier,
    missing,
    arrears,
  ];
}
