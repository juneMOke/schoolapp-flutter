import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:school_app_flutter/core/money/money.dart';

/// Le QR signé d'un reçu de carnet (audit FAC-13, contrat S1 §4) :
/// `{base}/v/{charge}.{signature}`, vérifiable par le serveur avec la clé
/// publique enrôlée de la tablette, **sans réseau au moment d'imprimer**.
///
/// - charge : base64url sans remplissage de
///   `1|deviceId|receiptNumber|paymentId|paidAt (s epoch)|perçu|élève` ;
/// - perçu : centimes + devise, triés par devise, joints par `+`
///   (`11500000CDF+2000USD`) ;
/// - élève : 8 premiers octets de SHA-256(studentId en minuscules), en
///   base64url — rapprocher, jamais identifier : aucun nom (Q8) ;
/// - signature : Ed25519 sur les octets UTF-8 de la chaîne (pas du base64).
///
/// ⚠️ Seulement avec un numéro de **carnet** : le serveur compare le numéro
/// accepté, un QR sans lui (ou avec un numéro refusé) se lit « non
/// authentique ».
abstract final class SignedReceiptQr {
  static const String version = '1';

  /// La chaîne signée, champ par champ.
  static Future<String> payload({
    required String deviceId,
    required String receiptNumber,
    required String paymentId,
    required DateTime paidAt,
    required Iterable<Money> tendered,
    required String studentId,
  }) async => [
    version,
    deviceId,
    receiptNumber,
    paymentId,
    paidAt.toUtc().millisecondsSinceEpoch ~/ 1000,
    tenderedField(tendered),
    await studentDigest(studentId),
  ].join('|');

  /// Le perçu, une entrée par devise (additionnée), triée par devise.
  static String tenderedField(Iterable<Money> tendered) {
    final byCurrency = <String, int>{};
    for (final m in tendered) {
      byCurrency[m.currency] = (byCurrency[m.currency] ?? 0) + m.amountInCents;
    }
    final currencies = byCurrency.keys.toList()..sort();
    return [for (final c in currencies) '${byCurrency[c]}$c'].join('+');
  }

  /// L'empreinte de l'élève : 8 octets de SHA-256, base64url sans `=`.
  static Future<String> studentDigest(String studentId) async {
    final hash = await Sha256().hash(utf8.encode(studentId.toLowerCase()));
    return _b64(hash.bytes.sublist(0, 8));
  }

  /// L'URL complète, signée par la clé de la tablette.
  static Future<String> url({
    required String baseUrl,
    required String payload,
    required SimpleKeyPair keyPair,
  }) async {
    final bytes = utf8.encode(payload);
    final signature = await Ed25519().sign(bytes, keyPair: keyPair);
    return '$baseUrl/v/${_b64(bytes)}.${_b64(signature.bytes)}';
  }

  /// L'URL, d'une signature faite ailleurs (la clé ne quitte pas son
  /// coffre).
  static String urlFromSignature({
    required String baseUrl,
    required String payload,
    required List<int> signature,
  }) => '$baseUrl/v/${_b64(utf8.encode(payload))}.${_b64(signature)}';

  static String _b64(List<int> bytes) =>
      base64Url.encode(bytes).replaceAll('=', '');
}
