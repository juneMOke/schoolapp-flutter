import 'package:school_app_flutter/core/money/money.dart';

/// Qui sait signer le QR d'un reçu de carnet sur cette tablette (audit
/// FAC-13) : la clé de la tablette enregistrée, et la base de vérification
/// de l'environnement. `null` dès qu'il manque quelque chose — le ticket sort
/// alors sans QR signé, jamais avec un QR faux.
abstract interface class SignedReceiptQrSource {
  Future<String?> urlFor({
    required String deviceId,
    required String receiptNumber,
    required String paymentId,
    required DateTime paidAt,
    required List<Money> tendered,
    required String studentId,
  });
}
