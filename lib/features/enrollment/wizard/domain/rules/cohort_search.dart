import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/rules/first_enrollment_text.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/reenrollment_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/reenrollment_search_result.dart';

/// v2.2 (R8) : « Déjà chez nous » cherche l'élève dans la cohorte de l'an
/// dernier, par nom, post-nom, prénom ou matricule.
abstract final class CohortSearch {
  /// Il faut au moins deux lettres pour chercher.
  static const minQuery = 2;

  /// Les élèves de l'an dernier qui n'ont encore rien cette année : ni
  /// dossier sur la tablette, ni ligne de réinscription, ni réinscription
  /// descendue du serveur. [draftStudentId] (le brouillon) n'est jamais
  /// proposé.
  static List<ReenrollmentCandidate> open(
    ReenrollmentSearchResult result, {
    String? draftStudentId,
  }) {
    final taken = {
      for (final d in result.localDossiers) d.studentId,
      ...result.batchLines.keys,
      ?draftStudentId,
    };
    return [
      for (final c in result.candidates)
        if (c.reenrolledEnrollmentId == null && !taken.contains(c.studentId)) c,
    ];
  }

  /// Chaque mot saisi commence un mot du nom, ou un des deux matricules le
  /// contient.
  static List<ReenrollmentCandidate> filter(
    List<ReenrollmentCandidate> pool,
    String query,
  ) {
    final q = query.trim();
    if (q.length < minQuery) return const [];
    final folded = FirstEnrollmentText.fold(q);
    return [
      for (final c in pool)
        if (FirstEnrollmentText.startsWords(nameOf(c), q) ||
            FirstEnrollmentText.fold(c.displayMatricule).contains(folded) ||
            FirstEnrollmentText.fold(c.matriculationNumber).contains(folded))
          c,
    ];
  }

  /// « ILUNGA TSHIALA Patrick ».
  static String nameOf(ReenrollmentCandidate c) => [
    c.lastName,
    c.surname ?? '',
    c.firstName,
  ].map((p) => p.trim()).where((p) => p.isNotEmpty).join(' ');

  /// L'issue de l'an dernier (contrat §4b) : PROMOTED → réussie, REPEATING →
  /// redouble, sinon inconnue.
  static bool? validatedOf(String? outcome) => switch (outcome) {
    'PROMOTED' => true,
    'REPEATING' => false,
    _ => null,
  };

  /// « 2025-2026 » quand l'année en cours est « 2026-2027 ».
  static String? previousYearName(String? current) {
    final start = int.tryParse((current ?? '').split('-').first.trim());
    return start == null ? null : '${start - 1}-$start';
  }
}
