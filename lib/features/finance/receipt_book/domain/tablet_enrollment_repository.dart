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

  /// Réenregistre la tablette (en ligne, direction) après une révocation ou
  /// un identifiant déjà pris : génération suivante, donc nouvelle clé,
  /// nouvel id, et un nouveau code de caisse rendu par le serveur.
  Future<Either<Failure, TabletEnrollment>> reenroll(String label);

  /// Le serveur ne reconnaît plus la tablette (`DEVICE_NOT_ENROLLED`), ou la
  /// direction vient de la révoquer : elle se tient pour révoquée depuis
  /// [at], ne signe plus, et ses plages locales sont closes. Sans effet si
  /// elle n'est pas enregistrée.
  Future<void> markRevoked(DateTime at);

  /// Signe [message] (octets UTF-8) avec la clé privée de la génération
  /// courante — pour le QR signé (S1-3). `null` sans clé.
  Future<List<int>?> sign(List<int> message);
}
