import 'package:school_app_flutter/core/database/table_schema.dart';

/// Tables de la session offline (ADR-010, §5 `auth_local`).
///
/// Ces tables portent l'**état durable de session** — profil vu sur ce device,
/// vérificateur de mot de passe local (Argon2id), état de révocation
/// (`user_version`), ancre temporelle serveur (`last_server_seen_at`), mode de
/// dégradation et garde d'horloge anti-triche. Les **secrets** (access/refresh
/// tokens) restent, eux, dans le secure storage (Keystore) — jamais ici : la
/// base peut être wipée sur révocation, le refresh token doit y survivre.
///
/// Toutes protégées au repos par la DEK SQLCipher du socle (`DatabaseKeyService`).

/// Un enregistrement par utilisateur ayant fait AU MOINS un login online sur ce
/// device (invariant D-01). `user_id` = claim `uid` du JWT (UUID serveur) ; le
/// `sub` du JWT vaut l'email, pas l'UUID (ADR §0.2).
const TableSchema authLocalUserTable = TableSchema(
  name: 'auth_local_user',
  createTableSql: '''
    CREATE TABLE auth_local_user (
      user_id               TEXT PRIMARY KEY,
      -- COLLATE NOCASE : le login offline compare l'email saisi (casse libre,
      -- autofill) à l'email canonique serveur. Le backend online matche en
      -- insensible à la casse ; la base locale doit faire de même, sinon un
      -- compte réellement vu online se verrait refuser le login offline pour
      -- une simple variation de casse (ADR-010 D-01).
      email                 TEXT NOT NULL UNIQUE COLLATE NOCASE,
      first_name            TEXT NOT NULL,
      last_name             TEXT NOT NULL,
      role                  TEXT NOT NULL,
      school_id             TEXT NOT NULL,
      password_verifier     TEXT NOT NULL,
      verifier_salt         TEXT NOT NULL,
      user_version          INTEGER NOT NULL,
      first_online_login_at INTEGER NOT NULL,
      last_server_seen_at   INTEGER NOT NULL,
      session_started_at    INTEGER,
      -- Borne offline PAR UTILISATEUR (amendement m4) : borne refresh posée au
      -- dernier contact online de CE compte. Elle survit au logout (fermer la
      -- session ne brûle pas la fenêtre de travail offline) et n'est effacée
      -- que sur révocation (D-09) — NULL = reconnexion online exigée. Jamais
      -- avancée offline : le temps ne peut que dégrader (règle d'or D-08).
      refresh_expires_at    INTEGER,
      -- Permissions effectives du compte (ADR-014 §4), en JSON. Elles ne
      -- voyagent que sur login/refresh, jamais sur les pages de sync : sans
      -- copie durable ici, un login offline repartirait sans aucun droit. Elle
      -- survit au logout (comme la borne offline) et n'est réécrite qu'à un
      -- contact serveur. NULL = aucune permission connue (fail-closed).
      permissions           TEXT
    )
  ''',
  createIndexSql: [
    'CREATE INDEX idx_auth_local_user_email ON auth_local_user(email)',
  ],
);

/// Session locale active. Singleton (0 ou 1 ligne, `id = 1`). Wipée sur
/// révocation (D-09) — jamais l'outbox, jamais [authLocalUserTable].
const TableSchema authLocalSessionTable = TableSchema(
  name: 'auth_local_session',
  createTableSql: '''
    CREATE TABLE auth_local_session (
      id                 INTEGER PRIMARY KEY CHECK (id = 1),
      user_id            TEXT NOT NULL REFERENCES auth_local_user(user_id),
      degraded_mode      TEXT NOT NULL DEFAULT 'NORMAL'
                           CHECK (degraded_mode IN ('NORMAL','WARNING','READ_ONLY')),
      refresh_expires_at INTEGER NOT NULL,
      last_evaluated_at  INTEGER NOT NULL,
      -- L'école OUVERTE (v216). Un compte peut en avoir plusieurs : c'est cette
      -- colonne, jamais le profil ni le jeton, qui dit dans laquelle on
      -- travaille. NULL = ligne antérieure : l'école du profil fait foi.
      school_id          TEXT,
      -- 1 = connecté, mais sur « Mes écoles » : aucune école n'est entrée. Un
      -- redémarrage y ramène au lieu d'ouvrir une école non choisie.
      choosing_school    INTEGER NOT NULL DEFAULT 0
    )
  ''',
);

/// Ce qu'un COMPTE a lu hors de toute école (v216) : ses écoles, leurs
/// chiffres. Relu sans réseau, jamais montré à un autre compte.
const TableSchema accountCacheTable = TableSchema(
  name: 'account_cache',
  createTableSql: '''
    CREATE TABLE account_cache (
      user_id  TEXT NOT NULL,
      kind     TEXT NOT NULL,
      payload  TEXT NOT NULL,
      saved_at INTEGER NOT NULL,
      PRIMARY KEY (user_id, kind)
    )
  ''',
);

/// Les écoles qu'un compte a déjà ouvertes sur cet appareil (v216), avec le
/// rôle et les droits qu'il a DANS chacune.
///
/// `auth_local_user` garde ce qui est au compte (mot de passe, version, borne
/// hors ligne) ; ses colonnes école, rôle et droits sont la copie de la
/// dernière école ouverte.
const TableSchema authLocalMembershipTable = TableSchema(
  name: 'auth_local_membership',
  createTableSql: '''
    CREATE TABLE auth_local_membership (
      user_id        TEXT NOT NULL,
      school_id      TEXT NOT NULL,
      role           TEXT NOT NULL,
      -- NULL = jamais renseigné, distinct de l'ensemble vide (ADR-014 §4).
      permissions    TEXT,
      last_opened_at INTEGER NOT NULL,
      PRIMARY KEY (user_id, school_id)
    )
  ''',
);

/// Donne à chaque compte connu la ligne de SON école, et à la session ouverte
/// l'école de son compte. Rejouable : n'écrase jamais une ligne présente.
const List<String> authMembershipBackfillSql = [
  '''
    INSERT OR IGNORE INTO auth_local_membership
      (user_id, school_id, role, permissions, last_opened_at)
    SELECT user_id, school_id, role, permissions, last_server_seen_at
    FROM auth_local_user WHERE school_id <> ''
  ''',
  '''
    UPDATE auth_local_session SET school_id =
      (SELECT u.school_id FROM auth_local_user u
       WHERE u.user_id = auth_local_session.user_id)
    WHERE school_id IS NULL
  ''',
];

/// Contribution de schéma de la session offline, agrégée par `buildOfflineSchema()`.
///
/// L'anti-triche horloge (D-10) ne nécessite pas de table dédiée : elle repose
/// sur `now(device) < auth_local_user.last_server_seen_at` (saut arrière), qui
/// survit au redémarrage (l'ancre est persistée) — pas d'horloge monotone à
/// stocker.
const List<TableSchema> authOfflineTables = [
  authLocalUserTable,
  authLocalSessionTable,
  authLocalMembershipTable,
  accountCacheTable,
];
