import 'dart:convert';

import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/features/documents/domain/signed_qr/signed_receipt_qr.dart';
import 'package:school_app_flutter/features/documents/domain/signed_qr/signed_receipt_qr_source.dart';
import 'package:school_app_flutter/features/finance/offline/domain/receipt_book/receipt_book_flag_reader.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment_repository.dart';

/// Le QR signé d'un reçu de carnet, par la clé de cette tablette (S1-3).
///
/// Refuse (`null`) plutôt que d'imprimer un QR que la page `/v/` dirait « non
/// authentique » :
/// - base de vérification pas encore dite par le serveur (environnement) ;
/// - tablette pas enregistrée, ou révoquée ;
/// - versement encaissé sous un AUTRE id de tablette (génération précédente,
///   autre école) : la clé d'aujourd'hui ne vaut pas pour lui.
class ReceiptBookQrSigner implements SignedReceiptQrSource {
  final ReceiptBookFlagReader _school;
  final TabletEnrollmentRepository _enrollment;

  const ReceiptBookQrSigner(this._school, this._enrollment);

  @override
  Future<String?> urlFor({
    required String deviceId,
    required String receiptNumber,
    required String paymentId,
    required DateTime paidAt,
    required List<Money> tendered,
    required String studentId,
  }) async {
    try {
      final base = await _school.receiptVerifyBaseUrl();
      if (base == null || tendered.isEmpty) return null;
      final enrolled = await _enrollment.current();
      if (enrolled == null ||
          enrolled.isRevoked ||
          enrolled.deviceId != deviceId) {
        return null;
      }
      final payload = await SignedReceiptQr.payload(
        deviceId: deviceId,
        receiptNumber: receiptNumber,
        paymentId: paymentId,
        paidAt: paidAt,
        tendered: tendered,
        studentId: studentId,
      );
      final signature = await _enrollment.sign(utf8.encode(payload));
      if (signature == null) return null;
      return SignedReceiptQr.urlFromSignature(
        baseUrl: base,
        payload: payload,
        signature: signature,
      );
    } catch (_) {
      return null;
    }
  }
}
