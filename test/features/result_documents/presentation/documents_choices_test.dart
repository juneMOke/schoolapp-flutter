import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/palmares/data/palmares_v1_wire.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_address.dart';
import 'package:school_app_flutter/features/result_documents/presentation/helpers/documents_choices.dart';
import 'package:school_app_flutter/features/results_dashboard/presentation/helpers/results_scope_catalog.dart';

import 'documents_demo.dart';

final _catalog = ResultsScopeCatalog.of(null, const []);

DocumentsChoices _choices({bool december = false, bool prizes = true}) =>
    DocumentsChoices(
      frises: PalmaresV1Wire.proclamation(demoFrise(december: december)).frises,
      catalog: _catalog,
      showPrizes: prizes,
    );

void main() {
  test('par défaut, le dernier trimestre dont les périodes sont closes', () {
    expect(_choices().settle(const ResultDocumentChoice()).cibleKey, t2);
    expect(
      _choices(december: true).settle(const ResultDocumentChoice()).cibleKey,
      'TRIMESTER:PERIODE:1',
    );
  });

  test(
    'une étape à venir, ou l’année d’un bulletin, laisse place au défaut',
    () {
      for (final key in ['TRIMESTER:SOUS_PERIODE:6', 'TRIMESTER:ANNEE', 'X']) {
        expect(
          _choices().settle(ResultDocumentChoice(cibleKey: key)).cibleKey,
          t2,
          reason: key,
        );
      }
      expect(
        _choices()
            .settle(
              const ResultDocumentChoice(
                kind: ResultDocumentKind.palmares,
                cibleKey: 'TRIMESTER:ANNEE',
              ),
            )
            .cibleKey,
        'TRIMESTER:ANNEE',
      );
    },
  );

  test('d’un élève, le palmarès remonte à sa classe', () {
    final settled = _choices().settle(
      ResultDocumentChoice(
        kind: ResultDocumentKind.palmares,
        scope: ResultDocumentScope.student,
        scopeId: roomA,
        studentId: emmanuel,
      ),
    );
    expect(settled.scope, ResultDocumentScope.classroom);
    expect(settled.scopeId, roomA);
    expect(settled.studentId, isNull);
  });

  test('la fiche d’évolution n’envoie pas d’étape', () {
    final settled = _choices().settle(
      const ResultDocumentChoice(
        kind: ResultDocumentKind.evolution,
        cibleKey: t2,
      ),
    );
    expect(settled.cibleKey, isNull);
    expect(settled.isComplete, isTrue);
  });

  test('sans le droit, pas de prix, même par l’adresse', () {
    final choices = _choices(prizes: false);
    expect(choices.kinds, isNot(contains(ResultDocumentKind.prix)));
    expect(
      choices
          .settle(const ResultDocumentChoice(kind: ResultDocumentKind.prix))
          .kind,
      ResultDocumentKind.bulletins,
    );
  });

  test('les suggestions suivent le moment de l’année', () {
    expect(_choices().suggestions.map((s) => s.kind), [
      ResultDocumentKind.bulletins,
      ResultDocumentKind.palmares,
      ResultDocumentKind.fiche,
    ]);
    expect(_choices().suggestions.first.cibleKey, p4);
  });

  test('l’adresse va et revient ; un identifiant douteux est oublié', () {
    final address = DocumentsAddress(
      tab: DocumentsTab.history,
      choice: ResultDocumentChoice(
        kind: ResultDocumentKind.cotes,
        scope: ResultDocumentScope.classroom,
        scopeId: roomA,
        cibleKey: t2,
      ),
    );
    expect(DocumentsAddress.fromParams(address.toParams()), address);
    expect(
      DocumentsAddress.fromParams(const {
        'perimetre': 'classe',
        'id': '../x',
      }).choice.scope,
      ResultDocumentScope.school,
    );
  });
}
