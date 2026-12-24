import 'dart:async';

import 'dart:typed_data';

import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cours.dart';
import 'package:dartz/dartz.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/intitule_colonne.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_periode.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/unite_bulletin.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_edition.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_remise_resultat.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_liste.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletins_preparation.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_task.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
import 'package:school_app_flutter/features/class_results/domain/repositories/class_results_repository.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/decoupage.dart';
import 'package:school_app_flutter/features/resultats/domain/entities/periode_scolaire.dart';
import 'package:school_app_flutter/features/resultats/domain/repositories/resultats_repository.dart';

/// Une classe CPL : deux périodes portant chacune deux étapes, la 1 scellée,
/// la 2 partielle, les 3 et 4 sans pièce.
List<PeriodeScolaire> cplPeriodes({
  Scellement e2 = Scellement.partiel,
  Scellement e3 = Scellement.aucun,
}) => [
  PeriodeScolaire(
    id: 'p2',
    ordre: 2,
    decoupage: Decoupage.semestre,
    statut: StatutPeriode.ouverte,
    unite: UniteBulletin.etape,
    sousPeriodes: [
      const SousPeriodeResume(
        id: 'e4',
        ordre: 2,
        statut: StatutPeriode.ouverte,
      ),
      SousPeriodeResume(
        id: 'e3',
        ordre: 1,
        statut: StatutPeriode.ouverte,
        scellement: e3,
      ),
    ],
  ),
  PeriodeScolaire(
    id: 'p1',
    ordre: 1,
    decoupage: Decoupage.semestre,
    statut: StatutPeriode.ouverte,
    unite: UniteBulletin.etape,
    sousPeriodes: [
      const SousPeriodeResume(
        id: 'e1',
        ordre: 1,
        statut: StatutPeriode.ouverte,
        scellement: Scellement.complet,
        bulletinsScelles: 8,
      ),
      SousPeriodeResume(
        id: 'e2',
        ordre: 2,
        statut: StatutPeriode.ouverte,
        scellement: e2,
        bulletinsScelles: 5,
      ),
    ],
  ),
];

/// Une année en trimestres : P1, P2 scellées, T1 prêt (avec l'examen), P3 et
/// P4 à venir.
List<PeriodeScolaire> trimestres() => [
  PeriodeScolaire(
    id: 't1',
    ordre: 1,
    decoupage: Decoupage.trimestre,
    statut: StatutPeriode.ouverte,
    bulletinsIncomplets: 0,
    elevesSansNote: 0,
    sousPeriodes: [
      SousPeriodeResume(
        id: 'p1',
        ordre: 1,
        statut: StatutPeriode.ouverte,
        scellement: Scellement.complet,
        bulletinsScelles: 11,
        scelleLe: DateTime(2026, 10, 30),
      ),
      const SousPeriodeResume(
        id: 'p2',
        ordre: 2,
        statut: StatutPeriode.ouverte,
        scellement: Scellement.complet,
        bulletinsScelles: 11,
      ),
    ],
  ),
  const PeriodeScolaire(
    id: 't2',
    ordre: 2,
    decoupage: Decoupage.trimestre,
    statut: StatutPeriode.ouverte,
    sousPeriodes: [
      SousPeriodeResume(
        id: 'p3',
        ordre: 1,
        statut: StatutPeriode.ouverte,
        bulletinsIncomplets: 3,
        elevesSansNote: 1,
      ),
      SousPeriodeResume(id: 'p4', ordre: 2, statut: StatutPeriode.ouverte),
    ],
  ),
];

/// Une classe par semestre : S1 scellé, S2 sans pièce.
List<PeriodeScolaire> semestres({Scellement s1 = Scellement.complet}) => [
  PeriodeScolaire(
    id: 's1',
    ordre: 1,
    decoupage: Decoupage.semestre,
    statut: StatutPeriode.ouverte,
    libelle: 'Semestre 1',
    scellement: s1,
    bulletinsScelles: s1.scelle ? 30 : 0,
  ),
  const PeriodeScolaire(
    id: 's2',
    ordre: 2,
    decoupage: Decoupage.semestre,
    statut: StatutPeriode.ouverte,
    libelle: 'Semestre 2',
  ),
];

/// Une classe par période (La Fontaine) : deux semestres de deux périodes,
/// S1 déjà scellé alors que ses périodes n'ont aucune pièce.
List<PeriodeScolaire> periodesEtSemestres() => [
  for (final (i, s) in ['s1', 's2'].indexed)
    PeriodeScolaire(
      id: s,
      ordre: i + 1,
      decoupage: Decoupage.semestre,
      statut: StatutPeriode.ouverte,
      libelle: 'Semestre ${i + 1}',
      scellement: i == 0 ? Scellement.complet : Scellement.aucun,
      bulletinsScelles: i == 0 ? 18 : 0,
      sousPeriodes: [
        for (final o in [2, 1])
          SousPeriodeResume(
            id: 'p${i * 2 + o}',
            ordre: o,
            statut: StatutPeriode.ouverte,
            intitule: IntituleColonne.of(
              'Période ${i * 2 + o}',
              'P${i * 2 + o}',
            ),
          ),
      ],
    ),
];

BulletinScelle bulletin(
  String id, {
  String nom = 'KALEMA',
  int? rang,
  bool scelle = true,
  double? pourcentage,
}) => BulletinScelle(
  id: id,
  nom: nom,
  postNom: 'KITENGE',
  prenom: 'Richi',
  rang: rang,
  pourcentage: pourcentage ?? (rang == null ? 0 : 60 - rang.toDouble()),
  numero: 'CPL-BU-2627-00000$id',
  editiqueDocumentId: scelle ? 'doc-$id' : null,
  scelleLe: DateTime(2026, 12, 6),
  empreinte: scelle ? 'sha-$id' : null,
);

/// Une tâche de clôture : en cours par défaut.
ClotureTask task({
  String id = 't1',
  ClotureTaskStatut statut = ClotureTaskStatut.enCours,
  int total = 8,
  int emis = 0,
  int ignores = 0,
  List<String> numeros = const [],
  String? erreurCode,
  String? erreurMessage,
}) => ClotureTask(
  id: id,
  statut: statut,
  total: total,
  emis: emis,
  ignores: ignores,
  numeros: numeros,
  erreurCode: erreurCode,
  erreurMessage: erreurMessage,
);

final pdf = PrintableDocument(
  bytes: Uint8List.fromList(const [0x25, 0x50, 0x44, 0x46]),
  fileName: 'bulletin.pdf',
);

class FakeResultatsRepository implements ResultatsRepository {
  Either<Failure, List<PeriodeScolaire>> periodes;
  int calls = 0;
  Completer<void>? gate;

  FakeResultatsRepository(this.periodes);

  @override
  Future<Either<Failure, List<PeriodeScolaire>>> getPeriodesScolaires(
    String classroomId,
  ) async {
    calls++;
    final answer = periodes;
    await gate?.future;
    return answer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeBulletinsRepository implements BulletinsRepository {
  Either<Failure, List<BulletinScelle>> list;
  bool horsLigne;
  Either<Failure, ClotureTask> launch;

  /// Les réponses successives du suivi ; la dernière se répète.
  List<Either<Failure, ClotureTask>> polls;
  Either<Failure, PrintableDocument> document;

  /// Les pièces déjà sur la tablette (par id de bulletin).
  final Set<String> held = {};
  final List<BulletinCible> listed = [];
  final List<BulletinCible> closed = [];
  final List<String> polled = [];
  final List<String> opened = [];
  final List<BulletinCible> prepared = [];
  final List<List<String>> delivered = [];
  final List<List<String>> undone = [];

  /// Retient la liste d'une classe jusqu'à ce que la porte s'ouvre.
  final Map<String, Completer<void>> listGates = {};

  /// Retient un lancement, ou le PDF d'un bulletin.
  Completer<void>? launchGate;
  final Map<String, Completer<void>> pdfGates = {};

  /// Une liste propre à une classe, à la place de [list].
  final Map<String, List<BulletinScelle>> listByClass = {};

  /// La réponse de `/preparation` ; par défaut, tout est complet.
  Either<Failure, BulletinsPreparation> prep = const Right(
    BulletinsPreparation(
      total: 8,
      complets: 8,
      bulletinsIncomplets: 0,
      elevesSansNote: 0,
    ),
  );

  /// La réponse d'une remise ; `null` : tout est appliqué.
  Either<Failure, RemiseResultat>? remise;
  List<BulletinEdition> editionsOf = const [];

  FakeBulletinsRepository({
    this.list = const Right([]),
    this.horsLigne = false,
    Either<Failure, ClotureTask>? launch,
    this.polls = const [],
    Either<Failure, PrintableDocument>? document,
  }) : launch = launch ?? Right(task()),
       document = document ?? Right(pdf);

  @override
  Future<Either<Failure, BulletinsListe>> bulletins(BulletinCible cible) async {
    listed.add(cible);
    await listGates[cible.classroomId]?.future;
    final own = listByClass[cible.classroomId];
    if (own != null) {
      return Right(BulletinsListe(bulletins: own, horsLigne: horsLigne));
    }
    return list.map(
      (bulletins) => BulletinsListe(
        bulletins: bulletins,
        horsLigne: horsLigne,
        recueLe: horsLigne ? DateTime(2026, 12, 8, 10, 12) : null,
      ),
    );
  }

  @override
  Future<Either<Failure, ClotureTask>> cloturer(BulletinCible cible) async {
    closed.add(cible);
    await launchGate?.future;
    return launch;
  }

  @override
  Future<Either<Failure, ClotureTask>> cloture(String clotureId) async {
    polled.add(clotureId);
    if (polls.isEmpty) return launch;
    final index = polled.length - 1;
    return polls[index < polls.length ? index : polls.length - 1];
  }

  @override
  Future<bool> detientPdf(BulletinScelle bulletin) async =>
      held.contains(bulletin.id);

  @override
  Future<Either<Failure, PrintableDocument>> bulletinPdf(
    BulletinScelle bulletin,
  ) async {
    opened.add(bulletin.id);
    await pdfGates[bulletin.id]?.future;
    if (document.isRight()) held.add(bulletin.id);
    return document;
  }

  @override
  Future<Either<Failure, PrintableDocument>> classePdf(
    BulletinCible cible, {
    List<String>? studentIds,
  }) async {
    opened.add('classe:${cible.id}${_ids(studentIds)}');
    return document;
  }

  @override
  Future<Either<Failure, PrintableDocument>> classeProvisoirePdf(
    BulletinCible cible, {
    List<String>? studentIds,
  }) async {
    opened.add('provisoire:${cible.id}${_ids(studentIds)}');
    return document;
  }

  static String _ids(List<String>? ids) =>
      ids == null ? '' : '?${ids.join(',')}';

  @override
  Future<Either<Failure, BulletinsPreparation>> preparation(
    BulletinCible cible,
  ) async {
    prepared.add(cible);
    return prep;
  }

  @override
  Future<Either<Failure, RemiseResultat>> remettre(
    List<String> bulletinIds,
  ) async {
    delivered.add(bulletinIds);
    return remise ??
        Right(
          RemiseResultat([
            for (final id in bulletinIds)
              RemiseLigne(
                bulletinId: id,
                statut: RemiseLigneStatut.applied,
                remisLe: DateTime(2026, 12, 11),
              ),
          ]),
        );
  }

  @override
  Future<Either<Failure, RemiseResultat>> annulerRemises(
    List<String> bulletinIds,
  ) async {
    undone.add(bulletinIds);
    return remise ??
        Right(
          RemiseResultat([
            for (final id in bulletinIds)
              RemiseLigne(bulletinId: id, statut: RemiseLigneStatut.applied),
          ]),
        );
  }

  /// Les cours d'un bulletin scellé (l'aperçu).
  Either<Failure, List<BulletinCours>> coursOf = const Right([
    BulletinCours(libelle: 'Mathématiques', pourcentage: 80),
    BulletinCours(libelle: 'Français', pourcentage: 45),
    BulletinCours(libelle: 'Dessin'),
  ]);
  final List<String> coursAsked = [];

  @override
  Future<Either<Failure, List<BulletinCours>>> cours(String bulletinId) async {
    coursAsked.add(bulletinId);
    return coursOf;
  }

  /// Les cours déclarés « sans examen », et la réponse du serveur.
  final List<(String, String)> declared = [];
  Failure? declareFailure;

  @override
  Future<Either<Failure, Unit>> declarerSansExamen(
    BulletinExamenManquant examen, {
    String motif = '',
  }) async {
    declared.add((examen.coursId, motif));
    final failure = declareFailure;
    return failure == null ? const Right(unit) : Left(failure);
  }

  @override
  Future<Either<Failure, List<BulletinEdition>>> editions(
    String bulletinId,
  ) async => Right(editionsOf);

  @override
  Future<Either<Failure, PrintableDocument>> editionPdf(
    String bulletinId,
    BulletinEdition edition,
  ) async {
    opened.add('edition:${edition.documentId}');
    return document;
  }
}

class MockClassResultsRepository extends Mock
    implements ClassResultsRepository {}
