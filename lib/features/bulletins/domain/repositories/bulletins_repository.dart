import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_result.dart';

/// Les bulletins scellés d'une classe : la clôture, la liste et les PDF. En
/// ligne seulement : ni outbox ni cache.
abstract interface class BulletinsRepository {
  /// Scelle un bulletin par élève actif. Une reprise est sans danger : un
  /// élève déjà scellé est ignoré. Un 409 rend une [ConflictFailure] (une
  /// clôture de la classe est déjà en cours).
  Future<Either<Failure, ClotureResult>> cloturer(BulletinCible cible);

  Future<Either<Failure, List<BulletinScelle>>> bulletins(BulletinCible cible);

  /// La pièce scellée d'un élève, octet pour octet.
  Future<Either<Failure, PrintableDocument>> bulletinPdf(String bulletinId);

  /// Toutes les pièces de la cible, assemblées par le serveur, sans nouveau
  /// numéro.
  Future<Either<Failure, PrintableDocument>> classePdf(BulletinCible cible);
}
