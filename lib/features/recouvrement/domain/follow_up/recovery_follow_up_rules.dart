import 'dart:convert';

import 'package:cryptography/dart.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/local_recovery_line.dart';
import 'package:school_app_flutter/features/recouvrement/domain/follow_up/recovery_follow_up.dart';
import 'package:school_app_flutter/features/recouvrement/domain/rules/recovery_rule.dart';
import 'package:uuid/uuid.dart';

/// La lecture du suivi — **la même que le serveur**, vérifiée contre
/// `test/fixtures/recouvrement/recovery-follow-up-vectors.json`, copie
/// conforme du fichier de vecteurs du back (Recouvrement v3, § 2.3).
///
/// [today] est le jour de l'école (`SchoolTime.today`), ramené à minuit.
abstract final class RecoveryFollowUpRules {
  /// L'état de [mark] : sa **propre** question, jamais la règle de l'écran.
  ///
  /// [charges] : toutes les créances de l'élève sur l'année, tous frais
  /// confondus ; seules celles des frais de la marque comptent. Une marque
  /// sur des frais que l'élève ne porte plus est levée : il n'y doit rien.
  static RecoveryMarkState markState(
    RecoveryMark mark, {
    required Iterable<RecoveryChargePosition> charges,
    PaymentPromise? promise,
    required DateTime today,
  }) {
    final question = mark.question;
    if (mark.lifted || question == null) return RecoveryMarkState.liftedManual;
    final mine = [
      for (final c in charges)
        if (question.feeCodes.contains(c.feeCode)) c.position,
    ];
    if (mine.isEmpty) return RecoveryMarkState.liftedSettled;
    final inOrder = RecoveryStanding.of(
      mine,
    ).inOrder(question.rule, threshold: question.threshold);
    if (inOrder == true) return RecoveryMarkState.liftedSettled;
    if (promise != null && _inForce(promise, today)) {
      return RecoveryMarkState.suspendedPromise;
    }
    return RecoveryMarkState.active;
  }

  /// L'effet de [promise] sous la lecture dont le verdict est [inOrder] ;
  /// `null` sans promesse vivante.
  static PaymentPromiseState? promiseState(
    PaymentPromise? promise, {
    required bool? inOrder,
    required DateTime today,
  }) {
    if (promise == null || !promise.live) return null;
    if (inOrder == true) return PaymentPromiseState.kept;
    return _inForce(promise, today)
        ? PaymentPromiseState.inForce
        : PaymentPromiseState.broken;
  }

  /// Vivante, et aujourd'hui au plus le jour promis.
  static bool _inForce(PaymentPromise promise, DateTime today) =>
      promise.live && !today.isAfter(promise.promisedFor!);

  /// Une promesse ne se crée pas pour un jour déjà passé, au jour de l'école
  /// du geste (§ 2.2, `PROMISED_FOR_IN_PAST`) — la même garde que le serveur.
  static bool promisedForAccepted(DateTime promisedFor, DateTime today) =>
      !promisedFor.isBefore(today);
}

/// L'identifiant d'une marque : **le même sur tous les postes et au serveur**
/// — RFC 4122 v5, espace de noms = l'uuid de l'élève, nom =
/// `"recovery-mark:" + id de l'année` (§ 2.1, même recette que
/// `ReenrollmentIds`). Deux postes qui marquent le même élève écrivent la
/// même ligne.
///
/// Calculé ici plutôt que par `Uuid.v5` : le paquet refuse un espace de noms
/// sans version RFC (vecteur `…0000a1`), que le serveur, lui, accepte.
abstract final class RecoveryMarkIds {
  static const Uuid _uuid = Uuid();

  static String of({
    required String studentId,
    required String academicYearId,
  }) {
    final namespace =
        Uuid.isValidUUID(
          fromString: studentId,
          validationMode: ValidationMode.nonStrict,
        )
        ? studentId
        : _uuid.v5(Namespace.url.value, 'eteelo:student:$studentId');
    final hash = const DartSha1()
        .hashSync([
          ..._bytesOf(namespace),
          ...utf8.encode('recovery-mark:${academicYearId.toLowerCase()}'),
        ])
        .bytes
        .sublist(0, 16);
    hash[6] = (hash[6] & 0x0f) | 0x50;
    hash[8] = (hash[8] & 0x3f) | 0x80;
    final hex = [
      for (final b in hash) b.toRadixString(16).padLeft(2, '0'),
    ].join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  static List<int> _bytesOf(String uuid) {
    final hex = uuid.replaceAll('-', '');
    return [
      for (var i = 0; i < 32; i += 2)
        int.parse(hex.substring(i, i + 2), radix: 16),
    ];
  }
}
