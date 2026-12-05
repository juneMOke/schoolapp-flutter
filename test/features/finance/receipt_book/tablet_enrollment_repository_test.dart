import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/device/device_identity_service.dart';
import 'package:school_app_flutter/core/offline/current_user_context.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/tablet_enrollment_api.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/tablet_enrollment_repository_impl.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/tablet_key_store.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment.dart';
import 'package:school_app_flutter/features/finance/receipt_book/data/receipt_range_dao.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/receipt_range.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';

import '../../offline_full_db.dart';

class _Api extends Mock implements TabletEnrollmentApi {}

/// FAC-01 / S1 §1 — enregistrer la tablette, garder sa clé, signer.
void main() {
  late _Api api;
  late TabletEnrollmentRepositoryImpl repository;
  late TabletKeyStore keys;
  const install = '3f8c2a1e-6b7d-4e2f-9a10-0c1d2e3f4a5b';

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({
      'device_installation_id': install,
    });
    const storage = FlutterSecureStorage();
    keys = TabletKeyStore(storage);
    api = _Api();
    final user = CurrentUserContext()..set('u-1', schoolId: 'school-a');
    repository = TabletEnrollmentRepositoryImpl(
      keys: keys,
      api: api,
      identity: const DeviceIdentityService(storage, Uuid()),
      currentUser: user,
    );
  });

  void answer() =>
      when(
        () => api.enroll(
          deviceId: any(named: 'deviceId'),
          label: any(named: 'label'),
          publicKey: any(named: 'publicKey'),
          generation: any(named: 'generation'),
        ),
      ).thenAnswer(
        (i) async => TabletEnrollment(
          deviceId: i.namedArguments[#deviceId] as String,
          code: 'C2',
          label: i.namedArguments[#label] as String,
          generation: i.namedArguments[#generation] as int,
        ),
      );

  test('clé publique brute, base64url sans remplissage', () async {
    answer();
    final result = await repository.enroll(' Caisse du hall ');
    expect(result.isRight(), isTrue);
    final publicKey =
        verify(
              () => api.enroll(
                deviceId: any(named: 'deviceId'),
                label: 'Caisse du hall',
                publicKey: captureAny(named: 'publicKey'),
                generation: 0,
              ),
            ).captured.single
            as String;
    expect(publicKey.contains('='), isFalse);
    expect(base64Url.decode('$publicKey='), hasLength(32));
  });

  test('l id envoyé est celui de l école, génération 0', () async {
    answer();
    final result = await repository.enroll('Caisse');
    final enrolled = result.getOrElse(() => throw StateError('échec'));
    expect(
      enrolled.deviceId,
      DeviceIdentityService.schoolDeviceId(install, 'school-a'),
    );
    expect(await repository.current(), enrolled);
  });

  test('rejouer réutilise la même clé', () async {
    answer();
    await repository.enroll('Caisse');
    await repository.enroll('Caisse');
    final keysSent = verify(
      () => api.enroll(
        deviceId: any(named: 'deviceId'),
        label: any(named: 'label'),
        publicKey: captureAny(named: 'publicKey'),
        generation: any(named: 'generation'),
      ),
    ).captured;
    expect(keysSent.toSet(), hasLength(1));
  });

  test('la signature se vérifie avec la clé enregistrée', () async {
    answer();
    await repository.enroll('Caisse');
    final message = utf8.encode('1|dev|CF-RC-2627-C2-000001');
    final signature = await repository.sign(message);
    expect(signature, hasLength(64));
    final pair = await keys.existingKeyPair('school-a', 0);
    final ok = await Ed25519().verify(
      message,
      signature: Signature(
        signature!,
        publicKey: await pair!.extractPublicKey(),
      ),
    );
    expect(ok, isTrue);
  });

  test('pas enregistrée : pas de signature', () async {
    expect(await repository.sign([1, 2, 3]), isNull);
    expect(await repository.current(), isNull);
  });

  test(
    'génération suivante : nouvel id, ancien enregistrement oublié',
    () async {
      answer();
      await repository.enroll('Caisse');
      expect(await keys.nextGeneration('school-a'), 1);
      expect(await repository.current(), isNull);
      await repository.enroll('Caisse');
      final enrolled = await repository.current();
      expect(enrolled!.generation, 1);
      expect(
        enrolled.deviceId,
        DeviceIdentityService.schoolDeviceId(
          install,
          'school-a',
          generation: 1,
        ),
      );
    },
  );

  test('révoquée : plus de signature, l enregistrement est gardé', () async {
    answer();
    await repository.enroll('Caisse');
    await repository.markRevoked(DateTime.utc(2026, 12, 4, 9));
    final enrolled = await repository.current();
    expect(enrolled!.isRevoked, isTrue);
    expect(enrolled.code, 'C2');
    expect(await repository.sign([1, 2, 3]), isNull);
  });

  test('réenregistrer : génération suivante, nouvelle clé, signe de '
      'nouveau', () async {
    answer();
    await repository.enroll('Caisse');
    final first = await repository.current();
    await repository.markRevoked(DateTime.utc(2026, 12, 4, 9));
    final result = await repository.reenroll('Caisse');
    expect(result.isRight(), isTrue);
    final again = await repository.current();
    expect(again!.generation, 1);
    expect(again.isRevoked, isFalse);
    expect(again.deviceId, isNot(first!.deviceId));
    final keysSent = verify(
      () => api.enroll(
        deviceId: any(named: 'deviceId'),
        label: any(named: 'label'),
        publicKey: captureAny(named: 'publicKey'),
        generation: any(named: 'generation'),
      ),
    ).captured;
    expect(keysSent.toSet(), hasLength(2));
    expect(await repository.sign([1, 2, 3]), hasLength(64));
  });

  group('plages locales (revue : un numéro déclaré non utilisé ne sort '
      'jamais)', () {
    late Database db;
    late ReceiptRangeDao ranges;
    late TabletEnrollmentRepositoryImpl withRanges;

    setUp(() async {
      db = await openFullOfflineDb();
      ranges = ReceiptRangeDao(db);
      withRanges = TabletEnrollmentRepositoryImpl(
        keys: keys,
        api: api,
        identity: const DeviceIdentityService(FlutterSecureStorage(), Uuid()),
        currentUser: CurrentUserContext()..set('u-1', schoolId: 'school-a'),
        ranges: ranges,
      );
      answer();
    });

    tearDown(() => db.close());

    Future<String> stocked() async {
      await withRanges.enroll('Caisse');
      final id = (await withRanges.current())!.deviceId;
      await ranges.saveRange(
        ReceiptRange(
          requestId: 'r1',
          rangeId: 'range-1',
          deviceId: id,
          prefix: 'CF-RC-2627-C2-',
          first: 1,
          last: 200,
        ),
        'y-1',
      );
      return id;
    }

    test(
      'révoquée (par la direction ou constatée) : plus aucun numéro',
      () async {
        final id = await stocked();
        await withRanges.markRevoked(DateTime.utc(2026, 12, 4, 9));
        expect(
          await ReceiptRangeDao.takeNext(
            db,
            deviceId: id,
            academicYearId: 'y-1',
          ),
          isNull,
        );
      },
    );

    test(
      'réenregistrer, même sans réseau : l ancien id ne sert plus',
      () async {
        final id = await stocked();
        when(
          () => api.enroll(
            deviceId: any(named: 'deviceId'),
            label: any(named: 'label'),
            publicKey: any(named: 'publicKey'),
            generation: any(named: 'generation'),
          ),
        ).thenThrow(Exception('hors ligne'));
        await withRanges.reenroll('Caisse');
        expect(
          await ReceiptRangeDao.takeNext(
            db,
            deviceId: id,
            academicYearId: 'y-1',
          ),
          isNull,
        );
      },
    );
  });
}
