import 'package:sqflite_common/sqlite_api.dart';
import 'package:school_app_flutter/core/offline/outbox_author.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart'
    show kOutboxAwaitingPermissionReason;
import 'package:school_app_flutter/core/offline/sync_state.dart';

/// Accès à la table `outbox`. Écrit/relit les entrées de la file de push.
/// Typé sur [DatabaseExecutor] pour fonctionner aussi bien avec la base
/// (production, SQLCipher) qu'à l'intérieur d'une transaction ou en test (ffi).
class OutboxDao {
  final DatabaseExecutor _db;

  const OutboxDao(this._db);

  static const String table = 'outbox';

  /// Enfile un agrégat. Remplace une éventuelle entrée de même id (re-enqueue).
  Future<void> enqueue(OutboxEntry entry) async {
    await _db.insert(
      table,
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Entrées prêtes à pousser (PENDING dont la barrière de backoff est passée),
  /// en ordre FIFO strict (created_at puis rowid). C'est cet ordre qui garantit
  /// qu'un agrégat créé avant (ex. ENROLLMENT) part avant un agrégat dépendant
  /// (ex. PAYMENT du même élève).
  Future<List<OutboxEntry>> pendingReady(int nowMs, {int limit = 50}) async {
    final rows = await _db.query(
      table,
      where: 'status = ? AND next_attempt_at <= ?',
      whereArgs: [OutboxStatus.pending.dbValue, nowMs],
      orderBy: 'created_at ASC, rowid ASC',
      limit: limit,
    );
    return rows.map(OutboxEntry.fromMap).toList();
  }

  /// Une entrée **encore en attente**, d'un des [types] et du même
  /// [aggregateId] (`null` : de n'importe quel agrégat), posée strictement
  /// avant l'entrée [entryId] ?
  ///
  /// C'est l'ordre par agrégat que le moteur ne tient pas (il poursuit après
  /// un `retry`, et le backoff fait doubler une entrée ancienne par une
  /// récente) : un handler qui en a besoin rend `blocked` tant que c'est vrai.
  /// On n'attend jamais qu'une entrée **plus ancienne** — deux entrées ne
  /// peuvent donc pas s'attendre l'une l'autre —, et une entrée refusée
  /// (`SYNC_ERROR`) ne retient plus personne. L'ordre est strict
  /// `(created_at, rowid)`, sinon deux entrées d'une même milliseconde
  /// s'attendraient à jamais.
  ///
  /// **Une entrée retenue faute de droit ne retient pas les autres comptes.**
  /// Elle peut attendre des jours, ou toujours : la laisser bloquer l'écriture
  /// d'un collègue qui détient le droit figerait son travail sans recours
  /// (ADR-014 §13.3). Elle continue de retenir les entrées de son propre
  /// auteur, dont l'ordre reste le sien. Si l'écriture du collègue dépendait
  /// réellement d'elle, le serveur le dira (409 d'attente).
  Future<bool> hasOlderPending({
    required String entryId,
    required String? aggregateId,
    required Set<String> types,
  }) async {
    if (types.isEmpty) return false;
    final marks = List.filled(types.length, '?').join(', ');
    final rows = await _db.rawQuery(
      'SELECT o.payload AS older, o.last_error AS reason, me.payload AS mine '
      'FROM $table o JOIN $table me ON me.id = ? '
      'WHERE o.id != me.id AND o.status = ? '
      '${aggregateId == null ? '' : 'AND o.aggregate_id = ? '}'
      'AND o.aggregate_type IN ($marks) '
      'AND (o.created_at < me.created_at '
      'OR (o.created_at = me.created_at AND o.rowid < me.rowid))',
      [entryId, OutboxStatus.pending.dbValue, ?aggregateId, ...types],
    );
    for (final row in rows) {
      final heldForPermission =
          row['reason'] == kOutboxAwaitingPermissionReason;
      if (!heldForPermission) return true;
      final mine = outboxAuthorUidOf(row['mine'] as String? ?? '');
      final older = outboxAuthorUidOf(row['older'] as String? ?? '');
      if (mine == older) return true;
    }
    return false;
  }

  /// Réveille les entrées retenues faute de droit : elles repassent au
  /// prochain lot, où la pré-garde les relira avec les droits du moment.
  /// Appelé quand l'ensemble de droits change (ADR-014 §13.3).
  Future<void> wakePermissionHolds(int nowMs) async {
    await _db.update(
      table,
      {'next_attempt_at': nowMs},
      where: 'status = ? AND last_error = ? AND next_attempt_at > ?',
      whereArgs: [
        OutboxStatus.pending.dbValue,
        kOutboxAwaitingPermissionReason,
        nowMs,
      ],
    );
  }

  /// Marque une entrée comme acquittée (ACK serveur reçu).
  ///
  /// [expectedCreatedAt] : garde anti-TOCTOU. Si fourni, on n'acquitte QUE si
  /// l'entrée porte toujours ce `created_at`. Une entrée **ré-enfilée** pendant
  /// le dispatch en vol (même id, `ConflictAlgorithm.replace`, nouveau
  /// `created_at`) ne doit PAS être acquittée : elle porte un nouvel état encore
  /// à pousser. Sans cette garde, `markAcked` puis `deleteAcked` purgeraient
  /// silencieusement une écriture non synchronisée (perte de données).
  Future<void> markAcked(String id, {int? expectedCreatedAt}) async {
    await _db.update(
      table,
      {'status': OutboxStatus.acked.dbValue, 'last_error': null},
      where: expectedCreatedAt == null ? 'id = ?' : 'id = ? AND created_at = ?',
      whereArgs: expectedCreatedAt == null ? [id] : [id, expectedCreatedAt],
    );
  }

  /// Marque une entrée en erreur métier (rejet validation) — non rejouable
  /// automatiquement, à corriger côté présentation.
  ///
  /// [expectedCreatedAt] : même garde que [markAcked]. Une entrée ré-enfilée
  /// pendant le dispatch porte un geste NEUF : le refus de l'ancien ne doit
  /// pas la figer en `SYNC_ERROR`.
  Future<void> markSyncError(
    String id,
    String? error, {
    int? expectedCreatedAt,
  }) async {
    await _db.update(
      table,
      {'status': OutboxStatus.syncError.dbValue, 'last_error': error},
      where: _whereId(expectedCreatedAt),
      whereArgs: _whereIdArgs(id, expectedCreatedAt),
    );
  }

  static String _whereId(int? expectedCreatedAt) =>
      expectedCreatedAt == null ? 'id = ?' : 'id = ? AND created_at = ?';

  static List<Object> _whereIdArgs(String id, int? expectedCreatedAt) =>
      expectedCreatedAt == null ? [id] : [id, expectedCreatedAt];

  /// Reprogramme une entrée après une erreur transitoire (réseau) : reste
  /// PENDING, incrémente les tentatives, repousse la barrière de backoff.
  ///
  /// [expectedCreatedAt] : même garde que [markAcked] — une entrée ré-enfilée
  /// pendant le dispatch n'hérite ni des tentatives ni du backoff de l'ancienne.
  Future<void> reschedule(
    String id, {
    required int attempts,
    required int nextAttemptAt,
    String? lastError,
    int? expectedCreatedAt,
  }) async {
    await _db.update(
      table,
      {
        'status': OutboxStatus.pending.dbValue,
        'attempts': attempts,
        'next_attempt_at': nextAttemptAt,
        'last_error': lastError,
      },
      where: _whereId(expectedCreatedAt),
      whereArgs: _whereIdArgs(id, expectedCreatedAt),
    );
  }

  /// Repousse une entrée **en attente d'une dépendance** (pas un échec) : reste
  /// PENDING, `next_attempt_at` avancé d'un délai fixe court, **sans** toucher
  /// `attempts` (donc jamais de poison ni de backoff). Cf.
  /// `OutboxDispatchOutcome.blocked`.
  Future<void> defer(
    String id, {
    required int nextAttemptAt,
    String? reason,
    int? expectedCreatedAt,
  }) async {
    await _db.update(
      table,
      {
        'status': OutboxStatus.pending.dbValue,
        'next_attempt_at': nextAttemptAt,
        'last_error': reason,
      },
      where: _whereId(expectedCreatedAt),
      whereArgs: _whereIdArgs(id, expectedCreatedAt),
    );
  }

  /// Entrées en erreur de synchro, plus récentes d'abord — alimente la feuille
  /// de reprise (diagnostic + requeue manuel). `SYNC_ERROR` étant terminal, ces
  /// entrées ne repartent JAMAIS d'elles-mêmes : sans cette lecture, elles sont
  /// invisibles et l'écriture est perdue sans que personne ne le sache.
  Future<List<OutboxEntry>> errors({int limit = 100}) async {
    final rows = await _db.query(
      table,
      where: 'status = ?',
      whereArgs: [OutboxStatus.syncError.dbValue],
      orderBy: 'created_at DESC, rowid DESC',
      limit: limit,
    );
    return rows.map(OutboxEntry.fromMap).toList();
  }

  /// TOUTES les entrées en attente, **barrière de backoff ignorée** — à ne pas
  /// confondre avec [pendingReady], qui sélectionne ce qui doit partir MAINTENANT.
  ///
  /// Sert à expliquer une file qui ne se vide pas : les écritures d'un autre
  /// compte sont reportées à `now + 5 s` par la garde d'attribution, donc
  /// presque toujours absentes de [pendingReady] au moment où l'UI regarde.
  /// Les compter avec [pendingReady] afficherait « 0 en attente » devant une
  /// file qui en contient quatre.
  Future<List<OutboxEntry>> pendingAll({int limit = 200}) async {
    final rows = await _db.query(
      table,
      where: 'status = ?',
      whereArgs: [OutboxStatus.pending.dbValue],
      orderBy: 'created_at ASC, rowid ASC',
      limit: limit,
    );
    return rows.map(OutboxEntry.fromMap).toList();
  }

  /// Nombre d'entrées en attente qui portent un MOTIF de retenue.
  ///
  /// `defer` (attente d'une dépendance, ou écriture d'un autre compte) écrit sa
  /// raison dans `last_error` sans toucher `attempts` : une entrée PENDING qui
  /// porte un motif est donc une entrée que le moteur a rencontrée et
  /// délibérément retenue, pas une entrée fraîche qui n'a jamais été tentée.
  ///
  /// Sert à rendre la file retenue ATTEIGNABLE : sans ce compteur, la pastille
  /// n'est cliquable que sur `syncConflict`, donc une file entièrement retenue
  /// — sans aucune erreur terminale — n'ouvre aucun écran et n'explique rien.
  Future<int> heldCount() async {
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) AS c FROM $table '
      "WHERE status = ? AND last_error IS NOT NULL AND last_error <> ''",
      [OutboxStatus.pending.dbValue],
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  /// Remet une entrée terminale (`SYNC_ERROR`) en file : `PENDING`, compteur de
  /// tentatives remis à zéro, barrière de backoff effacée, dernière erreur
  /// purgée. C'est le pendant explicite du re-enqueue implicite (réécriture du
  /// même id) — seule sortie de l'état terminal pour les agrégats-**événements**
  /// (`PAYMENT`, `CLASSROOM_TRANSFER`), dont l'id d'entrée est aléatoire et donc
  /// jamais réécrit par un nouveau geste utilisateur.
  ///
  /// Sûr par construction : le push est idempotent par clé métier (`aggregateId`)
  /// — un rejeu ne duplique pas, il ré-obtient l'agrégat existant.
  ///
  /// Ne touche QUE les entrées en `SYNC_ERROR` : requeue d'une entrée déjà
  /// `PENDING` (double tap, course avec un flush en vol) est un no-op, jamais une
  /// remise à zéro d'un backoff légitime.
  Future<int> requeue(String id) {
    return _db.update(
      table,
      {
        'status': OutboxStatus.pending.dbValue,
        'attempts': 0,
        'next_attempt_at': 0,
        'last_error': null,
      },
      where: 'id = ? AND status = ?',
      whereArgs: [id, OutboxStatus.syncError.dbValue],
    );
  }

  // PAS de `discard(id)` / `delete(id)` ici, et c'est délibéré.
  //
  // Supprimer une entrée d'outbox détruit son `aggregateId` — la SEULE clé
  // d'idempotence du contrat (`PaymentInput` : « sans identifiant stable, aucune
  // idempotence n'est possible » ; le back dédoublonne par id, jamais par clé
  // métier). Deux dégâts s'ensuivent, tous deux muets :
  //  - l'agrégat local reste dans son état non-acquitté et continue d'être
  //    composé comme abouti à l'écran (un paiement reste déduit du solde) ;
  //  - pire, `PENDING_SYNC` **immunise contre le pull** (les applicateurs sautent
  //    les lignes non acquittées pour ne pas écraser une écriture locale) : la
  //    divergence devient permanente et auto-scellée, plus rien ne peut la
  //    corriger, ni le push ni le serveur.
  //
  // Un abandon sûr doit donc, dans la MÊME transaction, sortir l'agrégat métier
  // de `PENDING_SYNC` vers un état « abandonné » visible — ce qui est un travail
  // par module, pas une méthode de socle. Tant qu'il n'existe pas, ne rien
  // supprimer : une entrée qui reste en erreur est réparable, une entrée
  // supprimée ne l'est plus.

  /// L'entrée [id], ou `null` (jamais enfilée, ou purgée après accusé).
  Future<OutboxEntry?> byId(String id) async {
    final rows = await _db.query(
      table,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : OutboxEntry.fromMap(rows.first);
  }

  /// Nombre d'entrées encore en attente (badge « en attente de synchro »).
  Future<int> pendingCount() async {
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) AS c FROM $table WHERE status = ?',
      [OutboxStatus.pending.dbValue],
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  /// Nombre d'entrées en erreur de synchro (rejet métier non rejouable
  /// automatiquement) — alimente l'état « conflit » de la pastille globale.
  Future<int> errorCount() async {
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) AS c FROM $table WHERE status = ?',
      [OutboxStatus.syncError.dbValue],
    );
    return (rows.first['c'] as int?) ?? 0;
  }

  /// Retire une entrée refusée dont l'utilisateur a pris connaissance. Un geste
  /// refait depuis (même id, de nouveau en attente) reste.
  Future<int> deleteRefused(String id) {
    return _db.delete(
      table,
      where: 'id = ? AND status = ?',
      whereArgs: [id, OutboxStatus.syncError.dbValue],
    );
  }

  /// Purge les entrées acquittées (housekeeping optionnel).
  Future<int> deleteAcked() {
    return _db.delete(
      table,
      where: 'status = ?',
      whereArgs: [OutboxStatus.acked.dbValue],
    );
  }
}
