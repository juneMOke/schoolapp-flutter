import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_summary.dart';

/// Filtre « Dossier » de la liste Première inscription (R17).
/// [drafts] : les inscriptions commencées sur cet appareil, pas encore
/// confirmées (point « À traiter » du tableau de bord v2).
enum DossierFilter { all, incomplete, deactivated, drafts }

/// Filtre « Arriérés » de la liste Réinscriptions (R22).
enum ArrearsFilter { all, withArrears, upToDate }

/// Une classe de la barre « Par classe » et son nombre de dossiers.
/// [classroomId] vide = élèves pas encore affectés.
class ClassroomCount extends Equatable {
  final String classroomId;
  final String? name;
  final int count;

  const ClassroomCount({
    required this.classroomId,
    required this.name,
    required this.count,
  });

  @override
  List<Object?> get props => [classroomId, name, count];
}

/// Filtres de résultat appliqués SANS relire la base : désactivés montrés
/// ou non, filtre Dossier, classe (R17).
///
/// Règles :
/// - « Désactivés » ne montre qu'eux, que la bascule soit mise ou non ;
/// - ailleurs, un désactivé n'apparaît que si « Afficher les désactivés » est
///   actif, « Incomplets » compris ;
/// - la classe s'applique en dernier ; [unassigned] désigne les non affectés.
class EnrollmentListFilters extends Equatable {
  static const String unassigned = '';

  final bool showSuspended;
  final DossierFilter dossier;
  final String? classroomId;
  final ArrearsFilter arrears;

  const EnrollmentListFilters({
    this.showSuspended = true,
    this.dossier = DossierFilter.all,
    this.classroomId,
    this.arrears = ArrearsFilter.all,
  });

  EnrollmentListFilters copyWith({
    bool? showSuspended,
    DossierFilter? dossier,
    Object? classroomId = _keep,
    ArrearsFilter? arrears,
  }) => EnrollmentListFilters(
    showSuspended: showSuspended ?? this.showSuspended,
    dossier: dossier ?? this.dossier,
    arrears: arrears ?? this.arrears,
    classroomId: identical(classroomId, _keep)
        ? this.classroomId
        : classroomId as String?,
  );

  bool _passesDossier(EnrollmentSummary s) => switch (dossier) {
    DossierFilter.deactivated => s.isSuspended,
    DossierFilter.drafts => s.isLocalDraft,
    DossierFilter.incomplete =>
      s.isIncomplete && (showSuspended || !s.isSuspended),
    DossierFilter.all => showSuspended || !s.isSuspended,
  };

  static String classroomKey(EnrollmentSummary s) =>
      s.classroomId ?? unassigned;

  /// Une ligne sans information de cohorte (Première inscription) n'est
  /// jamais écartée par le filtre « Arriérés ».
  bool _passesArrears(EnrollmentSummary s) {
    final info = s.reenrollment;
    if (info == null) return true;
    return switch (arrears) {
      ArrearsFilter.all => true,
      ArrearsFilter.withArrears => info.hasArrears,
      ArrearsFilter.upToDate => !info.hasArrears,
    };
  }

  List<EnrollmentSummary> apply(List<EnrollmentSummary> all) => [
    for (final s in all)
      if (_passesDossier(s) &&
          _passesArrears(s) &&
          (classroomId == null || classroomKey(s) == classroomId))
        s,
  ];

  /// Dossiers incomplets visibles (bascule des désactivés respectée), toutes
  /// classes confondues : le compteur du raccourci « Dossiers incomplets ».
  int incompleteCount(List<EnrollmentSummary> all) => all
      .where((s) => s.isIncomplete && (showSuspended || !s.isSuspended))
      .length;

  /// Brouillons de l'appareil : le compteur du raccourci « Brouillons à
  /// terminer ».
  static int draftCount(List<EnrollmentSummary> all) =>
      all.where((s) => s.isLocalDraft).length;

  /// La barre « Par classe » : les classes du filtre Dossier courant, avant
  /// le filtre de classe, triées par nom ; les non affectés en dernier.
  List<ClassroomCount> classroomCounts(List<EnrollmentSummary> all) {
    final counts = <String, (String?, int)>{};
    for (final s in all) {
      if (!_passesDossier(s)) continue;
      final key = classroomKey(s);
      final previous = counts[key];
      counts[key] = (s.classroomName, (previous?.$2 ?? 0) + 1);
    }
    final rows = [
      for (final entry in counts.entries)
        ClassroomCount(
          classroomId: entry.key,
          name: entry.value.$1,
          count: entry.value.$2,
        ),
    ];
    rows.sort((a, b) {
      if (a.classroomId == unassigned) return 1;
      if (b.classroomId == unassigned) return -1;
      return (a.name ?? '').toLowerCase().compareTo(
        (b.name ?? '').toLowerCase(),
      );
    });
    return rows;
  }

  @override
  List<Object?> get props => [showSuspended, dossier, classroomId, arrears];
}

const _keep = Object();
