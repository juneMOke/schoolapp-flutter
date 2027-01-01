import 'package:school_app_flutter/core/database/table_schema.dart';

/// `programme_matiere` — le programme d'une matière pour un niveau et une
/// année, tel que l'enseignant le reçoit : ses sous-branches et ses cours.
/// Remplacé en bloc à chaque descente (`academics.programmes`, ETag).
///
/// Partition par compte (`owner_uid`) : deux enseignants d'une même tablette
/// peuvent suivre le même programme, chacun n'en voit que ses sous-branches.
const TableSchema programmeMatiereTable = TableSchema(
  name: 'programme_matiere',
  createTableSql: '''
    CREATE TABLE programme_matiere (
      id TEXT NOT NULL,
      owner_uid TEXT NOT NULL DEFAULT '',
      matiere TEXT NOT NULL,
      school_level_id TEXT NOT NULL,
      academic_year_id TEXT NOT NULL,
      sous_branches_json TEXT NOT NULL DEFAULT '[]',
      cours_ids_json TEXT NOT NULL DEFAULT '[]',
      changement_json TEXT,
      PRIMARY KEY (id, owner_uid)
    )
  ''',
);

/// `programme_chapitre` — un chapitre commun aux classes d'un programme, ses
/// leçons et ses exemplaires par classe en JSON : ils descendent et partent
/// toujours avec lui.
///
/// - `exemplaires_json` : `[{coursId, chapitreId}]`. `chapitreId` est le
///   chapitre de classe, que citent le journal et les évaluations.
/// - `server_known` = 0 : créé ici, pas encore accusé.
/// - `updated_at` : une ligne écrite après le départ d'une descente n'est pas
///   effacée par elle.
/// - `deleted_at` : la suppression attend son accusé ; la ligne est masquée.
const TableSchema programmeChapitreTable = TableSchema(
  name: 'programme_chapitre',
  createTableSql: '''
    CREATE TABLE programme_chapitre (
      id TEXT NOT NULL,
      owner_uid TEXT NOT NULL DEFAULT '',
      programme_id TEXT NOT NULL,
      ligne_bareme_id TEXT NOT NULL,
      ordre INTEGER NOT NULL DEFAULT 0,
      titre TEXT NOT NULL,
      sous_periode_id TEXT,
      de_l_ecole INTEGER NOT NULL DEFAULT 0,
      auteur_id TEXT,
      auteur_nom TEXT,
      exemplaires_json TEXT NOT NULL DEFAULT '[]',
      lecons_json TEXT NOT NULL DEFAULT '[]',
      client_updated_at TEXT,
      server_known INTEGER NOT NULL DEFAULT 0,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC',
      sync_error_code TEXT,
      deleted_at TEXT,
      updated_at INTEGER NOT NULL,
      PRIMARY KEY (id, owner_uid)
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_programme_chapitre_programme '
        'ON programme_chapitre(owner_uid, programme_id, ordre)',
  ],
);

/// `lecon_suivi` — une leçon marquée « Ne pas traiter » pour un cours, la
/// réponse de la direction, ou une leçon faite avant la v2. Deux horloges :
/// `client_updated_at` est celle de l'enseignant, `decision_le` celle de la
/// direction.
const TableSchema leconSuiviTable = TableSchema(
  name: 'lecon_suivi',
  createTableSql: '''
    CREATE TABLE lecon_suivi (
      id TEXT PRIMARY KEY,
      cours_id TEXT NOT NULL,
      lecon_id TEXT NOT NULL,
      faite_avant_v2 INTEGER NOT NULL DEFAULT 0,
      non_traitee INTEGER NOT NULL DEFAULT 0,
      motif TEXT,
      marquee_le TEXT,
      decision TEXT,
      decision_message TEXT,
      decision_par TEXT,
      decision_le TEXT,
      client_updated_at TEXT,
      server_updated_at TEXT,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC',
      sync_error_code TEXT,
      updated_at INTEGER NOT NULL
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_lecon_suivi_cours ON lecon_suivi(cours_id)',
  ],
);

/// `chapitre_preparation` — objectifs et stratégies d'un enseignant pour un
/// chapitre commun : une seule préparation pour toutes ses classes.
const TableSchema chapitrePreparationTable = TableSchema(
  name: 'chapitre_preparation',
  createTableSql: '''
    CREATE TABLE chapitre_preparation (
      chapitre_id TEXT NOT NULL,
      owner_uid TEXT NOT NULL DEFAULT '',
      objectifs_json TEXT NOT NULL DEFAULT '[]',
      strategies_json TEXT NOT NULL DEFAULT '[]',
      client_updated_at TEXT,
      server_updated_at TEXT,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC',
      sync_error_code TEXT,
      updated_at INTEGER NOT NULL,
      PRIMARY KEY (chapitre_id, owner_uid)
    )
  ''',
);

/// `lecon_version` — le contenu qu'un enseignant rédige pour une leçon.
/// `blocs_json` vide : plus de version.
const TableSchema leconVersionTable = TableSchema(
  name: 'lecon_version',
  createTableSql: '''
    CREATE TABLE lecon_version (
      lecon_id TEXT NOT NULL,
      owner_uid TEXT NOT NULL DEFAULT '',
      blocs_json TEXT NOT NULL DEFAULT '[]',
      client_updated_at TEXT,
      server_updated_at TEXT,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC',
      sync_error_code TEXT,
      updated_at INTEGER NOT NULL,
      PRIMARY KEY (lecon_id, owner_uid)
    )
  ''',
);

/// `objectif_atteint` — un objectif de la préparation, coché pour un cours.
/// `chapitre_id` est le chapitre commun.
const TableSchema objectifAtteintTable = TableSchema(
  name: 'objectif_atteint',
  createTableSql: '''
    CREATE TABLE objectif_atteint (
      id TEXT PRIMARY KEY,
      cours_id TEXT NOT NULL,
      chapitre_id TEXT NOT NULL,
      objectif_id TEXT NOT NULL,
      atteint INTEGER NOT NULL DEFAULT 0,
      client_updated_at TEXT,
      server_updated_at TEXT,
      sync_status TEXT NOT NULL DEFAULT 'PENDING_SYNC',
      sync_error_code TEXT,
      updated_at INTEGER NOT NULL
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_objectif_atteint_chapitre '
        'ON objectif_atteint(chapitre_id, cours_id)',
  ],
);

/// Palier d'école v224.
const List<TableSchema> reachedGoalTables = [objectifAtteintTable];

/// Les programmes de l'enseignant (Cours v2, vague 2) — palier d'école v223.
const List<TableSchema> teacherProgrammeTables = [
  programmeMatiereTable,
  programmeChapitreTable,
  leconSuiviTable,
  chapitrePreparationTable,
  leconVersionTable,
];
