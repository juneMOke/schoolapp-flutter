import 'package:school_app_flutter/features/enrollment/offline/reenrollment_batch/reenrollment_batch_line.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/reenrollment_info.dart';
import 'package:school_app_flutter/core/helpers/client_side_paginator.dart';
import 'package:school_app_flutter/core/helpers/search_normalization_helper.dart';
import 'package:school_app_flutter/core/helpers/person_name_comparator.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_summary.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_entities.dart';
import 'package:school_app_flutter/features/enrollment/offline/presentation/local_enrollment_summary_mapper.dart';

/// Une page découpée côté client d'une liste locale de résumés.
class EnrollmentLocalPage {
  final List<EnrollmentSummary> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;

  const EnrollmentLocalPage({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
  });
}

/// Raffinement (nom/surnom/DOB) + projection + pagination **côté client** des
/// lectures locales du listing Inscription.
///
/// Le DAO local n'offre que des filtres grossiers (`getEnrollments(status)` /
/// `searchByAcademicInfo(niveaux)`). On applique ici le reste des critères
/// saisis (parties de nom en « contient » insensible à la casse et aux accents,
/// DOB exacte), puis on projette chaque `LocalEnrollmentListItem` sur le
/// `EnrollmentSummary` consommé par les widgets de résultats, et enfin on
/// découpe la page demandée.
///
/// Les trois noms se combinent en **OU** : celui qui ne connaît que le prénom
/// d'un élève le retrouve sans devoir inventer les deux autres. La DOB, elle,
/// reste en **ET** — ce n'est pas un nom mais une précision, et l'ajouter au OU
/// ferait remonter toute une classe d'âge dès qu'on la renseigne.
class EnrollmentLocalListProjector {
  const EnrollmentLocalListProjector._();

  /// Vrai si **l'un** des noms saisis retrouve la colonne qu'il vise.
  /// Aucun nom saisi ⇒ vrai (cf. [SearchNormalizationHelper.containsAny]).
  static bool _matchesNames(
    String? itemFirstName,
    String? itemLastName,
    String? itemSurname, {
    String? firstName,
    String? lastName,
    String? surname,
  }) => SearchNormalizationHelper.containsAny([
    (itemFirstName, firstName),
    (itemLastName, lastName),
    (itemSurname, surname),
  ]);

  /// Filtre client-side puis mappe en résumés (ordre du DAO préservé).
  static List<EnrollmentSummary> project(
    List<LocalEnrollmentListItem> items, {
    String? firstName,
    String? lastName,
    String? surname,
    String? dateOfBirth,
  }) {
    final dob = dateOfBirth?.trim() ?? '';
    return items
        .where(
          (i) => _matchesNames(
            i.firstName,
            i.lastName,
            i.surname,
            firstName: firstName,
            lastName: lastName,
            surname: surname,
          ),
        )
        .where((i) => dob.isEmpty || i.dateOfBirth == dob)
        .map(localItemToEnrollmentSummary)
        .toList(growable: false);
  }

  /// Superpose le **vivier N-1** et les **dossiers RE locaux** (année courante) :
  /// chaque candidat est remplacé par son dossier local de même `studentId` s'il
  /// existe (read-your-writes du parcours RE → jamais un candidat déjà réinscrit
  /// affiché comme frais). Puis raffine (nom/surnom/DOB) en préservant l'ordre du
  /// vivier. Les dossiers sans candidat correspondant (hors cohorte du niveau
  /// demandé) sont ignorés : la recherche reste bornée au vivier interrogé.
  static List<EnrollmentSummary> projectReenrollment({
    required List<ReenrollmentCandidate> candidates,
    required List<LocalEnrollmentListItem> localDossiers,
    Map<String, ReenrollmentBatchLine> batchLines = const {},
    String? firstName,
    String? lastName,
    String? surname,
    String? dateOfBirth,
  }) {
    final byStudent = <String, EnrollmentSummary>{};
    final infoOf = <String, ReenrollmentInfo>{};
    final order = <String>[];
    for (final c in candidates) {
      final line = batchLines[c.studentId];
      final info = reenrollmentInfoOf(
        c,
      ).withBatch(line?.status.wire, line?.code);
      byStudent[c.studentId] = reenrollmentCandidateToEnrollmentSummary(
        c,
      ).withReenrollment(info);
      infoOf[c.studentId] = info;
      order.add(c.studentId);
    }
    // `localDossiers` est trié par `updated_at` DESC (getEnrollments) : on ne
    // superpose que le PREMIER dossier rencontré par élève (le plus récent), et
    // seulement tant que l'entrée est encore le candidat brut (id vide) — jamais
    // écrasé par un dossier plus ancien du même élève.
    for (final d in localDossiers) {
      final current = byStudent[d.studentId];
      if (current != null && current.enrollmentId.isEmpty) {
        // Le dossier local garde ce que la cohorte dit de l'élève : ses
        // arriérés N-1 restent visibles une fois la réinscription commencée
        // (R20).
        byStudent[d.studentId] = localItemToEnrollmentSummary(
          d,
        ).withReenrollment(infoOf[d.studentId]);
      }
    }
    final dob = dateOfBirth?.trim() ?? '';
    return order
        .map((id) => byStudent[id]!)
        .where(
          (s) => _matchesNames(
            s.student.firstName,
            s.student.lastName,
            s.student.surname,
            firstName: firstName,
            lastName: lastName,
            surname: surname,
          ),
        )
        .where((s) => dob.isEmpty || s.student.dateOfBirth == dob)
        .toList(growable: false);
  }

  /// Superpose le **vivier de pré-inscription** et les **dossiers PRE locaux**
  /// (année courante) : chaque candidat est remplacé par son dossier local de
  /// même **id exact** s'il existe (contrairement à RE, dédup par `studentId` :
  /// ici `preEnrollmentId == enrollmentId` dès le seed, pas besoin de passer
  /// par l'élève). Puis raffine (nom/surnom/DOB) en préservant l'ordre du
  /// vivier. Les dossiers sans candidat correspondant sont ignorés.
  static List<EnrollmentSummary> projectPreEnrollment({
    required List<PreEnrollmentCandidate> candidates,
    required List<LocalEnrollmentListItem> localDossiers,
    String? firstName,
    String? lastName,
    String? surname,
    String? dateOfBirth,
  }) {
    final byId = <String, EnrollmentSummary>{};
    final order = <String>[];
    for (final c in candidates) {
      byId[c.id] = preEnrollmentCandidateToEnrollmentSummary(c);
      order.add(c.id);
    }
    // `localDossiers` est trié par `updated_at` DESC (getEnrollments) : on ne
    // superpose que le PREMIER dossier rencontré par id (le plus récent), et
    // seulement tant que l'entrée est encore le candidat brut (id vide) —
    // jamais écrasé par un dossier plus ancien.
    for (final d in localDossiers) {
      final current = byId[d.enrollmentId];
      if (current != null && current.enrollmentId.isEmpty) {
        byId[d.enrollmentId] = localItemToEnrollmentSummary(d);
      }
    }
    final dob = dateOfBirth?.trim() ?? '';
    return order
        .map((id) => byId[id]!)
        .where(
          (s) => _matchesNames(
            s.student.firstName,
            s.student.lastName,
            s.student.surname,
            firstName: firstName,
            lastName: lastName,
            surname: surname,
          ),
        )
        .where((s) => dob.isEmpty || s.student.dateOfBirth == dob)
        .toList(growable: false);
  }

  /// Ordonne un corpus **entier** par Nom → Post-nom → Prénom, avant toute
  /// pagination.
  ///
  /// C'est le cœur du correctif : le moteur de liste paginait *avant* que le
  /// widget ne trie, si bien que chaque page réamorçait l'alphabet sur ses dix
  /// lignes et qu'un « A » pouvait dormir en page 7. Trier le corpus ici rend
  /// l'ordre global, et la page découpée ensuite est enfin la bonne.
  ///
  /// Délibérément **hors** de [project] : le Contrôle des frais projette avec
  /// [project] puis impose son propre ordre — le taux de paiement croissant,
  /// qui EST sa priorité de relance. Trier dans [project] le lui écraserait
  /// pour rien, et brouillerait une intention métier explicite.
  ///
  /// Ne trie jamais la liste des dossiers locaux passée à
  /// [projectReenrollment] / [projectPreEnrollment] : leur superposition
  /// read-your-writes retient « le PREMIER dossier rencontré », et dépend donc
  /// de l'ordre `updated_at DESC` du DAO. Seule la **sortie** s'ordonne.
  static List<EnrollmentSummary> sortByName(List<EnrollmentSummary> summaries) {
    return [...summaries]..sort(
      PersonNameComparator.by<EnrollmentSummary>(
        lastName: (s) => s.student.lastName,
        surname: (s) => s.student.surname,
        firstName: (s) => s.student.firstName,
        id: (s) => s.student.id,
      ),
    );
  }

  /// Les lignes à montrer : sans les élèves désactivés quand on les masque.
  /// Masqués, ils restent inscrits.
  static List<EnrollmentSummary> visible(
    List<EnrollmentSummary> all, {
    required bool showSuspended,
  }) => showSuspended
      ? all
      : [
          for (final s in all)
            if (!s.isSuspended) s,
        ];

  /// Découpe la page [page] (bornée) d'une liste déjà filtrée/projetée.
  ///
  /// Le bornage lui-même vit dans [ClientSidePaginator] : le Contrôle des frais
  /// pagine ses propres lignes de la même façon, et les deux pièges (liste vide
  /// → `clamp` invalide, taille nulle → division par zéro) ne doivent être
  /// résolus qu'une fois.
  static EnrollmentLocalPage paginate(
    List<EnrollmentSummary> all, {
    required int page,
    required int size,
  }) {
    final result = ClientSidePaginator.paginate(all, page: page, size: size);
    return EnrollmentLocalPage(
      content: result.content,
      page: result.page,
      size: result.size,
      totalElements: result.totalElements,
      totalPages: result.totalPages,
    );
  }
}
