import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';

/// Les pièces d'un paiement composées par le serveur, en ligne seulement.
abstract interface class PayrollPaymentDocuments {
  /// La feuille d'émargement des agents en espèces restant à verser
  /// (contrat Paie v2, §7) : ni séquence, ni archive.
  Future<Either<Failure, Uint8List>> signatureSheet(String paymentId);
}
