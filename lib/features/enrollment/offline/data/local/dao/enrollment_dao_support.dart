import 'dart:convert';

import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/rules/annual_matriculation_number.dart';
import 'package:school_app_flutter/core/database/phone_number_sql.dart';
import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/offline/outbox_dao.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_models.dart';

/// Primitives partagées par l'écriture Inscription (wizard draft/finalize M1) :
/// résolution des tuteurs, projection des payloads et
/// mise en file de l'agrégat outbox. Regroupées ici pour éviter la duplication
/// dans `EnrollmentDraftDao` (confirmation one-shot retirée à l'étape c).

/// Draft d'un tuteur à confirmer : le modèle (id provisoire) + le lien de parenté.
class ParentDraft {
  final ParentLocalModel parent;
  final String relationshipType; // valeur API SCREAMING_SNAKE

  /// true si ce tuteur référence une fiche `parents` RÉELLE déjà en base
  /// (choisie via "Rechercher un parent") — pilote `upsertDraftGuardianParent`
  /// (défaut false : chemin historique RE/PRE via `upsertParentByPhone`,
  /// inchangé).
  final bool linkedToExisting;

  /// Désignation « contact d'urgence » **telle que l'écran la dit** : `true`
  /// désigne, `false` retire, `null` ne dit rien — et « ne rien dire » n'est
  /// pas « non ». Le remplacement des tuteurs efface puis réécrit tous les
  /// liens de l'élève ; sans ce troisième état, chaque passage sur l'étape
  /// Tuteurs effacerait une désignation posée ailleurs (cf.
  /// `_replaceParentsIn`).
  final bool? emergencyContact;

  /// Numéros secondaires (R11), E.164, au plus 2. Ne valent que pour une
  /// fiche réécrite : une fiche rattachée n'est jamais touchée.
  final List<String> secondaryPhones;

  /// Tuteur principal de l'élève ; tri-état comme [emergencyContact].
  final bool? primaryGuardian;

  const ParentDraft({
    required this.parent,
    required this.relationshipType,
    this.linkedToExisting = false,
    this.emergencyContact,
    this.secondaryPhones = const [],
    this.primaryGuardian,
  });
}

/// Id du tuteur portant [rawPhone], quelle que soit l'écriture du numéro en
/// base — `null` si aucun.
///
/// Deux temps, parce qu'aucun des deux ne suffit seul : SQL pré-filtre sur
/// les derniers chiffres (tolérant aux séparateurs et à l'indicatif), Dart
/// tranche sur la forme canonique (qui, elle, distingue `+242…` de `+243…`).
/// Un numéro vide ne rapproche jamais : deux tuteurs sans téléphone ne sont
/// pas la même personne.
Future<String?> findParentIdByPhone(
  DatabaseExecutor txn,
  String? rawPhone, {
  String? excludedId,
  String? whereSuffix,
  List<Object?> suffixArgs = const [],
}) async {
  final key = PhoneNumberSql.matchKeyOf(rawPhone ?? '');
  // Un numéro absent ne rapproche RIEN, et cette ligne est ce qui l'empêche.
  // Sans elle, la clé vide s'égalerait elle-même et tous les tuteurs sans numéro
  // fusionneraient dans une seule fiche — le scénario que la V117 serveur décrit
  // comme le pire des trois, parce qu'à l'intérieur d'une école « ça marche ».
  if (key.isEmpty) return null;

  final rows = await txn.rawQuery(
    'SELECT id, phone_number FROM parents WHERE '
    '${whereSuffix == null ? '' : '$whereSuffix AND '}'
    '${PhoneNumberSql.matchKey('phone_number')} = ?'
    '${excludedId == null ? '' : ' AND id != ?'} LIMIT 10',
    [...suffixArgs, key, ?excludedId],
  );

  for (final row in rows) {
    final candidate = (row['phone_number'] as String?) ?? '';
    if (PhoneNumberFormat.sameNumber(candidate, rawPhone ?? '')) {
      return row['id'] as String;
    }
  }

  // R13 : un numéro SECONDAIRE appartient aussi à son tuteur (v91). Même
  // doctrine en deux temps : pré-filtre SQL sur la clé, verdict Dart sur la
  // forme canonique complète (+242 ≠ +243).
  final secondaryRows = await txn.rawQuery(
    'SELECT sp.parent_id AS id, sp.e164 AS e164 '
    '  FROM parent_secondary_phones sp JOIN parents ON parents.id = sp.parent_id '
    ' WHERE ${whereSuffix == null ? '' : '$whereSuffix AND '}'
    '${PhoneNumberSql.matchKey('sp.e164')} = ?'
    '${excludedId == null ? '' : ' AND sp.parent_id != ?'} LIMIT 10',
    [...suffixArgs, key, ?excludedId],
  );
  for (final row in secondaryRows) {
    if (PhoneNumberFormat.sameNumber(
      (row['e164'] as String?) ?? '',
      rawPhone ?? '',
    )) {
      return row['id'] as String;
    }
  }
  return null;
}

/// Numéros secondaires de [parentId], dans l'ordre de saisie.
Future<List<String>> secondaryPhonesOf(
  DatabaseExecutor txn,
  String parentId,
) async => [
  for (final row in await txn.query(
    'parent_secondary_phones',
    columns: const ['e164'],
    where: 'parent_id = ?',
    whereArgs: [parentId],
    orderBy: 'position',
  ))
    row['e164'] as String,
];

/// Remplace les numéros secondaires de [parentId] (au plus 2, R11). Un numéro
/// égal au principal ou répété n'est écrit qu'une fois, et jamais en double
/// du principal.
Future<void> replaceSecondaryPhones(
  DatabaseExecutor txn,
  String parentId,
  List<String> phones, {
  String? primary,
}) async {
  await txn.delete(
    'parent_secondary_phones',
    where: 'parent_id = ?',
    whereArgs: [parentId],
  );
  final kept = <String>[];
  for (final raw in phones) {
    final value = raw.trim();
    if (value.isEmpty) continue;
    if (primary != null && PhoneNumberFormat.sameNumber(value, primary)) {
      continue;
    }
    if (kept.any((k) => PhoneNumberFormat.sameNumber(k, value))) continue;
    kept.add(value);
    if (kept.length == maxSecondaryPhones) break;
  }
  for (var i = 0; i < kept.length; i++) {
    await txn.insert('parent_secondary_phones', {
      'parent_id': parentId,
      'e164': kept[i],
      'position': i + 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

/// Retire [phone] d'un tuteur, principal ou secondaire. Le principal retiré,
/// le premier secondaire monte (R11) ; sans secondaire, le tuteur n'a plus de
/// numéro.
Future<void> removeParentPhone(
  DatabaseExecutor txn,
  String parentId,
  String phone,
) async {
  final rows = await txn.query(
    'parents',
    columns: const ['phone_number'],
    where: 'id = ?',
    whereArgs: [parentId],
    limit: 1,
  );
  if (rows.isEmpty) return;
  final secondaries = await secondaryPhonesOf(txn, parentId);
  final primary = rows.first['phone_number'] as String?;
  final remaining = [
    for (final s in secondaries)
      if (!PhoneNumberFormat.sameNumber(s, phone)) s,
  ];
  if (primary != null && PhoneNumberFormat.sameNumber(primary, phone)) {
    final promoted = remaining.isEmpty ? null : remaining.removeAt(0);
    await txn.update(
      'parents',
      {'phone_number': promoted},
      where: 'id = ?',
      whereArgs: [parentId],
    );
    await replaceSecondaryPhones(txn, parentId, remaining, primary: promoted);
    return;
  }
  await replaceSecondaryPhones(txn, parentId, remaining, primary: primary);
}

/// R11 : trois numéros par tuteur, dont un principal — donc deux secondaires.
const int maxSecondaryPhones = 2;

/// Un tuteur déjà rattaché à un élève, photographié **avant** la purge des
/// liens `student_parent`.
///
/// La photo est indispensable : `replaceDraftGuardians` efface tous les liens de
/// l'élève avant de les réécrire, donc une requête posée pendant la boucle ne
/// verrait plus personne — et la règle de rapprochement par nom ne rapprocherait
/// jamais rien, recréant un doublon à chaque passage sur l'étape Tuteurs.
class StudentGuardianSnapshot {
  final String id;
  final String firstName;
  final String lastName;
  final String? surname;
  final String? phoneNumber;

  const StudentGuardianSnapshot({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.surname,
    this.phoneNumber,
  });
}

/// Le tuteur SANS NUMÉRO déjà rattaché à cet élève et portant exactement ce
/// nom — `null` si aucun.
///
/// Miroir du `GuardianMatcher` serveur (V117), et il doit le rester : deux
/// écritures de la même règle divergeraient, et la divergence prendrait la forme
/// la plus trompeuse qui soit — un tuteur réutilisé ici, recréé là-bas, ou
/// l'inverse.
///
/// **Ce que la règle refuse de faire : traverser les dossiers.** Le téléphone
/// prouvait qu'un tuteur de deux fratries était la même personne ; son absence
/// ne prouve plus rien, et deux homonymes sans numéro dans deux familles ne sont
/// rapprochés par rien. Conséquence assumée : un tuteur sans numéro n'est jamais
/// partagé avec la fratrie.
///
/// Comparaison sur le nom tel qu'il est **écrit**, aux espaces et à la casse
/// près. Ni phonétique, ni distance d'édition : un rapprochement approximatif
/// fusionnerait deux personnes réelles sur une ressemblance, pour un coût sans
/// commune mesure avec celui du doublon qu'il éviterait — et irréversible une
/// fois les dossiers mêlés.
String? findGuardianWithoutPhone(
  List<StudentGuardianSnapshot> guardians,
  ParentLocalModel p,
) {
  for (final guardian in guardians) {
    if (_hasText(guardian.phoneNumber)) continue;
    if (_sameName(guardian.firstName, p.firstName) &&
        _sameName(guardian.lastName, p.lastName) &&
        _sameName(guardian.surname, p.surname)) {
      return guardian.id;
    }
  }
  return null;
}

/// Absent et vide sont la même chose, sans quoi un tuteur créé sans post-nom ne
/// se reconnaîtrait pas dans le même tuteur re-saisi avec un post-nom vide.
bool _sameName(String? left, String? right) =>
    _comparable(left) == _comparable(right);

String? _comparable(String? value) =>
    _hasText(value) ? value!.trim().toLowerCase() : null;

bool _hasText(String? value) => value != null && value.trim().isNotEmpty;

/// Get-or-create local d'un parent par `phone_number` (dédup fratrie sur la
/// tablette). Renvoie l'id résolu (existant réutilisé, ou provisoire inséré).
///
/// [asDraft] : un parent NOUVEAU naît en `DRAFT` (au lieu du défaut
/// `PENDING_SYNC` du modèle) ; un parent existant n'a que ses champs rafraîchis
/// et n'est **jamais rétrogradé** (sync_status intact) quel que soit [asDraft].
/// [studentGuardians] : les tuteurs déjà rattachés à l'élève, photographiés
/// AVANT la purge des liens. Ils ne servent qu'au tuteur SANS numéro — celui
/// qui n'a plus de clé — et à lui seul : avec un numéro, le get-or-create par
/// téléphone est inchangé, et reste global à la tablette.
Future<String> upsertParentByPhone(
  DatabaseExecutor txn,
  ParentLocalModel p, {
  required bool asDraft,
  List<StudentGuardianSnapshot> studentGuardians = const [],
}) async {
  // Rapprochement insensible au format d'écriture : une fiche héritée
  // ("0816939060") et la saisie du jour ("+243816939060") désignent le même
  // tuteur, sans quoi la dédup fratrie créerait un doublon.
  //
  // Sans numéro, ce chemin ne rapproche rien (clé vide) et insérerait donc une
  // fiche neuve À CHAQUE REJEU. La règle de nom, bornée au dossier de l'élève,
  // est ce qui rend le rejeu idempotent sans jamais partager entre fratries.
  final existingId =
      await findParentIdByPhone(txn, p.phoneNumber) ??
      (_hasText(p.phoneNumber)
          ? null
          : findGuardianWithoutPhone(studentGuardians, p));
  if (existingId != null) {
    final id = existingId;
    await txn.update(
      'parents',
      {
        'first_name': p.firstName,
        'last_name': p.lastName,
        'surname': p.surname,
        'email': p.email,
        'updated_at': p.updatedAt,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return id;
  }
  final map = p.toMap();
  if (asDraft) map['sync_status'] = SyncState.draft.dbValue;
  await txn.insert(
    'parents',
    map,
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
  return p.id;
}

/// Levée par [upsertDraftGuardianParent] quand le téléphone appartient déjà
/// à un AUTRE parent local (id différent).
class ParentPhoneConflictException implements Exception {
  final String phoneNumber;
  final String existingParentId;
  const ParentPhoneConflictException(this.phoneNumber, this.existingParentId);
}

/// Contradiction interne à une saisie de tuteurs (R13, R14, tuteur principal),
/// levée AVANT toute écriture — miroir local des 422 du serveur
/// (`PHONE_SHARED_BETWEEN_GUARDIANS`, `DUPLICATE_GUARDIAN_IN_DOSSIER`,
/// `MULTIPLE_PRIMARY_GUARDIANS`). Rien à arbitrer : l'écran doit corriger.
class GuardianInputContradictionException implements Exception {
  final String code;
  final String? phone;
  const GuardianInputContradictionException(this.code, {this.phone});

  static const sharedPhone = 'PHONE_SHARED_BETWEEN_GUARDIANS';
  static const duplicateGuardian = 'DUPLICATE_GUARDIAN_IN_DOSSIER';
  static const multiplePrimary = 'MULTIPLE_PRIMARY_GUARDIANS';

  @override
  String toString() => 'GuardianInputContradictionException($code)';
}

/// Deux tuteurs désignés contact d'urgence pour le même élève.
///
/// Levée **avant toute écriture**, et non laissée à l'index unique partiel :
/// les liens `student_parent` s'écrivent en `INSERT OR REPLACE` (clé composée
/// élève+tuteur), et sous ce mode SQLite **supprime la ligne en conflit** au
/// lieu de refuser. Le filet deviendrait alors un destructeur silencieux — le
/// tuteur précédemment désigné disparaîtrait du dossier, pas seulement son
/// drapeau.
///
/// Miroir local du `422 AMBIGUOUS_EMERGENCY_CONTACT` du serveur, et même
/// doctrine : ce n'est pas un conflit entre deux postes mais une contradiction
/// interne à une seule saisie. Rien à arbitrer, rien à rejouer — l'écran doit
/// la corriger.
class AmbiguousEmergencyContactException implements Exception {
  final String studentId;
  final int designatedCount;
  const AmbiguousEmergencyContactException(
    this.studentId,
    this.designatedCount,
  );

  @override
  String toString() =>
      'AmbiguousEmergencyContactException(student: $studentId, '
      'désignés: $designatedCount)';
}

/// Upsert d'un tuteur de l'étape Tuteurs — id fixé par l'UI, jamais généré
/// ici. Distinct de [upsertParentByPhone] (dédup fratrie RE/PRE, INCHANGÉ) :
/// - [linkedToExisting] = true ET la fiche existe encore : elle n'est PAS
///   réécrite, l'id est renvoyé tel quel ;
/// - [linkedToExisting] = true MAIS la fiche a disparu entre la sélection
///   (popin de recherche) et cette écriture (ex. remap/suppression par
///   `EnrollmentAckDao` si un ACK réseau concurrent est arrivé entretemps —
///   `student_parent` n'a aucune contrainte FOREIGN KEY, un lien vers un id
///   disparu serait donc ignoré SILENCIEUSEMENT à la lecture, faisant
///   disparaître le tuteur sans erreur) : on retombe sur le chemin normal
///   ci-dessous, qui RECRÉE la fiche avec les données déjà capturées côté UI
///   plutôt que de perdre le rattachement ;
/// - sinon (nouvelle saisie, jamais liée) : vérifie qu'AUCUN AUTRE parent
///   (id différent) ne porte déjà ce téléphone (throw
///   [ParentPhoneConflictException] sinon), puis upsert PAR ID (update si la
///   ligne existe déjà — re-sauvegarde de la même ligne UI —, sinon insert
///   neuve).
Future<String> upsertDraftGuardianParent(
  DatabaseExecutor txn,
  ParentLocalModel p, {
  required bool linkedToExisting,
  required bool asDraft,
  List<String> secondaryPhones = const [],
}) async {
  if (linkedToExisting) {
    final linkedRow = await txn.query(
      'parents',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [p.id],
      limit: 1,
    );
    if (linkedRow.isNotEmpty) return p.id;
    // Fiche disparue : ne PAS renvoyer un id fantôme, tomber dans le chemin
    // normal (conflit + upsert) pour la recréer.
  }

  // Comparaison normalisée (indicatif, 0 du plan national et séparateurs
  // ignorés) : un même numéro saisi "+243 111 222 333", "0111222333" puis
  // "+243111222333" ne doit pas échapper à la garde d'unicité pour une
  // simple différence de mise en forme. La valeur STOCKÉE n'est jamais
  // modifiée, seule la comparaison l'est — s'applique aussi aux lignes
  // historiques déjà en base.
  //
  // Un tuteur SANS numéro ne déclenche jamais ce conflit : `findParentIdByPhone`
  // rend `null` sur une clé vide. C'est voulu — « ce numéro appartient déjà à un
  // autre tuteur » posé sur deux fiches qui n'ont pas de numéro serait
  // incompréhensible, et l'écran n'aurait rien à corriger. Ce chemin-là upsert
  // PAR ID, fixé par l'UI : son idempotence ne dépend pas du téléphone.
  for (final phone in [p.phoneNumber, ...secondaryPhones]) {
    final conflictId = await findParentIdByPhone(txn, phone, excludedId: p.id);
    if (conflictId != null) {
      throw ParentPhoneConflictException(phone ?? '', conflictId);
    }
  }

  final existing = await txn.query(
    'parents',
    columns: ['id'],
    where: 'id = ?',
    whereArgs: [p.id],
    limit: 1,
  );
  if (existing.isNotEmpty) {
    await txn.update(
      'parents',
      {
        'first_name': p.firstName,
        'last_name': p.lastName,
        'surname': p.surname,
        'phone_number': p.phoneNumber,
        'email': p.email,
        'updated_at': p.updatedAt,
      },
      where: 'id = ?',
      whereArgs: [p.id],
    );
    await replaceSecondaryPhones(
      txn,
      p.id,
      secondaryPhones,
      primary: p.phoneNumber,
    );
    return p.id;
  }
  final map = p.toMap();
  if (asDraft) map['sync_status'] = SyncState.draft.dbValue;
  await txn.insert(
    'parents',
    map,
    conflictAlgorithm: ConflictAlgorithm.replace,
  );
  await replaceSecondaryPhones(
    txn,
    p.id,
    secondaryPhones,
    primary: p.phoneNumber,
  );
  return p.id;
}

/// Projette un `StudentLocalModel` en payload d'agrégat (pas de matricule/email
/// : générés serveur ; les null textuels sont normalisés en chaîne vide).
StudentPayload studentPayloadOf(StudentLocalModel s) => StudentPayload(
  id: s.id,
  firstName: s.firstName,
  lastName: s.lastName,
  surname: s.surname ?? '',
  gender: s.gender,
  dateOfBirth: s.dateOfBirth,
  birthPlace: s.birthPlace ?? '',
  nationality: s.nationality ?? '',
  city: s.city,
  district: s.district,
  municipality: s.municipality,
  neighborhood: s.neighborhood,
  address: s.address,
);

/// Projette un `EnrollmentLocalModel` en payload d'agrégat.
///
/// [reductionCodes] vient d'une table à part (`enrollment_reductions`) et non
/// de la ligne : il est donc passé, pas dérivé.
EnrollmentPayload enrollmentPayloadOf(
  EnrollmentLocalModel e, {
  List<String> reductionCodes = const [],
}) => EnrollmentPayload(
  id: e.id,
  enrollmentType: e.enrollmentType,
  status: e.status,
  academicYearId: e.academicYearId,
  schoolLevelId: e.schoolLevelId,
  schoolLevelGroupId: e.schoolLevelGroupId,
  enrollmentDate: e.enrollmentDate,
  sourceRef: e.sourceRef,
  previousSchoolName: e.previousSchoolName,
  previousAcademicYear: e.previousAcademicYear,
  previousSchoolLevelGroup: e.previousSchoolLevelGroup,
  previousSchoolLevel: e.previousSchoolLevel,
  previousRate: e.previousRate,
  previousRank: e.previousRank,
  validatedPreviousYear: e.validatedPreviousYear,
  formerStudent: e.formerStudent,
  medicalNotes: e.medicalNotes,
  transferReason: e.transferReason,
  cancellationReason: e.cancellationReason,
  reductionCodes: reductionCodes,
  recordedAt: e.recordedAt,
  firstSchooling: e.firstSchooling,
  confirmedNotDuplicate: e.confirmedNotDuplicate ? true : null,
);

/// Enfile **une** entrée outbox = l'agrégat inscription figé (student +
/// enrollment + parents). `aggregate_id = enrollment.id` (clé d'idempotence).
Future<void> enqueueEnrollmentAggregate(
  DatabaseExecutor txn, {
  required EnrollmentLocalModel enrollment,
  required StudentLocalModel student,
  required List<ParentPayload> parents,
  required bool emitDocument,
  required String outboxEntryId,
  required int nowMs,
  String? schoolId,
  String? authorId,
}) async {
  // Les réductions déclarées au guichet (ADR-021 V1) sont FIGÉES ICI, dans la
  // même transaction que l'enfilage : la commande d'outbox est un instantané,
  // et une relecture au moment du push renverrait ce que l'écran affiche
  // aujourd'hui plutôt que ce que le guichet a déclaré ce jour-là.
  final reductionRows = await txn.query(
    'enrollment_reductions',
    columns: ['reduction_code'],
    where: 'enrollment_id = ?',
    whereArgs: [enrollment.id],
    orderBy: 'reduction_code',
  );

  final command = EnrollmentCommand(
    enrollment: enrollmentPayloadOf(
      enrollment,
      reductionCodes: [
        for (final row in reductionRows) row['reduction_code'] as String,
      ],
    ),
    student: studentPayloadOf(student),
    parents: parents,
    emitDocument: emitDocument,
    authorId: authorId,
    // L'instant de cet enregistrement local : celui de l'entrée d'outbox.
    clientUpdatedAt: DateTime.fromMillisecondsSinceEpoch(
      nowMs,
      isUtc: true,
    ).toIso8601String(),
  );
  final entry = OutboxEntry(
    id: outboxEntryId,
    aggregateType: 'ENROLLMENT',
    aggregateId: enrollment.id,
    operation: OutboxOperation.create,
    payload: jsonEncode(command.toJson()),
    schoolId: schoolId,
    createdAt: nowMs,
  );
  await OutboxDao(txn).enqueue(entry);
}

/// Le matricule de l'année d'une inscription, composé ici : le serveur ne le
/// rend pas dans son accusé, il ne descendrait qu'à la synchronisation
/// suivante. `null` = pas composable, la valeur connue reste.
Future<String?> annualMatriculationIn(
  DatabaseExecutor txn, {
  required String? classic,
  required String? schoolLevelId,
}) async {
  if (classic == null || schoolLevelId == null) return null;
  final rows = await txn.query(
    'ref_school_levels',
    columns: ['catalog_level_code'],
    where: 'id = ?',
    whereArgs: [schoolLevelId],
    limit: 1,
  );
  if (rows.isEmpty) return null;
  return AnnualMatriculationNumber.compose(
    classic,
    rows.first['catalog_level_code'] as String?,
  );
}
