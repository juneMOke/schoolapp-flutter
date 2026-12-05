import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/documents/domain/signed_qr/signed_receipt_qr.dart';

/// Le vecteur du serveur (S1-3) : Ed25519 est déterministe, la tablette doit
/// redonner EXACTEMENT la même URL.
void main() {
  const payload =
      '1|7f3c1a2e-0b4d-4c5e-8f60-112233445566|CF-RC-2627-C2-000437|'
      '0a1b2c3d-4e5f-4a6b-8c7d-8e9fa0b1c2d3|1796289342|11500000CDF+2000USD|'
      'sk4XVYOe5zc';
  const expectedUrl =
      'https://verify.eteeloconnect.com/v/MXw3ZjNjMWEyZS0wYjRkLTRjNWUtOGY2MC0x'
      'MTIyMzM0NDU1NjZ8Q0YtUkMtMjYyNy1DMi0wMDA0Mzd8MGExYjJjM2QtNGU1Zi00YTZiLThj'
      'N2QtOGU5ZmEwYjFjMmQzfDE3OTYyODkzNDJ8MTE1MDAwMDBDREYrMjAwMFVTRHxzazRYVllP'
      'ZTV6Yw.o34h_d5jDhUpDT-U1IGVTv6L04fmQ22L_g9gt0UIOGWtRrGDG9QVZNzsiAQ2gBWy'
      'GtvXCJ5DsdsjsHcvgh42Ag';

  Future<SimpleKeyPair> serverKey() =>
      Ed25519().newKeyPairFromSeed(List<int>.generate(32, (i) => i + 1));

  test('la clé publique du vecteur', () async {
    final pub = await (await serverKey()).extractPublicKey();
    expect(
      base64Url.encode(pub.bytes).replaceAll('=', ''),
      'ebVWLo_mVPlAeLES6KmLp5AfhTrmlb7X4OORC60ElmQ',
    );
  });

  test('l URL signée est celle du serveur, au caractère près', () async {
    final url = await SignedReceiptQr.url(
      baseUrl: 'https://verify.eteeloconnect.com',
      payload: payload,
      keyPair: await serverKey(),
    );
    expect(url, expectedUrl);
    expect(url.length, 308);
  });

  test('la chaîne se compose dans l ordre du contrat', () async {
    final built = await SignedReceiptQr.payload(
      deviceId: '7f3c1a2e-0b4d-4c5e-8f60-112233445566',
      receiptNumber: 'CF-RC-2627-C2-000437',
      paymentId: '0a1b2c3d-4e5f-4a6b-8c7d-8e9fa0b1c2d3',
      paidAt: DateTime.fromMillisecondsSinceEpoch(1796289342000, isUtc: true),
      tendered: const [Money(2000, 'USD'), Money(11500000, 'CDF')],
      studentId: 'x',
    );
    expect(
      built.split('|').take(6).join('|'),
      payload.split('|').take(6).join('|'),
    );
  });

  test('perçu : additionné par devise, trié', () {
    expect(
      SignedReceiptQr.tenderedField(const [
        Money(1000, 'USD'),
        Money(500, 'CDF'),
        Money(1000, 'USD'),
      ]),
      '500CDF+2000USD',
    );
  });

  test('empreinte de l élève : insensible à la casse, 11 caractères', () async {
    final a = await SignedReceiptQr.studentDigest('ABC-def');
    expect(a, await SignedReceiptQr.studentDigest('abc-DEF'));
    expect(a.length, 11);
  });
}
