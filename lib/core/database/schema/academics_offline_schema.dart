import 'package:school_app_flutter/core/database/table_schema.dart';

/// Contribution de schéma de la branche offline **Notes / Cours** (module
/// `academics` + `schedule`).
///
/// Point d'extension purement additif : cette liste est insérée dans
/// `buildOfflineSchema()` (offline_schema.dart) via `...academicsOfflineTables`.
/// C'est le SEUL fichier de schéma que cette branche possède — le socle n'est
/// jamais réécrit (conflit de merge réduit à une ligne d'import + un spread).
///
/// Aligné sur `SCHEMA_sqflite_Notes_V1.md` (tables back réelles `time_slot`,
/// `recurring_session`, `cours`, `evaluation`, `note_evaluation`) et sur la
/// frontière ADR-006 (le calcul d'ensemble — moyenne officielle, rang, bulletin,
/// résultats « live » — reste serveur ; seuls la SAISIE et sa RÉFÉRENCE vont
/// offline).
///
/// Tables :
/// - `ref_time_slots`         — trame horaire de l'école (réf, lecture seule).
/// - `ref_recurring_sessions` — remplissage hebdomadaire (labels dénormalisés).
/// - `ref_cours`              — le cours = classe × ligne de barème × prof (réf).
/// - `evaluation`             — évaluation, insert-only, uuid honoré (régime A).
/// - `note_evaluation`        — note, upsert clé naturelle + LWW (régime C).
/// - `ref_branche`/`ref_ligne_bareme`/`ref_chapitre`/`ref_periode`/
///   `ref_sous_periode` — bundle `grades-referential` (ETag, remplacement
///   d'ensemble) : branches, plafonds de saisie, chapitres, statut de clôture.
///
/// Conventions (identiques aux autres branches) :
/// - enums en TEXT, valeurs exactes SCREAMING_SNAKE.
/// - `updated_at` = horloge client (epoch ms), arbitre du last-write-wins.
/// - `synced_at`  = fraîcheur (ADR-002), distinct de `updated_at`.
/// - `server_updated_at` = temps de visibilité serveur (base du pull keyset,
///   ADR-008) ; nullable, posé au pull / à l'ACK. Le curseur de pull lui-même
///   reste un jeton opaque dans `sync_meta`.
/// - pas de `school_id` local : chaque école a son fichier (MULTI_ECOLE_PLAN.md),
///   et le scope serveur vient du token / du query param métier.

/// `ref_time_slots` — trame horaire de l'école (créneaux de sonnerie). Réf pure,
/// lecture seule, rafraîchie par pull conditionnel. `start_time`/`end_time` en
/// TEXT « HH:mm » (pas de type TIME en sqflite). `slot_order` = ordre métier
/// d'affichage (le pull keyset trie serveur par `server_updated_at`, le client
/// re-trie par `slot_order`).
const TableSchema refTimeSlotsTable = TableSchema(
  name: 'ref_time_slots',
  createTableSql: '''
    CREATE TABLE ref_time_slots (
      id TEXT PRIMARY KEY,
      slot_order INTEGER NOT NULL,
      start_time TEXT NOT NULL,
      end_time TEXT NOT NULL,
      label TEXT,
      time_grid_id TEXT,
      server_updated_at INTEGER,
      synced_at INTEGER NOT NULL
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_ref_time_slots_order ON ref_time_slots(slot_order)',
  ],
);

/// `ref_time_grids` (v84) — les grilles horaires de l'école (EDT-R1, D2) : leur
/// nom, leur récréation (une bande de la grille, jamais un créneau), et les
/// **codes** des cycles qui la suivent (`cycle_codes`, séparés par des
/// virgules) : un cycle se recrée chaque année, son code reste. Un cycle sans
/// grille nommée suit la grille `is_default`. Flux `schedule.time-grids`.
const TableSchema refTimeGridsTable = TableSchema(
  name: 'ref_time_grids',
  createTableSql: '''
    CREATE TABLE ref_time_grids (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      is_default INTEGER NOT NULL DEFAULT 0,
      cycle_codes TEXT NOT NULL DEFAULT '',
      break_start TEXT,
      break_end TEXT,
      server_updated_at INTEGER,
      synced_at INTEGER NOT NULL
    )
  ''',
);

/// `ref_recurring_sessions` — remplissage hebdomadaire récurrent de l'emploi du
/// temps. Labels **dénormalisés** (`teacher_label`, `classroom_label`,
/// `subject_label`) pour un affichage sans jointure. `day_of_week` = MON…SAT.
/// `owner_uid` : compte propriétaire de la ligne (`CurrentUserContext.uid` au
/// moment du pull), cf. `core/offline/owner_scope.dart`. La table est cadrée
/// enseignant côté serveur mais partagée entre les comptes d'une même
/// tablette — sans cette colonne, le prof B lirait les séances de A. L'id d'une
/// séance restant propre à un enseignant, la clé primaire ne change pas.
const TableSchema refRecurringSessionsTable = TableSchema(
  name: 'ref_recurring_sessions',
  createTableSql: '''
    CREATE TABLE ref_recurring_sessions (
      id TEXT PRIMARY KEY,
      owner_uid TEXT NOT NULL DEFAULT '',
      academic_year_id TEXT NOT NULL,
      cours_id TEXT NOT NULL,
      time_slot_id TEXT NOT NULL,
      day_of_week TEXT NOT NULL,
      room TEXT,
      teacher_id TEXT NOT NULL,
      classroom_id TEXT NOT NULL,
      teacher_label TEXT NOT NULL,
      classroom_label TEXT NOT NULL,
      subject_label TEXT NOT NULL,
      start_minute INTEGER,
      end_minute INTEGER,
      server_updated_at INTEGER,
      synced_at INTEGER NOT NULL
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_sessions_classroom '
        'ON ref_recurring_sessions(classroom_id)',
    'CREATE INDEX idx_sessions_teacher ON ref_recurring_sessions(teacher_id)',
    'CREATE INDEX idx_sessions_day_slot '
        'ON ref_recurring_sessions(day_of_week, time_slot_id)',
    'CREATE INDEX idx_sessions_owner_year '
        'ON ref_recurring_sessions(owner_uid, academic_year_id)',
  ],
);

/// `ref_cours` — le cours au sens back : une **ligne de barème enseignée dans
/// UNE classe** (clé serveur `(classroom_id, ligne_bareme_id)`). `classroom_id`
/// donne le roster (via `ref_classroom_members`, module Classe) ; `ligne_bareme_id`
/// est le pont vers le poste de bulletin (calcul serveur, pas la saisie offline).
/// Réf, lecture seule.
/// `owner_uid` : même rôle que sur `ref_recurring_sessions` (partition par
/// compte sur tablette partagée). Un cours appartenant à un seul enseignant,
/// la clé primaire reste l'id.
///
/// v209 — `sans_examen` : les périodes scolaires où la direction a déclaré ce
/// cours « sans examen », ids séparés par une virgule.
///
/// v226 — `arrete_le` (ISO) : le cours est arrêté, ses notes sont en lecture.
const TableSchema refCoursTable = TableSchema(
  name: 'ref_cours',
  createTableSql: '''
    CREATE TABLE ref_cours (
      id TEXT PRIMARY KEY,
      owner_uid TEXT NOT NULL DEFAULT '',
      classroom_id TEXT NOT NULL,
      ligne_bareme_id TEXT NOT NULL,
      teacher_id TEXT,
      sans_examen TEXT,
      arrete_le TEXT,
      server_updated_at INTEGER,
      synced_at INTEGER NOT NULL
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_cours_classroom ON ref_cours(classroom_id)',
    'CREATE INDEX idx_cours_owner ON ref_cours(owner_uid)',
  ],
);

/// `evaluation` — évaluation créée offline. **Régime A** : insert-only, uuid
/// client honoré (`ON CONFLICT (id) DO NOTHING` côté serveur). Immuable après
/// création. `eval_date` en epoch ms ; `max_points` REAL ; `poids` > 0. Un des
/// deux rattachements temporels est posé selon le `type` : `sous_periode_id`
/// (INTERRO/DEVOIR) ou `periode_scolaire_id` (EXAMEN).
///
/// v62 — `titre` (calculé à la création, nul pour l'historique) ; le **sujet**
/// (`duree_minutes`, `programme_json`, `consignes`, `sujet_questions_json`) est
/// un sous-agrégat LWW à statut propre (`sujet_updated_at`,
/// `sujet_sync_status`, `sujet_rejection_code`, `sujet_max_points` = maximum
/// ajusté en attente d'accusé) : il change après la création
/// sans rouvrir l'insert seul. `publication_json` = état des publications
/// (sujet, corrigé, notes), écrit par la réponse en ligne puis le delta.
///
/// v219 — `brouillon` / `annonce_le`, la provenance du sujet
/// (`source_evaluation_id`, `variante`), et deux gestes modifiables gardés
/// par-dessus les valeurs du serveur : `cadre_pending` et `annonce_pending`
/// (JSON, nuls une fois accusés ou refusés), avec leur horloge et leur refus.
const TableSchema evaluationTable = TableSchema(
  name: 'evaluation',
  createTableSql: '''
    CREATE TABLE evaluation (
      id TEXT PRIMARY KEY,
      cours_id TEXT NOT NULL,
      type TEXT NOT NULL,
      eval_date INTEGER NOT NULL,
      max_points REAL NOT NULL,
      poids INTEGER NOT NULL,
      sous_periode_id TEXT,
      periode_scolaire_id TEXT,
      updated_at INTEGER NOT NULL,
      server_updated_at INTEGER,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC',
      synced_at INTEGER,
      chapitre_ids_json TEXT NOT NULL DEFAULT '[]',
      rejection_code TEXT,
      titre TEXT,
      duree_minutes INTEGER,
      programme_json TEXT NOT NULL DEFAULT '[]',
      consignes TEXT,
      sujet_questions_json TEXT NOT NULL DEFAULT '[]',
      sujet_updated_at INTEGER,
      sujet_sync_status TEXT,
      sujet_rejection_code TEXT,
      sujet_max_points REAL,
      publication_json TEXT,
      heure_limite TEXT,
      mode_remise TEXT NOT NULL DEFAULT 'EN_CLASSE',
      depot_tardif_permis INTEGER NOT NULL DEFAULT 0,
      brouillon INTEGER NOT NULL DEFAULT 0,
      annonce_le INTEGER,
      source_evaluation_id TEXT,
      variante INTEGER NOT NULL DEFAULT 0,
      cadre_pending TEXT,
      cadre_updated_at INTEGER,
      cadre_rejection_code TEXT,
      annonce_pending TEXT,
      annonce_updated_at INTEGER,
      annonce_rejection_code TEXT,
      direction_gesture TEXT,
      direction_by TEXT,
      direction_at TEXT
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_evaluation_cours ON evaluation(cours_id)',
    'CREATE INDEX idx_evaluation_sync ON evaluation(sync_status)',
  ],
);

/// `evaluation_copie_log` — journal des impressions et partages d'une copie
/// (v62). **Insert seul**, uuid client, rejeu ignoré par le serveur. `kind` ∈
/// PRINT | SHARE ; `canal` nul pour PRINT, `SYSTEME` pour un partage par la
/// feuille du système. `occurred_at` en epoch ms. Les lignes des autres
/// tablettes descendent avec le delta d'évaluation, déjà `SYNCED`.
const TableSchema evaluationCopieLogTable = TableSchema(
  name: 'evaluation_copie_log',
  createTableSql: '''
    CREATE TABLE evaluation_copie_log (
      id TEXT PRIMARY KEY,
      evaluation_id TEXT NOT NULL,
      kind TEXT NOT NULL,
      canal TEXT,
      corrige INTEGER NOT NULL DEFAULT 0,
      occurred_at INTEGER NOT NULL,
      author_user_id TEXT,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC'
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_evaluation_copie_log '
        'ON evaluation_copie_log(evaluation_id, occurred_at)',
  ],
);

/// `note_evaluation` — note saisie offline. **Régime C** : upsert sur la clé
/// naturelle `(evaluation_id, student_id)` + last-write-wins arbitré par
/// `updated_at`. `points_obtenus` REAL (NULL si absent ; note exacte, jamais de
/// la monnaie) ; `statut` ∈ NOTEE | ABSENT_JUSTIFIE | ABSENT_NON_JUSTIFIE |
/// EN_ATTENTE. Write-heavy → push en lot (agrégat par évaluation).
const TableSchema noteEvaluationTable = TableSchema(
  name: 'note_evaluation',
  createTableSql: '''
    CREATE TABLE note_evaluation (
      id TEXT PRIMARY KEY,
      evaluation_id TEXT NOT NULL,
      student_id TEXT NOT NULL,
      points_obtenus REAL,
      statut TEXT NOT NULL,
      updated_at INTEGER NOT NULL,
      server_updated_at INTEGER,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC',
      synced_at INTEGER,
      rejection_reason TEXT,
      commentaire TEXT,
      motif_correction TEXT,
      max_points REAL,
      UNIQUE (evaluation_id, student_id)
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_note_evaluation ON note_evaluation(evaluation_id)',
    'CREATE INDEX idx_note_sync ON note_evaluation(sync_status)',
  ],
);

// `ref_cours_notation` — **SUPPRIMÉE (v27)**. Squelette du détail de notation
// d'un cours (arbre période → sous-période + statut), alimenté par un workaround
// qui réutilisait un endpoint ONLINE. Le bundle `grades-referential`
// (`ref_periode`/`ref_sous_periode`, 100% local) l'a remplacée dès la v12 — cf.
// `CourseOfflineRepositoryImpl.getCoursNotationDetail`.
//
// Sa définition avait survécu quinze paliers pour une raison qui n'existe plus :
// l'étape v8→v9 la lisait ici par `schema.firstWhere` pour la créer sur les bases
// anciennes. Ce DDL est maintenant inliné dans l'étape v9 (`app_database.dart`),
// où il décrit le passé et n'a plus à suivre le schéma vivant. La v27 fait le
// `DROP` ; les bases neuves ne la créent plus.

/// `ref_branche` — branche académique (bundle `grades-referential`, réf,
/// lecture seule). Remplacement d'ensemble à chaque pull (pas de delta), **par
/// propriétaire** (`owner_uid`).
///
/// Clé primaire **composite** `(id, owner_uid)`, contrairement aux tables de
/// séances/cours : le bundle livre des références d'ÉCOLE (branches, plafonds,
/// périodes), donc deux enseignants de la même école reçoivent exactement les
/// mêmes ids. Avec l'id seul en clé, le pull du second écraserait la ligne du
/// premier — en lui volant son `owner_uid` au passage, rendant tout son cache
/// invisible.
const TableSchema refBrancheTable = TableSchema(
  name: 'ref_branche',
  createTableSql: '''
    CREATE TABLE ref_branche (
      id TEXT NOT NULL,
      owner_uid TEXT NOT NULL DEFAULT '',
      nom TEXT NOT NULL,
      code TEXT,
      PRIMARY KEY (id, owner_uid)
    )
  ''',
);

/// `ref_ligne_bareme` — plafonds de saisie (`max_journalier_par_sous_periode`,
/// `max_examen_par_periode_scolaire` **NULLABLE** = branche sans examen, jamais
/// traité comme 0) + pont vers la branche. Bundle `grades-referential`, réf,
/// lecture seule.
/// Clé composite `(id, owner_uid)` — même raison que [refBrancheTable].
const TableSchema refLigneBaremeTable = TableSchema(
  name: 'ref_ligne_bareme',
  createTableSql: '''
    CREATE TABLE ref_ligne_bareme (
      id TEXT NOT NULL,
      owner_uid TEXT NOT NULL DEFAULT '',
      grille_id TEXT NOT NULL,
      rubrique_id TEXT NOT NULL,
      branche_id TEXT NOT NULL,
      ordre INTEGER NOT NULL DEFAULT 0,
      max_journalier_par_sous_periode INTEGER NOT NULL,
      max_examen_par_periode_scolaire INTEGER,
      PRIMARY KEY (id, owner_uid)
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_ref_ligne_bareme_branche ON ref_ligne_bareme(branche_id)',
  ],
);

/// `ref_chapitre` — chapitre d'un cours, cochable à la création d'évaluation
/// (`contenu` volontairement omis du bundle). Bundle `grades-referential`, réf,
/// lecture seule.
const TableSchema refChapitreTable = TableSchema(
  name: 'ref_chapitre',
  createTableSql: '''
    CREATE TABLE ref_chapitre (
      id TEXT NOT NULL,
      owner_uid TEXT NOT NULL DEFAULT '',
      cours_id TEXT NOT NULL,
      titre TEXT NOT NULL,
      ordre INTEGER NOT NULL DEFAULT 0,
      PRIMARY KEY (id, owner_uid)
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_ref_chapitre_cours ON ref_chapitre(cours_id)',
  ],
);

/// `ref_periode` — période scolaire à plat (statut de clôture, portée
/// année × groupe de niveau). Bundle `grades-referential`, réf, lecture seule —
/// **seule** source du statut de clôture (remplace le squelette
/// `ref_cours_notation`, retiré).
const TableSchema refPeriodeTable = TableSchema(
  name: 'ref_periode',
  createTableSql: '''
    CREATE TABLE ref_periode (
      id TEXT NOT NULL,
      owner_uid TEXT NOT NULL DEFAULT '',
      academic_year_id TEXT NOT NULL,
      school_level_group_id TEXT NOT NULL,
      ordre INTEGER NOT NULL DEFAULT 0,
      statut TEXT NOT NULL,
      start_date TEXT,
      end_date TEXT,
      PRIMARY KEY (id, owner_uid)
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_ref_periode_group '
        'ON ref_periode(academic_year_id, school_level_group_id)',
  ],
);

/// `ref_sous_periode` — sous-période à plat (lien parent + statut de clôture).
/// Bundle `grades-referential`, réf, lecture seule.
const TableSchema refSousPeriodeTable = TableSchema(
  name: 'ref_sous_periode',
  createTableSql: '''
    CREATE TABLE ref_sous_periode (
      id TEXT NOT NULL,
      owner_uid TEXT NOT NULL DEFAULT '',
      periode_scolaire_id TEXT NOT NULL,
      ordre INTEGER NOT NULL DEFAULT 0,
      statut TEXT NOT NULL,
      start_date TEXT,
      end_date TEXT,
      rang INTEGER,
      PRIMARY KEY (id, owner_uid)
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_ref_sous_periode_parent '
        'ON ref_sous_periode(periode_scolaire_id)',
  ],
);

/// `ref_grille` — les intitulés des colonnes de notes d'une grille (v88) :
/// quatre motifs jamais nuls (« Étape {n} », « É{n} », « Examen »,
/// « Exam. »), reliés aux cours par `ref_ligne_bareme.grille_id`. La tablette
/// n'en tire qu'un calcul : `{n}` remplacé par le rang de la sous-période, ou
/// par l'ordre de la période pour l'examen. Bundle `grades-referential`,
/// remplacement d'ensemble, clé composite `(id, owner_uid)` comme
/// [refBrancheTable].
const TableSchema refGrilleTable = TableSchema(
  name: 'ref_grille',
  createTableSql: '''
    CREATE TABLE ref_grille (
      id TEXT NOT NULL,
      owner_uid TEXT NOT NULL DEFAULT '',
      intitule_sous_periode TEXT NOT NULL,
      intitule_court_sous_periode TEXT NOT NULL,
      intitule_examen TEXT NOT NULL,
      intitule_court_examen TEXT NOT NULL,
      PRIMARY KEY (id, owner_uid)
    )
  ''',
);

/// `ref_journal_rule` — depuis quel jour de séance l'évaluation est exigée au
/// journal (v219) ; nul = jamais. Une ligne par compte, bundle
/// `grades-referential`.
const TableSchema refJournalRuleTable = TableSchema(
  name: 'ref_journal_rule',
  createTableSql: '''
    CREATE TABLE ref_journal_rule (
      owner_uid TEXT PRIMARY KEY,
      evaluation_required_from TEXT
    )
  ''',
);

/// Contribution de schéma de la branche Notes / Cours, insérée dans
/// `buildOfflineSchema()`.
const List<TableSchema> academicsOfflineTables = [
  refTimeSlotsTable,
  refTimeGridsTable,
  refRecurringSessionsTable,
  refCoursTable,
  evaluationTable,
  evaluationCopieLogTable,
  noteEvaluationTable,
  refBrancheTable,
  refLigneBaremeTable,
  refChapitreTable,
  refPeriodeTable,
  refSousPeriodeTable,
  refGrilleTable,
  refJournalRuleTable,
];
