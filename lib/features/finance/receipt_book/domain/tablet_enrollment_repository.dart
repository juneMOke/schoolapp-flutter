import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/finance/receipt_book/domain/tablet_enrollment.dart';

/// L'enregistrement de cette tablette pour l'école courante (contrat S1 §1).
abstract class TabletEnrollmentRepository {
  /// Ce que la tablette sait d'elle-même, sans réseau ; `null` si elle n'est
  /// pas enregistrée pour cette école.
  Future<TabletEnrollment?> current();

  /// Enregistre la tablette (en ligne, direction) : crée la paire de clés de
  /// la génération courante si besoin, envoie la clé publique, garde le code
  /// de caisse rendu. Rejouable : même id, même clé ⇒ même réponse.
  Future<Either<Failure, TabletEnrollment>> enroll(String label);

  /// Signe [message] (octets UTF-8) avec la clé privée de la génération
  /// courante — pour le QR signé (S1-3). `null` sans clé.
  Future<List<int>?> sign(List<int> message);
}
