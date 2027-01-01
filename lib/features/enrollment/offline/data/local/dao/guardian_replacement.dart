import 'package:school_app_flutter/core/helpers/phone_number_format.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_dao_support.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/sync/enrollment_sync_models.dart';
import 'package:sqflite_common/sqlite_api.dart';

/// Corps partagé du remplacement des tuteurs d'un élève : étape Tuteurs et
/// semis du brouillon (`EnrollmentDraftDao`), enregistrement du dossier v2
/// (`DossierSaveDao`). À appeler dans une transaction : une exception levée
/// (contradiction, numéro déjà pris) l'annule entière.
Future<void> replaceStudentGuardiansIn(
  DatabaseExecutor txn,
  String studentId,
  List<ParentDraft> parents, {
  required bool enforcePhoneUniqueness,
}) async {
  // Au plus un désigné, vérifié AVANT d'écrire quoi que ce soit — pour la
  // raison détaillée sur [AmbiguousEmergencyContactException] : sous
  // `INSERT OR REPLACE`, l'index unique partiel ne refuserait pas la seconde
  // désignation, il ferait disparaître le lien de la première.
  final designatedCount = parents
      .where((draft) => draft.emergencyContact == true)
      .length;
  if (designatedCount > 1) {
    throw AmbiguousEmergencyContactException(studentId, designatedCount);
  }

  // Tuteur principal, R13 et R14 : contradictions internes à la saisie,
  // refusées avant toute écriture (sous `INSERT OR REPLACE`, l'index
  // partiel du tuteur principal supprimerait le lien en conflit).
  // Le semis RE/PRE (sans garde téléphone) garde sa dédup fratrie
  // silencieuse : seule l'étape Tuteurs se voit opposer R13/R14.
  _checkGuardianContradictions(parents, inputGuards: enforcePhoneUniqueness);

  // **Lu AVANT la purge.** Ce remplacement efface tous les liens de l'élève
  // pour les réécrire : sans cette photo, un draft qui ne dit rien du contact
  // d'urgence (`null`) effacerait la désignation en place à chaque passage
  // sur l'étape Tuteurs. « Ne rien dire » doit valoir « ne touche à rien »
  // ici comme sur le fil.
  final previousLinks = await txn.query(
    'student_parent',
    columns: const ['parent_id', 'emergency_contact', 'primary_guardian'],
    where: 'student_id = ?',
    whereArgs: [studentId],
  );
  final previousDesignation = <String, bool>{
    for (final link in previousLinks)
      link['parent_id'] as String:
          (link['emergency_contact'] as int? ?? 0) != 0,
  };
  final previousPrimary = <String, bool>{
    for (final link in previousLinks)
      link['parent_id'] as String: (link['primary_guardian'] as int? ?? 0) != 0,
  };

  // **Lue AVANT la purge, elle aussi**, et pour une raison voisine : c'est la
  // seule clé qui reste à un tuteur SANS NUMÉRO (v45). Interrogée après le
  // `delete`, elle ne verrait plus aucun tuteur, la règle de nom ne
  // rapprocherait jamais rien, et chaque passage sur l'étape Tuteurs
  // recréerait une fiche.
  final studentGuardians = [
    for (final row in await txn.rawQuery(
      'SELECT p.id, p.first_name, p.last_name, p.surname, p.phone_number '
      '  FROM student_parent sp '
      '  JOIN parents p ON p.id = sp.parent_id '
      ' WHERE sp.student_id = ?',
      [studentId],
    ))
      StudentGuardianSnapshot(
        id: row['id'] as String,
        firstName: (row['first_name'] as String?) ?? '',
        lastName: (row['last_name'] as String?) ?? '',
        surname: row['surname'] as String?,
        phoneNumber: row['phone_number'] as String?,
      ),
  ];

  await txn.delete(
    'student_parent',
    where: 'student_id = ?',
    whereArgs: [studentId],
  );
  final primaryChosen = parents.any((d) => d.primaryGuardian == true);
  for (final draft in parents) {
    final resolvedId = enforcePhoneUniqueness
        ? await upsertDraftGuardianParent(
            txn,
            draft.parent,
            linkedToExisting: draft.linkedToExisting,
            asDraft: true,
            secondaryPhones: draft.secondaryPhones,
          )
        : await upsertParentByPhone(
            txn,
            draft.parent,
            asDraft: true,
            studentGuardians: studentGuardians,
          );
    final designated =
        draft.emergencyContact ?? previousDesignation[resolvedId] ?? false;
    // Un `true` explicite ailleurs démote ce tuteur ; `null` garde ce qui
    // était en base, sauf si un autre vient d'être désigné.
    final primary = switch (draft.primaryGuardian) {
      final bool flag => flag,
      null => !primaryChosen && (previousPrimary[resolvedId] ?? false),
    };
    await txn.insert('student_parent', {
      'student_id': studentId,
      'parent_id': resolvedId,
      'relationship_type': draft.relationshipType,
      'emergency_contact': designated ? 1 : 0,
      'primary_guardian': primary ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

/// R13 entre deux tuteurs d'un même élève, R14 (même fiche deux fois) et
/// « au plus un tuteur principal ».
void _checkGuardianContradictions(
  List<ParentDraft> parents, {
  required bool inputGuards,
}) {
  if (parents.where((d) => d.primaryGuardian == true).length > 1) {
    throw const GuardianInputContradictionException(
      GuardianInputContradictionException.multiplePrimary,
    );
  }
  if (!inputGuards) return;
  final ids = <String>{};
  for (final draft in parents) {
    if (!ids.add(draft.parent.id)) {
      throw const GuardianInputContradictionException(
        GuardianInputContradictionException.duplicateGuardian,
      );
    }
  }
  final seen = <String>[];
  for (final draft in parents) {
    final own = <String>[];
    for (final raw in [draft.parent.phoneNumber, ...draft.secondaryPhones]) {
      final phone = raw?.trim() ?? '';
      if (phone.isEmpty) continue;
      if (seen.any((other) => PhoneNumberFormat.sameNumber(other, phone))) {
        throw GuardianInputContradictionException(
          GuardianInputContradictionException.sharedPhone,
          phone: phone,
        );
      }
      own.add(phone);
    }
    seen.addAll(own);
  }
}

/// Les tuteurs liés à [studentId], projetés pour l'agrégat d'outbox ; un
/// tuteur encore DRAFT passe PENDING_SYNC dans la même transaction (il part
/// avec ce push). Partagé par la confirmation du brouillon et
/// l'enregistrement du dossier v2.
Future<List<ParentPayload>> aggregateParentsIn(
  DatabaseExecutor txn,
  String studentId,
) async {
  final linkRows = await txn.query(
    'student_parent',
    where: 'student_id = ?',
    whereArgs: [studentId],
  );
  final parents = <ParentPayload>[];
  for (final link in linkRows) {
    final pRows = await txn.query(
      'parents',
      where: 'id = ?',
      whereArgs: [link['parent_id']],
      limit: 1,
    );
    if (pRows.isEmpty) continue;
    final parent = ParentLocalModel.fromMap(pRows.first);
    if (parent.syncStatus == SyncState.draft.dbValue) {
      await txn.update(
        'parents',
        {'sync_status': SyncState.pendingSync.dbValue},
        where: 'id = ?',
        whereArgs: [parent.id],
      );
    }
    parents.add(
      ParentPayload(
        clientId: parent.id,
        firstName: parent.firstName,
        lastName: parent.lastName,
        surname: parent.surname,
        phoneNumber: parent.phoneNumber,
        email: parent.email,
        relationshipType: (link['relationship_type'] as String?) ?? 'OTHER',
        // **La base est projetée telle quelle : `1 → true`, `0 → false`.**
        //
        // Elle ne distingue pas « jamais désigné » de « désignation
        // retirée » — les deux valent 0 — et une projection en `true` ou
        // rien perdait donc le retrait au dernier saut avant le fil : la
        // case décochée à l'écran, le lien local à 0, et le serveur qui
        // garde son désigné jusqu'à ce que le pull suivant le remette.
        //
        // Envoyer `false` ne risque pas d'écraser une désignation faite
        // ailleurs : l'agrégat porte la liste COMPLÈTE des tuteurs de
        // l'élève, c'est une image entière, pas une retouche partielle.
        // Le tri-état reste utile en amont — `ParentDraft.emergencyContact`
        // à `null` veut dire « cette étape n'en parle pas » et laisse la
        // valeur en base intacte — mais ici, la base a déjà tranché.
        emergencyContact: (link['emergency_contact'] as int? ?? 0) != 0,
        secondaryPhones: await secondaryPhonesOf(txn, parent.id),
        primaryGuardian: (link['primary_guardian'] as int? ?? 0) != 0,
      ),
    );
  }
  return parents;
}
