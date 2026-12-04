import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/finance/offline/domain/receipt_book/receipt_book_flag_reader.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_book_qr_signer.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment_repository.dart';

class _School implements ReceiptBookFlagReader {
  String? base = 'https://verify.staging.example';
  @override
  Future<bool> receiptBookNumbering() async => true;
  @override
  Future<String?> receiptVerifyBaseUrl() async => base;
}

class _Enrollment implements TabletEnrollmentRepository {
  final SimpleKeyPair pair;
  TabletEnrollment? value = const TabletEnrollment(
    deviceId: 'dev-1',
    code: 'C2',
    label: 'Hall',
    generation: 0,
  );
  _Enrollment(this.pair);

  @override
  Future<TabletEnrollment?> current() async => value;
  @override
  Future<Either<Failure, TabletEnrollment>> enroll(String label) =>
      throw UnimplementedError();
  @override
  Future<Either<Failure, TabletEnrollment>> reenroll(String label) =>
      throw UnimplementedError();
  @override
  Future<void> markRevoked(DateTime at) async {}
  @override
  Future<List<int>?> sign(List<int> message) async =>
      (await Ed25519().sign(message, keyPair: pair)).bytes;
}

/// FAC-13 — le QR signé ne sort que s'il sera reconnu authentique.
void main() {
  late SimpleKeyPair pair;
  late _School school;
  late _Enrollment enrollment;

  setUp(() async {
    pair = await Ed25519().newKeyPairFromSeed(List<int>.filled(32, 7));
    school = _School();
    enrollment = _Enrollment(pair);
  });

  Future<String?> sign({String deviceId = 'dev-1'}) =>
      ReceiptBookQrSigner(school, enrollment).urlFor(
        deviceId: deviceId,
        receiptNumber: 'CF-RC-2627-C2-000437',
        paymentId: 'p-1',
        paidAt: DateTime.utc(2026, 12, 4, 9),
        tendered: const [Money(2000, 'USD')],
        studentId: 's-1',
      );

  test(
    'signé par la clé de la tablette, sur la base de l environnement',
    () async {
      final url = (await sign())!;
      expect(url, startsWith('https://verify.staging.example/v/'));
      final parts = url.split('/v/').last.split('.');
      String pad(String s) => s.padRight((s.length + 3) ~/ 4 * 4, '=');
      final payload = base64Url.decode(pad(parts[0]));
      final signature = base64Url.decode(pad(parts[1]));
      final ok = await Ed25519().verify(
        payload,
        signature: Signature(
          signature,
          publicKey: await pair.extractPublicKey(),
        ),
      );
      expect(ok, isTrue);
      expect(
        utf8.decode(payload),
        startsWith('1|dev-1|CF-RC-2627-C2-000437|p-1|'),
      );
    },
  );

  test('base de vérification inconnue : pas de QR', () async {
    school.base = null;
    expect(await sign(), isNull);
  });

  test('versement d une autre génération : pas de QR', () async {
    expect(await sign(deviceId: 'dev-0'), isNull);
  });

  test('tablette révoquée ou pas enregistrée : pas de QR', () async {
    enrollment.value = TabletEnrollment(
      deviceId: 'dev-1',
      code: 'C2',
      label: 'Hall',
      generation: 0,
      revokedAt: DateTime.utc(2026, 12, 1),
    );
    expect(await sign(), isNull);
    enrollment.value = null;
    expect(await sign(), isNull);
  });
}
