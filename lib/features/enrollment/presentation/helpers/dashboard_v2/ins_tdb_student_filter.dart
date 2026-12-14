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

  static const keys = [guardianParam, dossierParam, missingParam, arrearsParam];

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

  const InsTdbStudentFilter({
    this.guardian,
    this.dossier,
    this.missing,
    this.arrears,
  });

  static const none = InsTdbStudentFilter();

  bool get isEmpty =>
      guardian == null && dossier == null && missing == null && arrears == null;

  Map<String, String?> toParams() => {
    guardianParam: _guardianWords[guardian],
    dossierParam: _dossierWords[dossier],
    missingParam: _missingWords[missing],
    arrearsParam: _arrearsWords[arrears],
  };

  factory InsTdbStudentFilter.fromParams(Map<String, String?> values) =>
      InsTdbStudentFilter(
        guardian: _read(_guardianWords, values[guardianParam]),
        dossier: _read(_dossierWords, values[dossierParam]),
        missing: _read(_missingWords, values[missingParam]),
        arrears: _read(_arrearsWords, values[arrearsParam]),
      );

  static T? _read<T>(Map<T, String> words, String? word) =>
      words.entries.where((e) => e.value == word).map((e) => e.key).firstOrNull;

  /// La requête de la liste nominative, filtres posés, première page.
  StudentDirectoryQuery applyTo(StudentDirectoryQuery query) => query.copyWith(
    guardian: guardian,
    dossier: dossier,
    missing: missing,
    arrears: arrears,
    page: 0,
  );

  @override
  List<Object?> get props => [guardian, dossier, missing, arrears];
}
