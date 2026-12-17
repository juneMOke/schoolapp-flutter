import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/student_document.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_enrollment_detail.dart';

/// Refus serveur connus d'un enregistrement du dossier, rangés tels quels
/// dans `DossierView.syncError` (l'écran les traduit).
abstract final class DossierRefusal {
  /// 422 : « Première scolarisation » cochée avec une année précédente
  /// remplie (contrat §3.3) — refus définitif, « à corriger ».
  static const String firstSchoolingWithPreviousYear =
      'FIRST_SCHOOLING_WITH_PREVIOUS_YEAR';

  /// Les codes que l'écran sait dire ; un autre refus garde le message du
  /// serveur.
  /// 422 : le même tuteur (même nom, post-nom, prénom) deux fois au dossier
  /// — souvent des tuteurs hérités d'un import ; se corrige dans « Parents
  /// et tuteurs ».
  static const String duplicateGuardian = 'DUPLICATE_GUARDIAN_IN_DOSSIER';

  /// 422 : un même numéro sur deux tuteurs du dossier.
  static const String sharedPhone = 'PHONE_SHARED_BETWEEN_GUARDIANS';

  /// Les refus qui se corrigent dans la section « Parents et tuteurs ».
  static const Set<String> guardians = {duplicateGuardian, sharedPhone};

  static const Set<String> known = {
    firstSchoolingWithPreviousYear,
    duplicateGuardian,
    sharedPhone,
  };
}

/// Les six sections du dossier, dans l'ordre de l'écran (R4). [wire] est le
/// code du journal serveur (`enrollment_dossier_events.sections`, contrat
/// §2.3) ; pièces et frais n'y entrent pas.
enum DossierSection {
  identity('IDENTITY'),
  address('ADDRESS'),
  schooling('SCHOOLING'),
  guardians('GUARDIANS'),
  attachments(null),
  fees(null);

  final String? wire;
  const DossierSection(this.wire);

  /// Les sections qui passent en formulaire (les frais restent en lecture).
  bool get editable => this != fees;

  static DossierSection? fromWire(String? value) {
    for (final s in values) {
      if (s.wire != null && s.wire == value) return s;
    }
    return null;
  }
}

/// Un auteur tel que le serveur le rend (contrat §2.8) : [name] est déjà au
/// format commun « NOM POST-NOM Prénom », affiché tel quel ; `null` quand le
/// compte est inconnu (l'écran tait alors « par … »).
class DossierAuthor extends Equatable {
  final String? id;
  final String? name;

  const DossierAuthor({this.id, this.name});

  bool get hasName => (name ?? '').trim().isNotEmpty;

  @override
  List<Object?> get props => [id, name];
}

/// Les évènements de l'historique (R14), du plus récent au plus ancien.
enum DossierHistoryKind {
  /// « Inscription confirmée » (snapshot : `recordedAt` + `confirmedBy`).
  confirmed,

  /// « Enregistré à compléter » (journal `CONFIRMED` avec manques).
  recordedIncomplete,

  /// « Dossier modifié : {sections} » (journal `EDITED`, ou un
  /// enregistrement local pas encore remonté).
  edited,

  /// Changement de classe (journal `CLASS_CHANGED`).
  classChanged,

  /// « Élève désactivé » / « Élève réactivé » (flux des désactivations).
  deactivated,
  reactivated,

  /// « Photo d'identité ajoutée » (`StudentPhotoDelta`).
  photoAdded,

  /// Une pièce jointe déposée (`StudentDocumentDelta.createdAt`).
  documentAdded,

  /// « Frais d'inscription : {montant} reçus » (versements locaux).
  feeReceived,
}

class DossierHistoryEntry extends Equatable {
  final DossierHistoryKind kind;

  /// L'instant de l'évènement ; [dateOnly] quand on n'a que le jour
  /// (`enrollmentDate` d'une inscription d'avant `recordedAt`).
  final DateTime at;
  final bool dateOnly;
  final DossierAuthor? author;

  /// [edited] / [classChanged] : les sections touchées, ordre du contrat.
  final List<DossierSection> sections;

  /// [recordedIncomplete] : les manques à la confirmation.
  final List<DossierGap> missing;

  /// [feeReceived] : montant en centimes et devise ; [documentAdded] : type.
  final int? amountCents;
  final String? currency;
  final StudentDocumentKind? documentKind;

  /// [deactivated] : motif et précision.
  final String? reason;

  /// Un enregistrement de cette tablette pas encore accusé par le serveur.
  final bool pending;

  /// Un geste de cette tablette (R7) : l'auteur se dit « Vous », et la
  /// date « aujourd'hui à 15h45 » le jour même.
  final bool mine;

  const DossierHistoryEntry({
    required this.kind,
    required this.at,
    this.dateOnly = false,
    this.author,
    this.sections = const [],
    this.missing = const [],
    this.amountCents,
    this.currency,
    this.documentKind,
    this.reason,
    this.pending = false,
    this.mine = false,
  });

  @override
  List<Object?> get props => [
    kind,
    at,
    dateOnly,
    author,
    sections,
    missing,
    amountCents,
    currency,
    documentKind,
    reason,
    pending,
    mine,
  ];
}

/// État d'une ligne de frais (R10).
enum DossierFeeState { paid, partial, unpaid }

/// Une ligne du barème de l'élève pour l'année (R10), en lecture seule.
class DossierFeeLine extends Equatable {
  final String chargeId;
  final String label;

  /// La nature et le code de tarif : de quoi nommer la ligne comme partout
  /// ailleurs (`feeDesignation`, nommage des créances).
  final String feeCode;
  final String? feeTariffCode;
  final String currency;
  final int expectedCents;
  final int paidCents;

  const DossierFeeLine({
    required this.chargeId,
    required this.label,
    this.feeCode = '',
    this.feeTariffCode,
    required this.currency,
    required this.expectedCents,
    required this.paidCents,
  });

  /// max(0, attendu − payé).
  int get remainingCents =>
      expectedCents - paidCents > 0 ? expectedCents - paidCents : 0;

  /// Rien d'attendu (frais offert) ou attendu couvert : payé, même à 0.
  DossierFeeState get state => expectedCents <= 0 || paidCents >= expectedCents
      ? DossierFeeState.paid
      : (paidCents <= 0 ? DossierFeeState.unpaid : DossierFeeState.partial);

  @override
  List<Object?> get props => [
    chargeId,
    label,
    feeCode,
    feeTariffCode,
    currency,
    expectedCents,
    paidCents,
  ];
}

/// Le total d'une devise : jamais additionné à une autre (multi-devise).
///
/// Même règle que les lignes : « Payé » = Σ des payés tels quels ; « Reste
/// dû » = Σ des restes de chaque ligne (un trop-perçu sur un frais ne paie
/// pas le suivant) ; le taux est plafonné à 100, et n'atteint 100 que sans
/// reste dû.
class DossierFeeTotal extends Equatable {
  final String currency;
  final int expectedCents;
  final int paidCents;
  final int remainingCents;

  /// [remainingCents] : Σ des restes par ligne ; omis, l'écart des totaux.
  const DossierFeeTotal({
    required this.currency,
    required this.expectedCents,
    required this.paidCents,
    int? remainingCents,
  }) : remainingCents =
           remainingCents ??
           (expectedCents - paidCents > 0 ? expectedCents - paidCents : 0);

  /// Taux payé, 0 à 100 (arrondi inférieur) ; 99 au plus tant qu'il reste
  /// un dû.
  int get percent {
    if (expectedCents <= 0) return remainingCents > 0 ? 0 : 100;
    final raw = paidCents * 100 ~/ expectedCents;
    final capped = raw > 100 ? 100 : (raw < 0 ? 0 : raw);
    return remainingCents > 0 && capped >= 100 ? 99 : capped;
  }

  @override
  List<Object?> get props => [
    currency,
    expectedCents,
    paidCents,
    remainingCents,
  ];
}

/// Arriéré d'une année passée (I4, gardé de la v1) : une ligne rouge.
class DossierArrear extends Equatable {
  final String label;
  final String currency;
  final int remainingCents;

  const DossierArrear({
    required this.label,
    required this.currency,
    required this.remainingCents,
  });

  @override
  List<Object?> get props => [label, currency, remainingCents];
}

/// Les frais de l'année. [available] faux = « Barème non disponible ».
class DossierFees extends Equatable {
  final bool available;
  final List<DossierFeeLine> lines;
  final List<DossierFeeTotal> totals;
  final List<DossierArrear> arrears;

  const DossierFees({
    this.available = false,
    this.lines = const [],
    this.totals = const [],
    this.arrears = const [],
  });

  @override
  List<Object?> get props => [available, lines, totals, arrears];
}

/// Une pièce jointe du dossier (R11).
class DossierAttachment extends Equatable {
  final String id;
  final StudentDocumentKind kind;
  final String fileName;
  final StudentDocumentState state;

  /// Bulletin : la classe qu'il couvre.
  final String? levelName;

  /// Pour l'ouvrir (G6) : la nature et la taille du fichier gardé.
  final String mimeType;
  final int sizeBytes;

  const DossierAttachment({
    required this.id,
    required this.kind,
    required this.fileName,
    required this.state,
    this.levelName,
    this.mimeType = '',
    this.sizeBytes = 0,
  });

  @override
  List<Object?> get props => [
    id,
    kind,
    fileName,
    state,
    levelName,
    mimeType,
    sizeBytes,
  ];
}

/// La désactivation en cours (Q5, B2) : depuis quand, pourquoi, par qui.
class DossierSuspension extends Equatable {
  final String periodId;
  final DateTime since;
  final String? reason;
  final String? precision;
  final DossierAuthor? by;

  const DossierSuspension({
    required this.periodId,
    required this.since,
    this.reason,
    this.precision,
    this.by,
  });

  @override
  List<Object?> get props => [periodId, since, reason, precision, by];
}

/// Tout ce que l'écran « Dossier d'un élève » lit, en une fois, sur la
/// tablette (lecture 100 % locale, Q3/Q4).
class DossierView extends Equatable {
  /// Le dossier relu : élève, inscription, tuteurs.
  final LocalEnrollmentDetail detail;

  /// Q9 : « Première scolarisation » — l'année précédente n'est pas un manque.
  final bool firstSchooling;

  /// Les manques actuels (règle partagée v4), ordre d'affichage.
  final List<DossierGap> gaps;

  /// L'instant du guichet ; `null` = heure inconnue (on montre alors
  /// `enrollmentDate`, sans heure).
  final DateTime? recordedAt;
  final DossierAuthor? confirmedBy;

  final DossierFees fees;
  final List<DossierAttachment> attachments;

  /// Bulletins attendus (Q8 : « Bulletins : n sur N »).
  final int reportCardsExpected;

  /// Bulletins reçus parmi les attendus (classes couvertes, par `levelKey`).
  final int reportCardsFilled;

  final bool hasPhoto;
  final DossierSuspension? suspension;
  final List<DossierHistoryEntry> history;

  /// B4 : une écriture de cette tablette attend le serveur.
  final bool pendingSync;

  /// Q6 : un refus serveur du dernier enregistrement (« À corriger »).
  final String? syncError;

  const DossierView({
    required this.detail,
    required this.firstSchooling,
    required this.gaps,
    this.recordedAt,
    this.confirmedBy,
    this.fees = const DossierFees(),
    this.attachments = const [],
    this.reportCardsExpected = 0,
    this.reportCardsFilled = 0,
    this.hasPhoto = false,
    this.suspension,
    this.history = const [],
    this.pendingSync = false,
    this.syncError,
  });

  bool get isSuspended => suspension != null;
  bool get isComplete => gaps.isEmpty;

  @override
  List<Object?> get props => [
    detail,
    firstSchooling,
    gaps,
    recordedAt,
    confirmedBy,
    fees,
    attachments,
    reportCardsExpected,
    reportCardsFilled,
    hasPhoto,
    suspension,
    history,
    pendingSync,
    syncError,
  ];
}
