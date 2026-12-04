import 'package:equatable/equatable.dart';
import 'package:school_app_flutter/core/money/money.dart';

/// Ce qu'une ligne d'encaissement devient dans la caisse quand on annule son
/// versement (audit FAC-05) — la règle du serveur (`FeeCashLedger.undo`).
enum CashEffectKind {
  /// Argent rendu : une sortie aujourd'hui, du montant reçu.
  outToday,

  /// Argent pas rendu, journée d'origine pas close : l'entrée est défaite
  /// (une ligne inverse aujourd'hui).
  entryUndone,

  /// Argent pas rendu, journée d'origine close : rien ne bouge — l'écart de
  /// clôture a déjà absorbé le fait.
  dayClosed,

  /// Argent pas rendu, ligne entrée dans aucune journée (versement d'avant
  /// la mise en service de la caisse) : rien ne bouge.
  noCashDay,
}

class CashEffectLine extends Equatable {
  final CashEffectKind kind;
  final Money amount;

  /// La journée d'origine, pour [CashEffectKind.entryUndone] et
  /// [CashEffectKind.dayClosed].
  final DateTime? day;

  const CashEffectLine(this.kind, this.amount, {this.day});

  @override
  List<Object?> get props => [kind, amount, day];
}

/// Les deux issues possibles d'une annulation, calculées d'avance pour que la
/// case « De l'argent a réellement changé de main » bascule sans attente.
class PaymentCancelCashPreview extends Equatable {
  /// Le versement n'était pas en espèces : la caisse n'est jamais touchée.
  final bool notCash;

  /// L'issue « argent rendu ».
  final List<CashEffectLine> refunded;

  /// L'issue « argent pas rendu », `null` quand la tablette ne connaît pas
  /// encore la journée de caisse d'une ligne (versement local, ou descendu
  /// avant que le serveur ne la dise) : rien n'est alors affirmé.
  final List<CashEffectLine>? kept;

  const PaymentCancelCashPreview({
    this.notCash = false,
    this.refunded = const [],
    this.kept,
  });

  @override
  List<Object?> get props => [notCash, refunded, kept];
}
