import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';

/// La question de l'écran en paramètres de l'export (contrat §3) : `list` et
/// `missing` sont des énumérations en MAJUSCULES, `period` et `sort` en
/// minuscules. Un paramètre par défaut n'est pas envoyé.
abstract final class FirstEnrollmentExportParams {
  static const _lists = {
    FirstEnrollmentList.all: 'ALL',
    FirstEnrollmentList.complete: 'COMPLETE',
    FirstEnrollmentList.incomplete: 'INCOMPLETE',
    FirstEnrollmentList.withoutGuardian: 'WITHOUT_GUARDIAN',
    FirstEnrollmentList.deactivated: 'DEACTIVATED',
  };

  /// `null` pour la liste « Brouillons » : elle n'a pas d'export.
  static String? listOf(FirstEnrollmentList list) => _lists[list];

  static Map<String, dynamic> of(FirstEnrollmentQuery q) {
    final missing = q.list == FirstEnrollmentList.incomplete ? q.missing : null;
    String? text(String v) => v.trim().isEmpty ? null : v.trim();
    return {
      'list': ?listOf(q.list),
      'missing': ?missing?.wire,
      'cycleId': ?q.cycleId,
      'levelId': ?q.levelId,
      'lastName': ?text(q.lastName),
      'surname': ?text(q.surname),
      'firstName': ?text(q.firstName),
      'matricule': ?text(q.matricule),
      if (q.period != EnrolledPeriod.year) 'period': q.period.name,
      'sort': q.sort.name,
      // R16 (v2.2, contrat v2.2 §2) : l'export suit « Masquer les
      // désactivés ». Le serveur ne l'applique qu'à `list=ALL` (400 avec
      // DEACTIVATED, sans effet ailleurs) ; reconnu à partir du lot 1 du
      // back — avant, le paramètre est ignoré et l'export les garde.
      if (q.hideDeactivated && q.list == FirstEnrollmentList.all)
        'excludeDeactivated': true,
    };
  }
}
