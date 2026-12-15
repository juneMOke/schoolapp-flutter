import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_overview.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_stats/student_directory.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_student_filter.dart';

/// Les points de « À traiter » (R4), dans l'ordre de la capture : il ne
/// change jamais, seule la couleur suit l'urgence.
enum InsTdbPointKind {
  noGuardian,
  reenrollment,
  incomplete,
  drafts,
  arrears,
  deactivated,
}

/// Rouge : bloquant ; ocre : à faire ; bleu : à savoir (R4).
enum InsTdbUrgency { red, ocre, blue }

/// Où mène un point (I2).
sealed class InsTdbTarget {
  const InsTdbTarget();
}

/// L'onglet Élèves, filtré.
class InsTdbStudentsTarget extends InsTdbTarget {
  final InsTdbStudentFilter filter;
  const InsTdbStudentsTarget(this.filter);
}

/// L'onglet Réinscription.
class InsTdbReenrollmentTarget extends InsTdbTarget {
  const InsTdbReenrollmentTarget();
}

/// Une liste de Première inscription (avenant U8) : elle annonce le même
/// nombre que le point. La page l'ouvre selon la source « Ancien élève » de
/// l'école ([resolve]) ; les brouillons, eux, n'existent que là.
class InsTdbListTarget extends InsTdbTarget with EquatableMixin {
  final FirstEnrollmentList list;
  final DossierGap? missing;

  const InsTdbListTarget(this.list, {this.missing});

  /// En `CHECKBOX`, Première inscription compte les mêmes élèves que le
  /// tableau de bord ; en module (ou source pas encore connue), elle ne
  /// montre que les nouveaux : le point ouvre alors l'onglet Élèves, qui
  /// compte toute l'école sous le même état (`list=`).
  InsTdbTarget resolve({required bool checkbox}) {
    if (checkbox || list == FirstEnrollmentList.drafts) return this;
    return InsTdbStudentsTarget(switch (list) {
      FirstEnrollmentList.withoutGuardian => const InsTdbStudentFilter(
        guardian: DirectoryGuardian.withoutGuardian,
      ),
      FirstEnrollmentList.incomplete => InsTdbStudentFilter(
        dossier: DirectoryDossier.incomplete,
        missing: missing,
      ),
      FirstEnrollmentList.complete => const InsTdbStudentFilter(
        dossier: DirectoryDossier.complete,
      ),
      FirstEnrollmentList.deactivated => const InsTdbStudentFilter(
        dossier: DirectoryDossier.deactivated,
      ),
      _ => InsTdbStudentFilter.none,
    });
  }

  /// La question posée à Première inscription.
  FirstEnrollmentQuery get query => FirstEnrollmentQuery(
    list: list,
    missing: list == FirstEnrollmentList.incomplete ? missing : null,
  );

  @override
  List<Object?> get props => [list, missing];
}

class InsTdbPoint extends Equatable {
  final InsTdbPointKind kind;
  final int count;
  final InsTdbUrgency urgency;

  const InsTdbPoint(this.kind, this.count, this.urgency);

  /// Le pouls de l'icône : la date du passage approche (A9).
  bool get pulses =>
      kind == InsTdbPointKind.reenrollment && urgency == InsTdbUrgency.red;

  InsTdbTarget get target => switch (kind) {
    InsTdbPointKind.noGuardian => const InsTdbListTarget(
      FirstEnrollmentList.withoutGuardian,
    ),
    InsTdbPointKind.reenrollment => const InsTdbReenrollmentTarget(),
    InsTdbPointKind.incomplete => const InsTdbListTarget(
      FirstEnrollmentList.incomplete,
    ),
    InsTdbPointKind.drafts => const InsTdbListTarget(
      FirstEnrollmentList.drafts,
    ),
    InsTdbPointKind.arrears => const InsTdbStudentsTarget(
      InsTdbStudentFilter(arrears: DirectoryArrears.withArrears),
    ),
    InsTdbPointKind.deactivated => const InsTdbListTarget(
      FirstEnrollmentList.deactivated,
    ),
  };

  @override
  List<Object?> get props => [kind, count, urgency];
}

/// À 10 jours ou moins du passage, le point de la réinscription passe au
/// rouge (A9) ; le seuil est une décision du front (contrat §2).
const insTdbReenrollmentRedDays = 10;

/// Les points non vides (A6). [drafts] : les brouillons de cet appareil.
/// La réinscription disparaît une fois le passage effectué ; les arriérés
/// n'existent que si le serveur les sert (§6).
List<InsTdbPoint> insTdbPoints(ToProcess t, {required int drafts}) {
  final reenrollment = t.reenrollment;
  final days = reenrollment?.daysToDeadline;
  final arrears = t.arrears;
  return [
    if (t.withoutGuardian > 0)
      InsTdbPoint(
        InsTdbPointKind.noGuardian,
        t.withoutGuardian,
        InsTdbUrgency.red,
      ),
    if (reenrollment != null &&
        !reenrollment.deadlinePassed &&
        reenrollment.pending > 0)
      InsTdbPoint(
        InsTdbPointKind.reenrollment,
        reenrollment.pending,
        days != null && days <= insTdbReenrollmentRedDays
            ? InsTdbUrgency.red
            : InsTdbUrgency.ocre,
      ),
    if (t.incompleteDossiers > 0)
      InsTdbPoint(
        InsTdbPointKind.incomplete,
        t.incompleteDossiers,
        InsTdbUrgency.ocre,
      ),
    if (drafts > 0)
      InsTdbPoint(InsTdbPointKind.drafts, drafts, InsTdbUrgency.ocre),
    if (arrears != null && arrears.students > 0)
      InsTdbPoint(
        InsTdbPointKind.arrears,
        arrears.students,
        InsTdbUrgency.blue,
      ),
    if (t.deactivated > 0)
      InsTdbPoint(
        InsTdbPointKind.deactivated,
        t.deactivated,
        InsTdbUrgency.blue,
      ),
  ];
}
