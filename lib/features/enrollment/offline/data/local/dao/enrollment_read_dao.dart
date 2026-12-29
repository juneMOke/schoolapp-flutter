import 'package:school_app_flutter/features/classes/data/datasources/offline/composed_classroom_sql.dart';
import 'package:school_app_flutter/core/database/projections/enrollment_suspension_sql.dart';
import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/dao/enrollment_dao_support.dart';
import 'package:school_app_flutter/core/offline/outbox_dependency_gate.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/review_note.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/offline/data/local/models/enrollment_local_models.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/enrollment_offline_enums.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_entities.dart';

/// Lectures locales du module Inscription (F3 : servies depuis sqflite) :
/// listes / recherches / détail, plus la sonde de dépendance de push
/// `studentEnrollmentDependency` (garde ENROLLMENT→paiement/discipline).
/// Les brouillons (`DRAFT`) du wizard offline **sont listés** (avec leur statut
/// métier, ex. `IN_PROGRESS`) pour être repris depuis le listing ; ils restent
/// exclus du PUSH tant qu'ils ne sont pas finalisés (`DRAFT → PENDING_SYNC`).
class EnrollmentReadDao {
  final Database _db;

  const EnrollmentReadDao(this._db);

  /// Projection commune des listes. Le **niveau est porté par la ligne**
  /// (ids + libellés résolus sur le référentiel) : sans lui, la seule source d'un
  /// niveau à l'affichage serait les critères de la recherche — donc rien du
  /// tout dès qu'on cherche par identité.
  ///
  /// ⚠️ Les deux jointures du référentiel sont **LEFT** à dessein :
  /// `school_level_id` / `school_level_group_id` sont nullables en base (un
  /// brouillon peut ne pas encore avoir de niveau), et `ref_school_levels` /
  /// `ref_school_level_groups` peuvent être vides tant que le pull du
  /// référentiel n'est pas descendu. Une jointure interne ferait alors
  /// **disparaître les dossiers** de toutes les listes.
  ///
  /// La période de désactivation ouverte (au plus une par inscription, index
  /// unique partiel) vient aussi en `LEFT JOIN` : la ligne dit si l'élève est
  /// désactivé, et depuis quand.
  static final String _listSelect =
      '''
    SELECT e.id AS enrollment_id, e.student_id AS student_id,
           e.enrollment_type AS enrollment_type, e.status AS enrollment_status,
           e.enrollment_date AS enrollment_date,
           e.sync_status AS enrollment_sync_status,
           e.school_level_id AS school_level_id,
           e.school_level_group_id AS school_level_group_id,
           sl.name AS school_level_name,
           slg.name AS school_level_group_name,
           s.first_name AS first_name, s.last_name AS last_name,
           s.surname AS surname, s.date_of_birth AS date_of_birth,
           s.birth_place AS birth_place, s.nationality AS nationality,
           s.gender AS gender,
           COALESCE(NULLIF(e.annual_matriculation_number, ''),
                    s.matriculation_number) AS matriculation_number,
           e.academic_year_id AS academic_year_id,
           e.review_note AS review_note,
           es.suspended_at AS suspended_at, es.reason AS suspension_reason,
           s.municipality AS municipality, s.neighborhood AS neighborhood,
           e.previous_school_name AS previous_school_name,
           e.previous_academic_year AS previous_academic_year,
           e.previous_school_level_group AS previous_school_level_group,
           e.previous_school_level AS previous_school_level,
           e.previous_school_level_id AS previous_school_level_id,
           e.previous_rate AS previous_rate,
           e.previous_rank AS previous_rank,
           e.validated_previous_year AS validated_previous_year,
           e.first_schooling AS first_schooling,
           (SELECT GROUP_CONCAT(
                     COALESCE(p.phone_number, '') || COALESCE(
                       (SELECT char(30) || GROUP_CONCAT(x.e164, char(30))
                          FROM parent_secondary_phones x
                         WHERE x.parent_id = p.id), ''),
                     char(31))
              FROM student_parent sp JOIN parents p ON p.id = sp.parent_id
             WHERE sp.student_id = e.student_id) AS guardian_phones,
           (SELECT COUNT(*) FROM student_parent sp
             WHERE sp.student_id = e.student_id) AS guardian_count,
           (SELECT ${composedClassroomSql('cm')} FROM ref_classroom_members cm
             WHERE cm.student_id = e.student_id
               AND cm.academic_year_id = e.academic_year_id
               AND cm.status = 'ACTIVE'
             ORDER BY cm.updated_at DESC LIMIT 1) AS classroom_id,
           (SELECT rc.name FROM ref_classroom_members cm
              JOIN ref_classrooms rc ON rc.id = ${composedClassroomSql('cm')}
             WHERE cm.student_id = e.student_id
               AND cm.academic_year_id = e.academic_year_id
               AND cm.status = 'ACTIVE'
             ORDER BY cm.updated_at DESC LIMIT 1) AS classroom_name
    FROM enrollments e
    JOIN students s ON s.id = e.student_id
    LEFT JOIN ref_school_levels sl ON sl.id = e.school_level_id
    LEFT JOIN ref_school_level_groups slg ON slg.id = e.school_level_group_id
    LEFT JOIN enrollment_suspensions es
      ON es.enrollment_id = e.id AND es.reactivated_at IS NULL
  ''';

  LocalEnrollmentListItem _listItem(Map<String, Object?> r) =>
      LocalEnrollmentListItem(
        enrollmentId: r['enrollment_id'] as String,
        studentId: r['student_id'] as String,
        firstName: r['first_name'] as String,
        lastName: r['last_name'] as String,
        surname: r['surname'] as String?,
        dateOfBirth: r['date_of_birth'] as String,
        gender: OfflineGender.fromApiValue(r['gender'] as String?),
        enrollmentType: EnrollmentType.fromApiValue(
          r['enrollment_type'] as String?,
        ),
        status: OfflineEnrollmentStatus.fromApiValue(
          r['enrollment_status'] as String?,
        ),
        matriculationNumber: r['matriculation_number'] as String?,
        enrollmentDate: r['enrollment_date'] as String,
        schoolLevelId: r['school_level_id'] as String?,
        schoolLevelGroupId: r['school_level_group_id'] as String?,
        schoolLevelName: r['school_level_name'] as String?,
        schoolLevelGroupName: r['school_level_group_name'] as String?,
        syncState: SyncState.fromDbValue(
          r['enrollment_sync_status'] as String?,
        ),
        academicYearId: r['academic_year_id'] as String?,
        suspendedAt: DateTime.tryParse(
          r['suspended_at'] as String? ?? '',
        )?.toLocal(),
        suspensionReason: r['suspension_reason'] as String?,
        dossierGaps: DossierCompleteness.missing(completenessOf(r)),
        classroomId: r['classroom_id'] as String?,
        classroomName: r['classroom_name'] as String?,
        reviewNote: ReviewNote.decode(r['review_note'] as String?),
      );

  /// Entrées de la règle R3 lues sur une ligne de [_listSelect]. Un tuteur
  /// sans numéro compte comme une liste vide : il ne rend pas le dossier
  /// joignable.
  static DossierCompletenessInput completenessOf(Map<String, Object?> r) {
    final phones = (r['guardian_phones'] as String? ?? '').split('\x1F');
    final count = r['guardian_count'] as int? ?? 0;
    return DossierCompletenessInput(
      firstName: r['first_name'] as String?,
      dateOfBirth: r['date_of_birth'] as String?,
      birthPlace: r['birth_place'] as String?,
      nationality: r['nationality'] as String?,
      municipality: r['municipality'] as String?,
      neighborhood: r['neighborhood'] as String?,
      previousYearValues: [
        r['previous_school_name'],
        r['previous_academic_year'],
        r['previous_school_level_group'],
        r['previous_school_level'],
        r['previous_school_level_id'],
        r['previous_rate'],
        r['previous_rank'],
        r['validated_previous_year'],
      ],
      // Q9 (vecteurs v4) : une première scolarisation n'a pas d'année
      // précédente à fournir.
      firstSchooling: (r['first_schooling'] as int? ?? 0) == 1,
      // Un tuteur par segment (séparateur 31), ses numéros séparés par 30 :
      // principal puis secondaires (R11) — tous comptent pour R3.
      guardianPhones: [
        for (var i = 0; i < count; i++)
          [
            if (i < phones.length)
              for (final phone in phones[i].split('\x1E'))
                if (phone.isNotEmpty) phone,
          ],
      ],
    );
  }

  /// Liste des dossiers, optionnellement filtrée par statut métier et/ou année
  /// scolaire. Le filtre `academicYearId` restaure la parité avec le listing
  /// online (scopé à l'année courante) : sans lui, des dossiers d'autres années
  /// de même statut se mélangeraient dès que le pull peuple plusieurs années.
  Future<List<LocalEnrollmentListItem>> getEnrollments({
    String? status,
    String? academicYearId,
    String? enrollmentType,
  }) async {
    // Les brouillons (DRAFT) remontent désormais dans les listes (repris depuis
    // le listing) : aucun filtre sur `sync_status`. Le scope reste le statut
    // métier (`status`) et l'année, comme le listing online. Filtre `type`
    // optionnel : la page Pré-inscriptions le fixe à `PRE_ENROLLMENT` pour ne
    // pas mélanger les dossiers de réinscription (même statut PRE_REGISTERED).
    final clauses = <String>[];
    final args = <Object?>[];
    if (status != null) {
      clauses.add('e.status = ?');
      args.add(status);
    }
    if (academicYearId != null) {
      clauses.add('e.academic_year_id = ?');
      args.add(academicYearId);
    }
    if (enrollmentType != null) {
      clauses.add('e.enrollment_type = ?');
      args.add(enrollmentType);
    }
    final where = clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}';
    final rows = await _db.rawQuery(
      '$_listSelect $where ORDER BY e.updated_at DESC, e.enrollment_date DESC',
      args,
    );
    return rows.map(_listItem).toList();
  }

  /// Recherche par info académique (année / niveau / groupe de niveau),
  /// optionnellement bornée au statut métier et/ou au type d'inscription (ex.
  /// Première inscription : statut `IN_PROGRESS`/`COMPLETED`, aucun filtre de
  /// type). Brouillons inclus (repris depuis le listing) : aucun filtre
  /// `sync_status`.
  Future<List<LocalEnrollmentListItem>> searchByAcademicInfo({
    String? status,
    String? academicYearId,
    String? schoolLevelId,
    String? schoolLevelGroupId,
    String? enrollmentType,
  }) async {
    final clauses = <String>[];
    final args = <Object?>[];
    if (status != null) {
      clauses.add('e.status = ?');
      args.add(status);
    }
    if (academicYearId != null) {
      clauses.add('e.academic_year_id = ?');
      args.add(academicYearId);
    }
    if (schoolLevelId != null) {
      clauses.add('e.school_level_id = ?');
      args.add(schoolLevelId);
    }
    if (schoolLevelGroupId != null) {
      clauses.add('e.school_level_group_id = ?');
      args.add(schoolLevelGroupId);
    }
    if (enrollmentType != null) {
      clauses.add('e.enrollment_type = ?');
      args.add(enrollmentType);
    }
    final where = clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}';
    final rows = await _db.rawQuery(
      '$_listSelect $where ORDER BY e.updated_at DESC',
      args,
    );
    return rows.map(_listItem).toList();
  }

  /// Recherche des élèves **réellement inscrits** l'année [academicYearId]
  /// (Facturation) : dossiers **finalisés** — `sync_status` ∈ {SYNCED,
  /// PENDING_SYNC, SYNC_ERROR} — donc l'inscription est terminée (les DRAFT du
  /// wizard et les créances PROVISIONAL sont exclus). `SYNC_ERROR` est inclus :
  /// c'est un dossier finalisé dont le push a échoué techniquement (il repassera
  /// PENDING_SYNC au prochain envoi) — l'élève reste facturable entre-temps.
  /// Optionnellement bornée au groupe de niveau / niveau. Le raffinement
  /// nom/surnom reste client-side (projector).
  ///
  /// Les élèves désactivés en sont exclus : c'est la liste de travail de la
  /// facturation, du recouvrement, de la boutique et de la répartition. Seul
  /// [includeSuspended] les ramène (Documents).
  Future<List<LocalEnrollmentListItem>> searchEnrolledByAcademicInfo({
    required String academicYearId,
    String? schoolLevelId,
    String? schoolLevelGroupId,
    bool includeSuspended = false,
  }) async {
    final clauses = <String>[
      'e.academic_year_id = ?',
      'e.sync_status IN (?, ?, ?)',
      if (!includeSuspended) EnrollmentSuspensionSql.notSuspended('e.id'),
    ];
    final args = <Object?>[
      academicYearId,
      SyncState.synced.dbValue,
      SyncState.pendingSync.dbValue,
      SyncState.syncError.dbValue,
    ];
    if (schoolLevelId != null) {
      clauses.add('e.school_level_id = ?');
      args.add(schoolLevelId);
    }
    if (schoolLevelGroupId != null) {
      clauses.add('e.school_level_group_id = ?');
      args.add(schoolLevelGroupId);
    }
    final where = 'WHERE ${clauses.join(' AND ')}';
    final rows = await _db.rawQuery(
      '$_listSelect $where ORDER BY e.updated_at DESC',
      args,
    );
    return rows.map(_listItem).toList();
  }

  /// Vrai si le **serveur connaît déjà** `studentId` — seule condition pour
  /// qu'une pièce d'éditique scopée élève (note de perception, relevé, quitus)
  /// aboutisse : ces endpoints prennent le `studentId` dans leur chemin, et un
  /// uuid **client** encore en attente de synchro produit un 404.
  ///
  /// Deux origines suffisent, et l'une des deux suffit :
  /// - la ligne `students` est passée `SYNCED` — l'uuid client a été honoré à
  ///   l'ACK, ou l'élève est descendu par pull avec son id serveur ;
  /// - l'élève vient de la **cohorte N-1** (`ref_previous_year_students`), dont
  ///   le `student_id` est l'id **canonique** réutilisé tel quel par le dossier
  ///   de réinscription. Il est connu du serveur avant même que ce dossier ne
  ///   parte — d'où le second test, sans lequel tout candidat RE serait bloqué
  ///   à tort tant que sa réinscription n'est pas acquittée.
  ///
  /// **Fail-closed** : un élève absent des deux tables est déclaré inconnu. On
  /// préfère éteindre une action légitime que d'envoyer l'utilisateur vers un
  /// 404 — et, sur une pièce non archivée, vers un numéro de séquence brûlé.
  Future<bool> isStudentKnownToServer(String studentId) async {
    final synced = await _db.query(
      'students',
      columns: ['id'],
      where: 'id = ? AND sync_status = ?',
      whereArgs: [studentId, SyncState.synced.dbValue],
      limit: 1,
    );
    if (synced.isNotEmpty) return true;

    final cohort = await _db.query(
      'ref_previous_year_students',
      columns: ['student_id'],
      where: 'student_id = ?',
      whereArgs: [studentId],
      limit: 1,
    );
    return cohort.isNotEmpty;
  }

  /// Référence (`id` + axe synchro) d'un dossier local **déjà existant** pour un
  /// élève sur une année donnée. `null` si aucun. Sert à la fois à la garde anti
  /// double-réinscription (présence) et à la **sonde au tap** RE (le `syncState`
  /// pilote reprise vs lecture seule). Scopé par l'année d'écriture (bootstrap,
  /// cf. seed RE) pour ne jamais confondre le dossier N-1.
  Future<LocalDossierRef?> findLocalDossierRefForStudentYear({
    required String studentId,
    required String academicYearId,
  }) async {
    final rows = await _db.query(
      'enrollments',
      columns: ['id', 'sync_status'],
      where: 'student_id = ? AND academic_year_id = ?',
      whereArgs: [studentId, academicYearId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final r = rows.first;
    return LocalDossierRef(
      enrollmentId: r['id'] as String,
      syncState: SyncState.fromDbValue(r['sync_status'] as String?),
    );
  }

  /// Détail complet d'un dossier (inscription + élève + tuteurs + documents).
  Future<LocalEnrollmentDetail?> getDetail(String enrollmentId) async {
    final eRows = await _db.query(
      'enrollments',
      where: 'id = ?',
      whereArgs: [enrollmentId],
      limit: 1,
    );
    if (eRows.isEmpty) return null;
    final enrollment = EnrollmentLocalModel.fromMap(eRows.first);

    final sRows = await _db.query(
      'students',
      where: 'id = ?',
      whereArgs: [enrollment.studentId],
      limit: 1,
    );
    if (sRows.isEmpty) return null;
    final student = StudentLocalModel.fromMap(sRows.first);

    final linkRows = await _db.query(
      'student_parent',
      where: 'student_id = ?',
      whereArgs: [enrollment.studentId],
    );
    final parents = <LocalParent>[];
    for (final link in linkRows) {
      final pRows = await _db.query(
        'parents',
        where: 'id = ?',
        whereArgs: [link['parent_id']],
        limit: 1,
      );
      if (pRows.isNotEmpty) {
        parents.add(
          ParentLocalModel.fromMap(pRows.first).toEntity(
            OfflineRelationshipType.fromApiValue(
              link['relationship_type'] as String?,
            ),
            emergencyContact: (link['emergency_contact'] as int? ?? 0) != 0,
            secondaryPhones: await secondaryPhonesOf(
              _db,
              link['parent_id'] as String,
            ),
            primaryGuardian: (link['primary_guardian'] as int? ?? 0) != 0,
          ),
        );
      }
    }

    final docRows = await _db.query(
      'generated_documents',
      where: 'enrollment_id = ?',
      whereArgs: [enrollmentId],
    );
    final documents = docRows
        .map((r) => GeneratedDocumentLocalModel.fromMap(r).toEntity())
        .toList();

    return LocalEnrollmentDetail(
      enrollment: enrollment.toEntity(),
      student: student.toEntity(),
      parents: parents,
      documents: documents,
    );
  }

  /// État de la dépendance ENROLLMENT→(paiement | cas disciplinaire) pour cet
  /// élève **sur l'année [academicYearId]**, à partir de l'état **local** de ses
  /// inscriptions. Garde de push générique 3-états (cf. [OutboxDependencyState]) :
  ///
  /// - `ready` : aucune inscription locale sur ce scope (élève préexistant du
  ///   roster) **ou** toutes `SYNCED` → le dépendant peut partir ;
  /// - `parentFailed` : au moins une inscription en `SYNC_ERROR` (et aucune
  ///   `SYNCED`) → échec du prérequis ;
  /// - `waiting` : au moins une inscription encore en vol (`DRAFT` /
  ///   `PENDING_SYNC`), aucune en échec → attente.
  ///
  /// **Scope par année impératif** : sans lui, une inscription d'une AUTRE année
  /// en `SYNC_ERROR`/`DRAFT` contaminerait un geste de l'année courante (faux
  /// blocage d'un paiement valide, ou attente non bornée sur un brouillon N+1).
  /// [academicYearId] `null` (paiement au champ optionnel) → repli niveau-élève,
  /// moins précis mais défensif.
  Future<OutboxDependencyState> studentEnrollmentDependency(
    String studentId,
    String? academicYearId,
  ) async {
    final rows = academicYearId == null
        ? await _db.rawQuery(
            'SELECT sync_status FROM enrollments WHERE student_id = ?',
            [studentId],
          )
        : await _db.rawQuery(
            'SELECT sync_status FROM enrollments '
            'WHERE student_id = ? AND academic_year_id = ?',
            [studentId, academicYearId],
          );
    if (rows.isEmpty) return OutboxDependencyState.ready;
    final states = rows
        .map((r) => SyncState.fromDbValue(r['sync_status'] as String?))
        .toList(growable: false);
    if (states.every((s) => s == SyncState.synced)) {
      return OutboxDependencyState.ready;
    }
    if (states.any((s) => s == SyncState.syncError)) {
      return OutboxDependencyState.parentFailed;
    }
    return OutboxDependencyState.waiting;
  }
}
