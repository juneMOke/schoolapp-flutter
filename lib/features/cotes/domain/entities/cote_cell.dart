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

/// Une case renseignée sans note : ni points ni maximum pour cet élève, même
/// au scellement. Une absence non justifiée n'en est pas une : elle vaut 0.
enum CoteStatut {
  /// Absence justifiée.
  absent('ABSENT'),
  dispense('DISPENSE');

  final String wire;

  const CoteStatut(this.wire);

  /// Un statut inconnu (serveur plus récent) se lit comme aucun statut.
  static CoteStatut? tryParse(Object? value) {
    for (final statut in values) {
      if (statut.wire == value) return statut;
    }
    return null;
  }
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
/// Un brouillon sans valeur ni statut est une cote vidée : la colonne revient au
/// calcul tout de suite, sans attendre l'accusé.
///
/// Un [CoteStatut] tient lieu de note : posé sur la cote, ou déduit par le
/// serveur d'évaluations toutes « absent justifié » ([statutCalcule]).
class CoteCell extends Equatable {
  final CoteCellKey key;
  final double? serverCote;
  final CoteStatut? serverStatut;

  /// « C'est juste » a été touché pour la cote du serveur.
  final bool serverVerifiee;
  final double? calculee;
  final CoteStatut? statutCalcule;
  final int? serverUpdatedAtMs;
  final bool hasDraft;
  final double? draftValue;
  final CoteStatut? draftStatut;
  final bool draftVerifiee;
  final int? draftUpdatedAtMs;
  final SyncState syncState;
  final String? rejectionReason;
  final String? invalidRaw;

  const CoteCell({
    required this.key,
    this.serverCote,
    this.serverStatut,
    this.serverVerifiee = false,
    this.calculee,
    this.statutCalcule,
    this.serverUpdatedAtMs,
    this.hasDraft = false,
    this.draftValue,
    this.draftStatut,
    this.draftVerifiee = false,
    this.draftUpdatedAtMs,
    this.syncState = SyncState.synced,
    this.rejectionReason,
    this.invalidRaw,
  });

  bool get isRejected => syncState == SyncState.syncError;

  CoteCell? get rejectedOrNull => isRejected ? this : null;

  /// La saisie valide [value] posée : toute frappe invalide et tout refus
  /// s'effacent.
  CoteCell withDraft(double? value) => _drafted(value: value);

  /// Absent ou dispensé, à la place de toute note.
  CoteCell withStatut(CoteStatut statut) => _drafted(statut: statut);

  /// « C'est juste » : la note reste, l'alerte se tait.
  CoteCell confirmed() => _drafted(value: ownValue, verifiee: true);

  CoteCell _drafted({
    double? value,
    CoteStatut? statut,
    bool verifiee = false,
  }) => CoteCell(
    key: key,
    serverCote: serverCote,
    serverStatut: serverStatut,
    serverVerifiee: serverVerifiee,
    calculee: calculee,
    statutCalcule: statutCalcule,
    serverUpdatedAtMs: serverUpdatedAtMs,
    hasDraft: true,
    draftValue: value,
    draftStatut: statut,
    draftVerifiee: verifiee,
    draftUpdatedAtMs: draftUpdatedAtMs,
    syncState: SyncState.pendingSync,
  );

  CoteCell withInvalidRaw(String? raw) => CoteCell(
    key: key,
    serverCote: serverCote,
    serverStatut: serverStatut,
    serverVerifiee: serverVerifiee,
    calculee: calculee,
    statutCalcule: statutCalcule,
    serverUpdatedAtMs: serverUpdatedAtMs,
    hasDraft: hasDraft,
    draftValue: draftValue,
    draftStatut: draftStatut,
    draftVerifiee: draftVerifiee,
    draftUpdatedAtMs: draftUpdatedAtMs,
    syncState: syncState,
    rejectionReason: rejectionReason,
    invalidRaw: raw,
  );

  /// À corriger : hors barème, ou refusée par le serveur.
  bool get isInvalid => invalidRaw != null || isRejected;

  /// La note et le statut posés sur la cote elle-même, sans les évaluations.
  double? get ownValue => hasDraft ? draftValue : serverCote;
  CoteStatut? get ownStatut => hasDraft ? draftStatut : serverStatut;
  bool get hasOwnEntry => ownValue != null || ownStatut != null;

  bool get isVerified => hasDraft ? draftVerifiee : serverVerifiee;

  /// La valeur montrée, avant toute frappe invalide. Un statut posé cache la
  /// moyenne des évaluations.
  double? get displayedValue =>
      ownStatut == null ? (ownValue ?? calculee) : null;

  /// Le statut montré, `null` dès qu'une note prime.
  CoteStatut? get displayedStatut =>
      ownStatut ?? (displayedValue == null ? statutCalcule : null);

  /// Rien à montrer : ni note, ni statut.
  bool get isBlank => displayedValue == null && displayedStatut == null;

  /// Vrai si ce qui est montré vient des évaluations.
  bool get isCalculated =>
      !hasOwnEntry && (calculee != null || statutCalcule != null);

  /// Ce qui entre dans les totaux : rien pour une cellule à corriger.
  double? get countedValue => isInvalid ? null : displayedValue;

  /// Hors calcul : absent ou dispensé.
  bool get isNeutralised => !isInvalid && displayedStatut != null;

  /// Renseignée : une note comptée, ou un statut.
  bool get isFilled => countedValue != null || isNeutralised;

  @override
  List<Object?> get props => [
    key,
    serverCote,
    serverStatut,
    serverVerifiee,
    calculee,
    statutCalcule,
    serverUpdatedAtMs,
    hasDraft,
    draftValue,
    draftStatut,
    draftVerifiee,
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
