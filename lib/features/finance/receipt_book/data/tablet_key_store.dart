import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment.dart';

/// Les secrets du carnet, **par école**, dans le stockage sécurisé : la
/// génération courante, la graine Ed25519 de chaque génération, et
/// l'enregistrement rendu par le serveur.
///
/// La clé privée ne quitte jamais cet appareil. Une installation qui sert
/// deux écoles a deux paires (le serveur refuse une clé déjà enregistrée).
class TabletKeyStore {
  final FlutterSecureStorage _storage;
  final Ed25519 _algorithm;

  TabletKeyStore(this._storage, {Ed25519? algorithm})
    : _algorithm = algorithm ?? Ed25519();

  static String _generationKey(String school) => 'receipt_book.$school.gen';
  static String _seedKey(String school, int gen) =>
      'receipt_book.$school.$gen.seed';
  static String _enrollmentKey(String school) =>
      'receipt_book.$school.enrollment';

  Future<int> generation(String schoolId) async =>
      int.tryParse(await _storage.read(key: _generationKey(schoolId)) ?? '') ??
      0;

  /// Passe à la génération suivante (réenregistrement après révocation ou
  /// perte de clé) : l'id de tablette change, l'ancien n'est jamais repris.
  Future<int> nextGeneration(String schoolId) async {
    final next = await generation(schoolId) + 1;
    await _storage.write(key: _generationKey(schoolId), value: '$next');
    await _storage.delete(key: _enrollmentKey(schoolId));
    return next;
  }

  /// La paire de la génération [gen], créée et gardée au premier besoin.
  Future<SimpleKeyPair> keyPair(String schoolId, int gen) async {
    final stored = await _storage.read(key: _seedKey(schoolId, gen));
    if (stored != null && stored.isNotEmpty) {
      return _algorithm.newKeyPairFromSeed(base64Decode(stored));
    }
    final pair = await _algorithm.newKeyPair();
    final seed = await pair.extractPrivateKeyBytes();
    await _storage.write(
      key: _seedKey(schoolId, gen),
      value: base64Encode(seed),
    );
    return pair;
  }

  /// La seule clé d'une génération qui a déjà une graine — jamais créée ici.
  Future<SimpleKeyPair?> existingKeyPair(String schoolId, int gen) async {
    final stored = await _storage.read(key: _seedKey(schoolId, gen));
    if (stored == null || stored.isEmpty) return null;
    return _algorithm.newKeyPairFromSeed(base64Decode(stored));
  }

  /// Clé publique brute (32 octets) en base64url **sans remplissage** — la
  /// seule forme que le serveur accepte (`INVALID_PUBLIC_KEY` sinon).
  static Future<String> publicKeyWire(SimpleKeyPair pair) async {
    final publicKey = await pair.extractPublicKey();
    return base64Url.encode(publicKey.bytes).replaceAll('=', '');
  }

  Future<List<int>> sign(SimpleKeyPair pair, List<int> message) async =>
      (await _algorithm.sign(message, keyPair: pair)).bytes;

  Future<TabletEnrollment?> enrollment(String schoolId) async {
    final raw = await _storage.read(key: _enrollmentKey(schoolId));
    if (raw == null || raw.isEmpty) return null;
    try {
      return TabletEnrollment.tryFromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> saveEnrollment(String schoolId, TabletEnrollment value) =>
      _storage.write(
        key: _enrollmentKey(schoolId),
        value: jsonEncode(value.toJson()),
      );
}
