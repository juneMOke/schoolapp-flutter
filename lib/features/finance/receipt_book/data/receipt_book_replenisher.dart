import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/features/finance/offline/domain/receipt_book/receipt_book_flag_reader.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_book_api.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_book_guard.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_range_dao.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/receipt_book_refusal.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment_repository.dart';

/// Garde le carnet de la tablette approvisionné (contrat S1 §2) : une plage
/// de 200 numéros est demandée dès qu'il en reste moins de [threshold], tant
/// que le réseau le permet. Ne bloque jamais un encaissement : sans numéro,
/// le ticket garde son numéro provisoire.
///
/// **Après une perte de la base locale** (tablette enregistrée, aucune trace
/// du carnet), les plages que le serveur croit ouvertes sont CLOSES avant
/// toute nouvelle réservation : leurs numéros ont pu être imprimés sur des
/// versements perdus avec la base, et ne doivent jamais resservir.
class ReceiptBookReplenisher {
  static const int threshold = 20;

  final ReceiptBookFlagReader _flag;
  final TabletEnrollmentRepository _enrollment;
  final ReceiptRangeDao _dao;
  final ReceiptBookApi _api;
  final IdGenerator _ids;
  final Future<String?> Function() _currentYearId;
  final int Function() _nowMs;

  bool _running = false;

  ReceiptBookReplenisher({
    required ReceiptBookFlagReader flag,
    required TabletEnrollmentRepository enrollment,
    required ReceiptRangeDao dao,
    required ReceiptBookApi api,
    required IdGenerator ids,
    required Future<String?> Function() currentYearId,
    int Function()? nowMs,
  }) : _flag = flag,
       _enrollment = enrollment,
       _dao = dao,
       _api = api,
       _ids = ids,
       _currentYearId = currentYearId,
       _nowMs = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch);

  /// Une passe ; silencieuse, et sans effet si une autre est déjà en cours.
  Future<void> replenish() async {
    if (_running) return;
    _running = true;
    try {
      await _replenish();
    } catch (_) {
      // Le carnet est un confort du ticket, jamais une condition de
      // l'encaissement : une passe ratée se rejoue au cycle suivant.
    } finally {
      _running = false;
    }
  }

  Future<void> _replenish() async {
    if (!await _flag.receiptBookNumbering()) return;
    final enrolled = await _enrollment.current();
    if (enrolled == null || enrolled.isRevoked) return;
    final deviceId = enrolled.deviceId;
    final yearId = await _currentYearId();
    if (yearId == null || yearId.isEmpty) return;

    if (!await _dao.hasLocalState(deviceId)) {
      if (!await _returnServerRanges(deviceId)) return;
    } else {
      await _closeWhatTheServerClosed(deviceId);
    }
    if (await _dao.available(deviceId, yearId) >= threshold) return;

    var requestId = await _dao.pendingRequest(deviceId, yearId);
    if (requestId == null) {
      requestId = _ids.newId();
      await _dao.addRequest(
        id: requestId,
        deviceId: deviceId,
        academicYearId: yearId,
        nowMs: _nowMs(),
      );
    }
    final id = requestId;
    final result = await guardReceiptBook(
      () => _api.reserve(
        requestId: id,
        deviceId: deviceId,
        academicYearId: yearId,
      ),
    );
    await result.fold((failure) async {
      if (await _revokedIfRefused(failure, deviceId)) return;
      // Une demande que le serveur ne rendra jamais : l'oublier, la suivante
      // partira sous un autre id. Tout le reste (réseau, carnet désactivé,
      // épuisé) se rejoue tel quel.
      if (failure is ReceiptBookRefusalFailure &&
          (failure.refusal == ReceiptBookRefusal.rangeIdConflict ||
              failure.refusal == ReceiptBookRefusal.unknownAcademicYear)) {
        await _dao.dropRequest(id);
      }
    }, (range) => _dao.saveRange(range, yearId));
  }

  /// Une plage close côté serveur (fin d'année, révocation, rendue) ne sert
  /// plus ici : un numéro pris dedans serait refusé (`VOIDED`). Réseau
  /// indisponible : rien ne change, la passe suivante y reviendra.
  Future<void> _closeWhatTheServerClosed(String deviceId) async {
    final local = await _dao.openRangeIds(deviceId);
    if (local.isEmpty) return;
    final open = await guardReceiptBook(() => _api.openRanges(deviceId));
    await open.fold((failure) => _revokedIfRefused(failure, deviceId), (
      ranges,
    ) async {
      final stillOpen = {for (final r in ranges) r.rangeId};
      final now = DateTime.fromMillisecondsSinceEpoch(_nowMs(), isUtc: true);
      for (final rangeId in local) {
        if (!stillOpen.contains(rangeId)) await _dao.markClosed(rangeId, now);
      }
    });
  }

  /// `DEVICE_NOT_ENROLLED` : le serveur ne reconnaît plus cette tablette
  /// (révoquée par la direction, ou inconnue). Elle se tient pour révoquée —
  /// plus de signature — et ferme ses plages locales : le serveur les a
  /// closes, un numéro pris dedans serait refusé (`VOIDED`).
  Future<bool> _revokedIfRefused(Failure failure, String deviceId) async {
    if (failure is! ReceiptBookRefusalFailure ||
        failure.refusal != ReceiptBookRefusal.deviceNotEnrolled) {
      return false;
    }
    final now = DateTime.fromMillisecondsSinceEpoch(_nowMs(), isUtc: true);
    for (final rangeId in await _dao.openRangeIds(deviceId)) {
      await _dao.markClosed(rangeId, now);
    }
    await _enrollment.markRevoked(now);
    return true;
  }

  /// Déclare au serveur des numéros que la tablette n'utilisera pas
  /// (`SPOILED` ticket gâché, `SKIPPED` numéro sauté, `OTHER`), en ligne.
  /// Rend le statut de chaque numéro (`VOIDED`, `ALREADY_VOID`, `REJECTED`),
  /// ou `null` si l'appel n'a pas abouti — à rejouer sous le même [requestId].
  Future<Map<String, String>?> declareUnused({
    required String requestId,
    required String deviceId,
    required Map<String, String> reasonByNumber,
  }) async {
    final result = await guardReceiptBook(
      () => _api.declareVoids(
        requestId: requestId,
        deviceId: deviceId,
        reasonByNumber: reasonByNumber,
      ),
    );
    return result.fold((_) => null, (statuses) => statuses);
  }

  /// Clôt (`RETURNED`) chaque plage que le serveur croit ouverte. `false` si
  /// l'une n'a pas pu l'être : on ne réserve rien tant que ce n'est pas fait.
  Future<bool> _returnServerRanges(String deviceId) async {
    final open = await guardReceiptBook(() => _api.openRanges(deviceId));
    return open.fold(
      (failure) async {
        await _revokedIfRefused(failure, deviceId);
        return false;
      },
      (ranges) async {
        for (final range in ranges) {
          final closed = await guardReceiptBook(
            () => _api.close(range.rangeId),
          );
          if (closed.isLeft()) return false;
        }
        return true;
      },
    );
  }
}
