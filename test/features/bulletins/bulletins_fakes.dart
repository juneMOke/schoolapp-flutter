import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:school_app_flutter/core/components/documents/printable_document.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/scellement.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/statut_periode.dart';
import 'package:school_app_flutter/features/academics/domain/entities/notation/unite_bulletin.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_cible.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/bulletin_scelle.dart';
import 'package:school_app_flutter/features/bulletins/domain/entities/cloture_result.dart';
import 'package:school_app_flutter/features/bulletins/domain/repositories/bulletins_repository.dart';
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
);

final pdf = PrintableDocument(
  bytes: Uint8List.fromList(const [0x25, 0x50, 0x44, 0x46]),
  fileName: 'bulletin.pdf',
);

class FakeResultatsRepository implements ResultatsRepository {
  Either<Failure, List<PeriodeScolaire>> periodes;
  int calls = 0;

  FakeResultatsRepository(this.periodes);

  @override
  Future<Either<Failure, List<PeriodeScolaire>>> getPeriodesScolaires(
    String classroomId,
  ) async {
    calls++;
    return periodes;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeBulletinsRepository implements BulletinsRepository {
  Either<Failure, List<BulletinScelle>> list;
  Either<Failure, ClotureResult> cloture;
  Either<Failure, PrintableDocument> document;
  final List<BulletinCible> listed = [];
  final List<BulletinCible> closed = [];
  final List<String> opened = [];

  FakeBulletinsRepository({
    this.list = const Right([]),
    this.cloture = const Right(
      ClotureResult(terminal: false, emis: 0, ignores: 0),
    ),
    Either<Failure, PrintableDocument>? document,
  }) : document = document ?? Right(pdf);

  @override
  Future<Either<Failure, List<BulletinScelle>>> bulletins(
    BulletinCible cible,
  ) async {
    listed.add(cible);
    return list;
  }

  @override
  Future<Either<Failure, ClotureResult>> cloturer(BulletinCible cible) async {
    closed.add(cible);
    return cloture;
  }

  @override
  Future<Either<Failure, PrintableDocument>> bulletinPdf(String id) async {
    opened.add(id);
    return document;
  }

  @override
  Future<Either<Failure, PrintableDocument>> classePdf(
    BulletinCible cible,
  ) async {
    opened.add('classe:${cible.id}');
    return document;
  }
}
