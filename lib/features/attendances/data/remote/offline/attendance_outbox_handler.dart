import 'package:dio/dio.dart';
import 'package:school_app_flutter/core/network/api_error_parser.dart';
import 'package:school_app_flutter/features/attendances/data/remote/offline/attendance_ack_reading.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/core/offline/outbox_entry.dart';
import 'package:school_app_flutter/core/offline/outbox_sync_handler.dart';
import 'package:school_app_flutter/core/offline/sync_meta_dao.dart';
import 'package:school_app_flutter/features/attendances/data/repository/offline/attendance_pull_repository_impl.dart'
    show kAttendanceResource;
import 'package:school_app_flutter/core/offline/sync_engine.dart'
    show Clock, systemClock;
import 'package:school_app_flutter/features/attendances/data/models/offline/attendance_aggregate_request_model.dart';
import 'package:school_app_flutter/features/attendances/data/remote/offline/attendance_local_data_source.dart';
import 'package:school_app_flutter/features/attendances/data/remote/offline/attendance_sync_api.dart';
import 'package:school_app_flutter/features/attendances/data/repository/offline/attendance_day_writer.dart'
    show kAttendanceAggregateType;
import 'package:school_app_flutter/core/offline/outbox_permission_guard.dart';
import 'package:school_app_flutter/core/auth/module_access_registry.dart';

/// Le refus d'un appel dans un mois clôturé (contrat v2).
const String kAttendanceMonthClosedCode = 'MONTH_CLOSED';

/// Sonde « ces élèves ont-ils un transfert de classe pas encore synchronisé ? »
///
/// Rend le sous-ensemble de [studentIds] concerné, pour l'année donnée. Câblée
/// en DI sur `ClassroomLocalDataSource.studentsWithPendingTransfer` ; le
/// handler reste ainsi découplé du DAO Classe, comme
/// `OutboxDependencyGate` le fait pour l'arête inscription→discipline.
///
/// **Requise, jamais optionnelle.** Une garde à paramètre facultatif se câble
/// mal une fois et échoue ouverte pour toujours, sans qu'aucun test rougisse.
typedef ClassroomTransferGate =
    Future<Set<String>> Function(
      List<String> studentIds,
      String academicYearId,
    );

/// Parmi [studentIds], ceux qui ne sont pas dans l'effectif de la classe.
typedef ClassroomRosterGate =
    Future<Set<String>> Function(
      List<String> studentIds,
      String classroomId,
      String academicYearId,
    );

/// Pousse un agrégat d'appel `{session, absences[]}` (AF-2) vers
/// `POST /sync/attendance`. Idempotence serveur = **clé naturelle** + LWW.
///
/// **Garde de dépendance CLASSE → PRÉSENCE.** Le roster que lit l'appel est
/// composé (miroir ± transferts locaux en attente), celui que valide le serveur
/// ne l'est pas : l'absence d'un élève déplacé en local mais pas encore au
/// serveur fait rejeter l'agrégat ENTIER en 422, donc perd la journée complète
/// de la classe pour un seul élève. On attend (`blocked`) que le transfert soit
/// parti — attente propre, sans tentative consommée, auto-cicatrisante.
///
/// - succès → marque le jour SYNCED et rapatrie `serverUpdatedAt` +
///   `expectedCount` de la réponse (AG-3).
/// - `SUPERSEDED` → **adopte l'état canonique du gagnant** puis acquitte.
/// - rejet métier (validation / hors roster / date hors année) → failed, avec
///   la raison **du serveur** et non le libellé plat de l'intercepteur.
/// - réseau / 5xx / timeout → retry (backoff).
class AttendanceOutboxHandler implements OutboxWriteAccess, OutboxSyncHandler {
  final AttendanceSyncApi syncApi;
  final AttendanceLocalDataSource localDataSource;
  final Map<String, dynamic> requiredAuth;
  final ClassroomTransferGate pendingTransfers;
  final ClassroomRosterGate outsideRoster;
  final CurrentUserContext? currentUser;

  /// Pour reprendre la descente des appels depuis le début après un refus
  /// `MONTH_CLOSED` (cf. [dispatch]).
  final SyncMetaDao? syncMeta;
  final Clock now;

  const AttendanceOutboxHandler({
    required this.syncApi,
    required this.localDataSource,
    required this.requiredAuth,
    required this.pendingTransfers,
    required this.outsideRoster,
    this.currentUser,
    this.syncMeta,
    this.now = systemClock,
  });

  @override
  String get aggregateType => kAttendanceAggregateType;

  @override
  ModuleAccess? writeAccessFor(OutboxEntry entry) => kAttendanceRecordAccess;

  /// Un placement annulé ou refusé après l'appel laisse la marque d'un élève
  /// qui n'est pas dans la classe. Elle ne veut plus rien dire, et le serveur
  /// refuserait pour elle la journée de toute la classe : elle est retirée.
  Future<AttendanceAggregateRequestModel> _withoutStrangers(
    AttendanceAggregateRequestModel aggregate,
  ) async {
    final session = aggregate.session;
    final strangers = await outsideRoster(
      aggregate.absences.map((a) => a.studentId).toList(growable: false),
      session.classroomId,
      session.academicYearId,
    );
    if (strangers.isEmpty) return aggregate;
    await localDataSource.dropMarks(
      classroomId: session.classroomId,
      dateStr: session.attendanceDate,
      academicYearId: session.academicYearId,
      studentIds: strangers,
    );
    return AttendanceAggregateRequestModel(
      session: session,
      authorId: aggregate.authorId,
      absences: [
        for (final absence in aggregate.absences)
          if (!strangers.contains(absence.studentId)) absence,
      ],
    );
  }

  @override
  Future<OutboxDispatchResult> dispatch(OutboxEntry entry) async {
    late AttendanceAggregateRequestModel aggregate;
    try {
      aggregate = AttendanceAggregateRequestModel.fromJsonString(entry.payload);
    } catch (_) {
      // Payload corrompu : rejet définitif (ne se rejouera jamais avec succès).
      return const OutboxDispatchResult.failed('Invalid attendance payload');
    }

    // ── Attribution (ADR-010 D-05) ───────────────────────────────────────────
    // Sans auteur, le serveur ne peut rien répondre d'autre qu'un 400 :
    // `authorId` y est `@NotNull`, et la garde d'attribution ne s'exerce même
    // pas — le rejet vient de la validation du corps, en amont. Le pousser
    // brûle un aller-retour pour un refus certain, et l'issue était un `failed`
    // portant le libellé plat de l'intercepteur (« Invalid request data »), qui
    // ne disait ni la cause ni le geste.
    //
    // Le refus reste terminal — CETTE entrée-là ne passera jamais — mais il est
    // désormais réparable et le dit : réenregistrer l'appel une fois la session
    // rétablie réenfile le même jour (id d'outbox déterministe, `replace`) avec
    // un auteur, et la journée repart.
    if (aggregate.authorId == null) {
      return const OutboxDispatchResult.failed(
        'Appel enregistré sans auteur connu : le serveur le refusera toujours. '
        'Reconnectez-vous, puis réenregistrez cet appel.',
      );
    }

    // ── Dépendance CLASSE → PRÉSENCE ─────────────────────────────────────────
    // Le roster que lit l'appel est COMPOSÉ : un élève transféré en local mais
    // dont le transfert n'est pas encore parti figure déjà dans sa nouvelle
    // classe. Son absence part alors dans un agrégat que le serveur valide
    // contre SON roster (`requireAllInRoster`) et rejette ENTIER en 422 — un
    // 422 terminal, donc la journée complète de la classe perdue pour un seul
    // élève, sans qu'aucun geste depuis l'application puisse la rattraper.
    //
    // `blocked` plutôt que `retry` : attente propre (ni `attempts++`, ni
    // backoff, ni poison), qui se lève d'elle-même dès que le transfert ACKe —
    // le même traitement que l'arête inscription→discipline. L'ordre FIFO de la
    // file fait que le transfert, saisi avant, part d'ordinaire au même flush ;
    // cette garde ne mord que s'il a pris du retard ou échoué.
    if (aggregate.absences.isNotEmpty) {
      final blockedBy = await pendingTransfers(
        aggregate.absences.map((a) => a.studentId).toList(growable: false),
        aggregate.session.academicYearId,
      );
      if (blockedBy.isNotEmpty) {
        return OutboxDispatchResult.blocked(
          'Transfert de classe non synchronisé pour '
          '${blockedBy.length} élève(s) absent(s) ou en retard — l\'appel repartira '
          'dès que le transfert sera passé.',
        );
      }
      aggregate = await _withoutStrangers(aggregate);
    }

    try {
      final response = await syncApi.submitAttendance(requiredAuth, aggregate);
      final session = aggregate.session;

      // SUPERSEDED : le serveur est sorti AVANT toute écriture — notre version
      // a perdu l'arbitrage, rien de ce qu'on a envoyé n'a été retenu.
      //
      // Deux mauvaises réponses, écartées :
      //  - acquitter en marquant la journée SYNCED avec NOS valeurs affichait
      //    « succès » sur des données que le serveur n'a pas ; divergence muette ;
      //  - échouer en laissant la ligne `PENDING_SYNC` la rendait invisible au
      //    pull (`applyPulledSessions` saute le non-synchronisé) pendant que le
      //    curseur keyset dépasse le gagnant : journée gelée dans les deux sens.
      //
      // La bonne réponse est celle que le contrat prévoit : le serveur renvoie
      // l'état gagnant précisément pour qu'on s'y réaligne. On l'adopte — y
      // compris son jeton LWW, sans quoi on reperdrait tous les arbitrages
      // suivants (cf. [_adoptedLwwToken] : le contrat ne porte pas ce jeton,
      // on le reconstitue) — et on acquitte : l'entrée n'a plus rien à pousser,
      // et l'écran montre désormais la vérité du serveur au lieu d'une version
      // fantôme.
      if (response.isSuperseded) {
        await localDataSource.adoptCanonicalDay(
          classroomId: session.classroomId,
          dateStr: session.attendanceDate,
          academicYearId: session.academicYearId,
          canonicalAbsences: response.canonicalAbsences(now),
          updatedAt: response.adoptedLwwToken(now),
          syncedAt: now(),
          serverUpdatedAt: response.serverUpdatedAt,
          expectedCount: response.expectedCount,
        );
        return const OutboxDispatchResult.acked();
      }

      await localDataSource.markDaySynced(
        classroomId: session.classroomId,
        dateStr: session.attendanceDate,
        academicYearId: session.academicYearId,
        syncedAt: now(),
        serverUpdatedAt: response.serverUpdatedAt,
        expectedCount: response.expectedCount,
      );
      return const OutboxDispatchResult.acked();
    } on DioException catch (e) {
      final failure = e.error;
      // Le corps d'erreur porte la RAISON (`ApiErrorResponse.message`) :
      // « Student not in the active roster of this class: … », « Unknown or
      // empty classroom: … », « Attendance date … is outside academic year … ».
      // L'intercepteur, lui, aplatit TOUT 400/422 sur la constante « Invalid
      // request data » — c'est ce qui rendait ces refus illisibles dans la
      // feuille de reprise, où l'utilisateur n'avait plus qu'un rejet muet. On
      // ne s'en sert que sur les issues TERMINALES, les seules qu'il doive
      // lire ; un transitoire garde le message réseau, plus utile. Même lecture
      // que les handlers inscription et évaluation.
      final serverMessage = ApiErrorParser.serverMessageOf(e.response);
      // Un mois clôturé ne reçoit plus d'appel : refus terminal, dit en clair
      // (le serveur l'évalue APRÈS l'arbitrage LWW — un renvoi périmé reçoit
      // `SUPERSEDED`, jamais ce refus).
      if (ApiErrorParser.detailCodeOf(e.response) ==
          kAttendanceMonthClosedCode) {
        // La journée locale ne sera jamais acceptée, et, restée en attente,
        // le pull la sauterait : elle afficherait pour toujours ce que le
        // serveur a refusé. On l'oublie et on reprend la descente depuis le
        // début pour qu'elle revienne telle que le serveur la tient.
        final session = aggregate.session;
        await localDataSource.discardDay(
          classroomId: session.classroomId,
          dateStr: session.attendanceDate,
          academicYearId: session.academicYearId,
        );
        await syncMeta?.setCursor(
          kAttendanceResource,
          cursor: null,
          syncedAt: now(),
        );
        return const OutboxDispatchResult.failed(
          'Mois clôturé : cet appel ne peut plus être modifié. La journée '
          'reprend l\'appel tel que le serveur le tient.',
        );
      }
      if (failure is ValidationFailure || failure is NotFoundFailure) {
        return OutboxDispatchResult.failed(
          serverMessage ?? (failure is Failure ? failure.message : 'Rejected'),
        );
      }
      // 403 = garde d'attribution serveur (`SyncAttributionGuard` : l'uid du
      // jeton diffère de l'`authorId` estampillé à la saisie). Le refus porte
      // sur le JETON PRÉSENTÉ, pas sur l'écriture : la même entrée passera
      // telle quelle dès que son auteur se reconnectera.
      //
      // D'où la distinction, et non un `failed` uniforme :
      //  - auteur ≠ utilisateur courant (tablette partagée, cas nominal) →
      //    `blocked` : attente PROPRE, sans consommer de tentative ni de poison,
      //    auto-cicatrisante à la reconnexion de l'auteur. Même traitement que
      //    les handlers notes et évaluation.
      //  - auteur == utilisateur courant, sans `detailCode` → un droit a été
      //    retiré au compte : l'appel est retenu jusqu'à son retour, jamais
      //    détruit — la présence n'a pas de rejeu manuel (ADR-014 §13.3) ;
      //  - sinon → refus du serveur, terminal, plutôt que 50 appels réseau
      //    pour le même refus.
      // NB : l'intercepteur mappe 401 ET 403 sur `UnauthorizedFailure`, on
      // discrimine donc sur le code HTTP.
      if (e.response?.statusCode == 403) {
        final uid = currentUser?.uid;
        final authorId = aggregate.authorId;
        if (authorId != null && uid != null && authorId != uid) {
          return OutboxDispatchResult.foreignAuthor;
        }
        if (isOutboxPermissionDenial(e)) {
          return const OutboxDispatchResult.permissionDenied();
        }
        return OutboxDispatchResult.failed(
          serverMessage ?? (failure is Failure ? failure.message : 'Forbidden'),
        );
      }
      // Réseau / 5xx / timeout / 401 → transitoire.
      return OutboxDispatchResult.retry(
        failure is Failure ? failure.message : e.message,
      );
    } catch (e) {
      return OutboxDispatchResult.retry(e.toString());
    }
  }
}
