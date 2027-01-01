import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cours.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_edition.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_remise_resultat.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_liste.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_task.dart';

/// Les bulletins scellés d'une classe : la clôture (en ligne, en arrière-plan
/// sur le serveur), la liste et les PDF (lus en ligne, gardés sur la
/// tablette). Ni outbox ni flux de synchronisation.
abstract interface class BulletinsRepository {
  /// Lance la clôture et rend la tâche, sans attendre les PDF. Une tâche déjà
  /// en cours pour la même cible est rendue telle quelle.
  Future<Either<Failure, ClotureTask>> cloturer(BulletinCible cible);

  /// Où en est une clôture lancée.
  Future<Either<Failure, ClotureTask>> cloture(String clotureId);

  /// La liste de la cible ; hors ligne, la copie gardée s'il y en a une.
  Future<Either<Failure, BulletinsListe>> bulletins(BulletinCible cible);

  /// La pièce scellée d'un élève : la copie gardée si elle a l'empreinte de
  /// la liste, sinon le serveur (puis gardée).
  Future<Either<Failure, PrintableDocument>> bulletinPdf(
    BulletinScelle bulletin,
  );

  /// Vrai si la pièce de cet élève est déjà sur la tablette.
  Future<bool> detientPdf(BulletinScelle bulletin);

  /// Toutes les pièces de la cible, assemblées par le serveur, sans nouveau
  /// numéro ; gardé, et redemandé seulement s'il a changé. Avec
  /// [studentIds] : la sélection seule, jamais gardée.
  Future<Either<Failure, PrintableDocument>> classePdf(
    BulletinCible cible, {
    List<String>? studentIds,
  });

  /// Les bulletins provisoires (filigrane) d'une cible non scellée, dans
  /// l'ordre du palmarès provisoire. En ligne seulement.
  Future<Either<Failure, PrintableDocument>> classeProvisoirePdf(
    BulletinCible cible, {
    List<String>? studentIds,
  });

  /// Ce qui manque sur la cible avant de la sceller. En ligne seulement.
  Future<Either<Failure, BulletinsPreparation>> preparation(
    BulletinCible cible,
  );

  /// Marque ces bulletins comme remis aujourd'hui (jour du serveur).
  Future<Either<Failure, RemiseResultat>> remettre(List<String> bulletinIds);

  /// Annule des remises faites aujourd'hui.
  Future<Either<Failure, RemiseResultat>> annulerRemises(
    List<String> bulletinIds,
  );

  /// Les cours d'un bulletin scellé (l'aperçu). En ligne seulement.
  Future<Either<Failure, List<BulletinCours>>> cours(String bulletinId);

  /// Déclare un cours « sans examen » pour la classe et le trimestre.
  Future<Either<Failure, Unit>> declarerSansExamen(
    BulletinExamenManquant examen, {
    String motif = '',
  });

  /// Les pièces d'un bulletin, la plus récente d'abord.
  Future<Either<Failure, List<BulletinEdition>>> editions(String bulletinId);

  /// Les octets d'une pièce, telle qu'elle a été scellée.
  Future<Either<Failure, PrintableDocument>> editionPdf(
    String bulletinId,
    BulletinEdition edition,
  );
}
