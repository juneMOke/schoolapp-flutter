import 'package:school_app_flutter/core/components/results/results_motif.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_choice.dart';
import 'package:school_app_flutter/features/result_documents/domain/entities/result_document_preview.dart';
import 'package:school_app_flutter/features/results_dashboard/data/wire/results_wire_read.dart';

typedef _R = ResultsWireRead;

/// La lecture du fil de Résultats ▸ Documents.
abstract final class ResultDocumentsWire {
  static ResultDocumentPreview preview(Object? raw) {
    final json = _R.map(raw);
    final existing = _R.mapOrNull(json['dejaGenere']);
    return ResultDocumentPreview(
      scopeLabel: _R.textOrNull(json['scopeLibelle']) ?? '',
      cibleLabel: _R.textOrNull(json['cibleLibelle']),
      classes: _R.integer(json['classes']),
      students: _R.integer(json['eleves']),
      pages: _R.integer(json['pagesEstimees']),
      isFinal: _R.flag(json['definitif']),
      provisionalClasses: _R.intOr(json['classesProvisoires'], 0),
      ignoredClasses: _R.intOr(json['classesIgnorees'], 0),
      detail: [
        for (final item in _R.list(json['detail']))
          if (_R.mapOrNull(item) case final c?)
            ResultDocumentClass(
              classroomId: _R.textOrNull(c['classroomId']) ?? '',
              label: _R.textOrNull(c['classe']) ?? '',
              provisional: _R.flag(c['provisoire']),
              motifs: [for (final m in _R.list(c['motifs'])) ?_motif(m)],
            ),
      ],
      existingId: _R.textOrNull(existing?['id']),
      existingAt: _R.instant(existing?['genereLe'])?.toLocal(),
    );
  }

  static ResultDocument document(Object? raw) {
    final json = _R.map(raw);
    final kind = ResultDocumentKind.fromWire(json['document']);
    if (kind == null) throw const FormatException('Document inconnu');
    return ResultDocument(
      id: _R.text(json['id']),
      choice: ResultDocumentChoice(
        kind: kind,
        scope:
            ResultDocumentScope.fromWire(json['scope']) ??
            ResultDocumentScope.school,
        scopeId: _R.textOrNull(json['scopeId']),
        studentId: _R.textOrNull(json['studentId']),
        cibleKey: _R.textOrNull(json['cibleKey']),
        order: ResultDocumentOrder.fromWire(json['ordre']),
        packing: ResultDocumentPacking.fromWire(json['fichier']),
      ),
      scopeLabel: _R.textOrNull(json['scopeLibelle']) ?? '',
      cibleLabel: _R.textOrNull(json['cibleLibelle']),
      status: switch (json['statut']) {
        'EN_COURS' => ResultDocumentStatus.running,
        'TERMINEE' => ResultDocumentStatus.done,
        'ECHOUEE' => ResultDocumentStatus.failed,
        _ => throw const FormatException('Statut inconnu'),
      },
      value: ResultDocumentValue.fromWire(json['valeur']),
      classesDone: _R.intOr(json['classesFaites'], 0),
      classesTotal: _R.intOr(json['classesTotal'], 0),
      classes: _R.intOr(json['classes'], 0),
      students: _R.intOr(json['eleves'], 0),
      pages: _R.intOr(json['pages'], 0),
      generatedAt: _R.instant(json['genereLe'])?.toLocal(),
      generatedBy: _R.textOrNull(json['generePar']),
      mine: _R.flag(json['parMoi']),
      errorCode: _R.textOrNull(json['code']),
      errorMessage: _R.textOrNull(json['message']),
      files: [
        for (final item in _R.list(json['fichiers']))
          if (_R.mapOrNull(item) case final f?)
            ResultDocumentFile(
              rank: _R.integer(f['rang']),
              name: _R.textOrNull(f['nom']) ?? '',
              pages: _R.intOr(f['pages'], 0),
            ),
      ],
      filesAvailable: _R.flag(json['fichiersDisponibles']),
      fromScreen: json['origine'] == 'ECRAN',
      isSpreadsheet: json['format'] == 'XLSX',
      partial: _R.textOrNull(json['precision']),
      replaced: _R.flag(json['remplace']),
    );
  }

  /// Une ligne d'un document que cette version ne connaît pas est ignorée :
  /// un ajout du serveur ne vide pas l'historique.
  static ResultDocumentsPage page(Object? raw) {
    final json = _R.map(raw);
    final figures = _R.map(json['chiffres']);
    return ResultDocumentsPage(
      generated: _R.integer(figures['generes']),
      lastAt: _R.instant(figures['dernierLe'])?.toLocal(),
      outdated: _R.intOr(figures['aRegenerer'], 0),
      runningId: _R.textOrNull(_R.mapOrNull(json['enCours'])?['id']),
      total: _R.integer(json['total']),
      items: [for (final item in _R.list(json['items'])) ?_line(item)],
    );
  }

  static ResultDocument? _line(Object? raw) {
    try {
      return document(raw);
    } on FormatException {
      return null;
    }
  }

  static ResultsMotif? _motif(Object? raw) {
    final json = _R.mapOrNull(raw);
    final code = ResultsMotifCode.fromWire(json?['code']);
    if (json == null || code == null) return null;
    return ResultsMotif(
      code: code,
      cibleKey: _R.textOrNull(json['cibleKey']),
      libelle: _R.textOrNull(json['libelle']),
      saisis: _R.intOrNull(json['saisis']),
      total: _R.intOrNull(json['total']),
      nombre: _R.intOrNull(json['nombre']),
    );
  }
}
