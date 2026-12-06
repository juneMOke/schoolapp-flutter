import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/offline/sync_state.dart';

/// Ce qu'une colonne saisissable désigne au fil : le champ qui porte son id.
/// La valeur stockée (`examen` en base, 0/1/2) est son [code].
enum CoteNature {
  /// `sousPeriodeId` : une étape, ou son « total épreuves » quand la grille a
  /// une éval d'étape.
  sousPeriode(0),

  /// `periodeScolaireId` : l'examen d'une période.
  examen(1),

  /// `evalSousPeriodeId` : l'éval d'une étape, colonne d'id dérivé.
  evalEtape(2);

  final int code;

  const CoteNature(this.code);

  /// Un code inconnu (base plus récente) se lit comme une sous-période.
  static CoteNature fromCode(Object? code) => switch (code) {
    1 => CoteNature.examen,
    2 => CoteNature.evalEtape,
    _ => CoteNature.sousPeriode,
  };

  /// La nature d'une ligne du fil, d'après le seul champ d'id rempli ; `null`
  /// si aucun ne l'est, ou si plusieurs le sont.
  static ({CoteNature nature, String colonneId})? fromWire(
    Map<String, dynamic> raw,
  ) {
    final candidates = [
      for (final nature in CoteNature.values)
        if (raw[nature.wireField] case final String id when id.isNotEmpty)
          (nature: nature, colonneId: id),
    ];
    return candidates.length == 1 ? candidates.single : null;
  }

  String get wireField => switch (this) {
    CoteNature.sousPeriode => 'sousPeriodeId',
    CoteNature.examen => 'periodeScolaireId',
    CoteNature.evalEtape => 'evalSousPeriodeId',
  };
}

/// Une cellule : (élève, cours, colonne). [colonneId] est l'id que le fil
/// porte dans le champ de sa [nature].
class CoteCellKey extends Equatable {
  final String studentId;
  final String coursId;
  final String colonneId;
  final CoteNature nature;

  const CoteCellKey({
    required this.studentId,
    required this.coursId,
    required this.colonneId,
    this.nature = CoteNature.sousPeriode,
  });

  bool get examen => nature == CoteNature.examen;

  /// Les trois champs d'id du fil : celui de la nature porte [colonneId], les
  /// autres sont nuls.
  Map<String, String?> get wireIds => {
    for (final n in CoteNature.values)
      n.wireField: n == nature ? colonneId : null,
  };

  @override
  List<Object?> get props => [studentId, coursId, colonneId, nature];
}

/// L'état d'une cellule. Trois sources s'y superposent :
///
/// - [serverCote] et [calculee], ce que le serveur a dit au dernier chargement ;
/// - le **brouillon** ([hasDraft], [draftValue]), la dernière saisie valide
///   encore à envoyer — ou refusée, et gardée telle quelle ([syncState]) ;
/// - [invalidRaw], une frappe hors barème : affichée, jamais envoyée.
///
/// Un brouillon à `null` est une cote vidée : la colonne revient au calcul tout
/// de suite, sans attendre l'accusé.
class CoteCell extends Equatable {
  final CoteCellKey key;
  final double? serverCote;
  final double? calculee;
  final int? serverUpdatedAtMs;
  final bool hasDraft;
  final double? draftValue;
  final int? draftUpdatedAtMs;
  final SyncState syncState;
  final String? rejectionReason;
  final String? invalidRaw;

  const CoteCell({
    required this.key,
    this.serverCote,
    this.calculee,
    this.serverUpdatedAtMs,
    this.hasDraft = false,
    this.draftValue,
    this.draftUpdatedAtMs,
    this.syncState = SyncState.synced,
    this.rejectionReason,
    this.invalidRaw,
  });

  bool get isRejected => syncState == SyncState.syncError;

  CoteCell? get rejectedOrNull => isRejected ? this : null;

  /// La saisie valide [value] posée : toute frappe invalide et tout refus
  /// s'effacent.
  CoteCell withDraft(double? value) => CoteCell(
    key: key,
    serverCote: serverCote,
    calculee: calculee,
    serverUpdatedAtMs: serverUpdatedAtMs,
    hasDraft: true,
    draftValue: value,
    draftUpdatedAtMs: draftUpdatedAtMs,
    syncState: SyncState.pendingSync,
  );

  CoteCell withInvalidRaw(String? raw) => CoteCell(
    key: key,
    serverCote: serverCote,
    calculee: calculee,
    serverUpdatedAtMs: serverUpdatedAtMs,
    hasDraft: hasDraft,
    draftValue: draftValue,
    draftUpdatedAtMs: draftUpdatedAtMs,
    syncState: syncState,
    rejectionReason: rejectionReason,
    invalidRaw: raw,
  );

  /// À corriger : hors barème, ou refusée par le serveur.
  bool get isInvalid => invalidRaw != null || isRejected;

  /// La valeur montrée, avant toute frappe invalide.
  double? get displayedValue =>
      hasDraft ? (draftValue ?? calculee) : (serverCote ?? calculee);

  /// Vrai si la valeur montrée vient des évaluations.
  bool get isCalculated =>
      (hasDraft ? draftValue : serverCote) == null && calculee != null;

  /// Ce qui entre dans les totaux : rien pour une cellule à corriger.
  double? get countedValue => isInvalid ? null : displayedValue;

  @override
  List<Object?> get props => [
    key,
    serverCote,
    calculee,
    serverUpdatedAtMs,
    hasDraft,
    draftValue,
    draftUpdatedAtMs,
    syncState,
    rejectionReason,
    invalidRaw,
  ];
}

/// Les cellules d'une classe, rangées par élève : une frappe ne recopie que les
/// cellules de cet élève.
class CoteCellTable {
  final Map<String, Map<String, CoteCell>> _byStudent;

  const CoteCellTable._(this._byStudent);

  const CoteCellTable.empty() : _byStudent = const {};

  factory CoteCellTable.of(Iterable<CoteCell> cells) {
    final byStudent = <String, Map<String, CoteCell>>{};
    for (final cell in cells) {
      (byStudent[cell.key.studentId] ??= {})[_slot(
            cell.key.coursId,
            cell.key.colonneId,
          )] =
          cell;
    }
    return CoteCellTable._(byStudent);
  }

  static String _slot(String coursId, String colonneId) =>
      '$coursId|$colonneId';

  CoteCell? cell(String studentId, String coursId, String colonneId) =>
      _byStudent[studentId]?[_slot(coursId, colonneId)];

  CoteCellTable withCell(CoteCell cell) {
    final studentId = cell.key.studentId;
    return CoteCellTable._({
      ..._byStudent,
      studentId: {
        ...?_byStudent[studentId],
        _slot(cell.key.coursId, cell.key.colonneId): cell,
      },
    });
  }

  Iterable<CoteCell> get all => _byStudent.values.expand((m) => m.values);
}
