import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

const _base = TicketLabels(
  documentTitle: 'Ticket de perception',
  provisionalMention: 'provisoire',
  referenceLabel: 'Réf.',
  dateLabel: 'Date :',
  enteredAtLabel: 'Saisi le',
  verificationNotice: 'Scannez pour vérifier ce reçu',
  editionLabel: 'Édition :',
  payerLabel: 'PAYEUR :',
  phoneLabel: 'Tél.',
  cashierLabel: 'Caissier :',
  schoolPhoneLabel: 'Tél. Promoteur :',
  tillPhoneLabel: 'Tél. caisse :',
  studentLabel: 'Élève :',
  matriculationLabel: 'Matricule :',
  annualMatriculationLabel: 'Mat. annuel :',
  classroomLabel: 'Classe :',
  amountReceivedLabel: 'Montant reçu',
  rateLabel: 'Taux',
  derivedAmountPrefix: 'soit',
  allocationsLabel: 'Répartition',
  advanceLabel: 'Avance (non imputée)',
  balanceLabel: 'Solde restant à payer pour ce(s) frais',
  balanceTotalLabel: 'Total',
  historyLabel: 'Historique des paiements',
  historyTotalLabel: 'Total versé',
  signatureLabel: 'Signature du caissier',
  keepTicketNotice: 'Conservez ce ticket.',
  thanksNotice: 'Merci.',
  editorNotice: 'Recu edite par ETEELO CONNECT',
  editorSite: 'eteeloconnect.com',
  originalMention: '*** ORIGINAL ***',
  duplicateMention: '*** DUPLICATA ***',
  exigibleLabel: 'Exigible restant',
  exigibleNoneLabel: 'Échéances à jour',
);

/// `TicketLabels` est comparé par valeur, et cette comparaison remonte jusqu'au
/// modèle entier : `TicketReceiptModel.props` embarque `labels`. Un champ oublié
/// dans `props` rend donc **le ticket entier** aveugle à ce libellé — deux
/// tickets qui n'ont ni le même titre ni la même ventilation se déclarent
/// identiques.
///
/// L'omission est déjà arrivée, et sur les deux derniers libellés ajoutés :
/// exactement ceux dont une régression serait invisible, puisque rien d'autre
/// ne les surveille.
void main() {
  test('chaque libellé compte dans l\'égalité', () {
    // Un cas par champ : si un seul manque à `props`, sa variante compare égale
    // à la base et le test le nomme.
    final variants = <String, TicketLabels>{
      'documentTitle': _copyWith(documentTitle: 'Autre pièce'),
      'provisionalMention': _copyWith(provisionalMention: 'definitif'),
      'referenceLabel': _copyWith(referenceLabel: 'Ref'),
      'dateLabel': _copyWith(dateLabel: 'Le :'),
      'enteredAtLabel': _copyWith(enteredAtLabel: 'Entré le'),
      'verificationNotice': _copyWith(verificationNotice: 'Vérifiez'),
      'editionLabel': _copyWith(editionLabel: 'X'),
      'payerLabel': _copyWith(payerLabel: 'VERSEUR :'),
      'phoneLabel': _copyWith(phoneLabel: 'Tel'),
      'cashierLabel': _copyWith(cashierLabel: 'Agent :'),
      'schoolPhoneLabel': _copyWith(schoolPhoneLabel: 'Tel. ecole :'),
      'tillPhoneLabel': _copyWith(tillPhoneLabel: 'Tel. guichet :'),
      'studentLabel': _copyWith(studentLabel: 'Enfant :'),
      'matriculationLabel': _copyWith(matriculationLabel: 'Mat :'),
      'annualMatriculationLabel': _copyWith(
        annualMatriculationLabel: 'Mat. an :',
      ),
      'classroomLabel': _copyWith(classroomLabel: 'Salle :'),
      'amountReceivedLabel': _copyWith(amountReceivedLabel: 'Reçu'),
      'allocationsLabel': _copyWith(allocationsLabel: 'Détail'),
      'advanceLabel': _copyWith(advanceLabel: 'Excédent'),
      'balanceLabel': _copyWith(balanceLabel: 'Reste'),
      'balanceTotalLabel': _copyWith(balanceTotalLabel: 'Somme'),
      'historyLabel': _copyWith(historyLabel: 'Versements passés'),
      'historyTotalLabel': _copyWith(historyTotalLabel: 'Cumul'),
      'thanksNotice': _copyWith(thanksNotice: 'Merci mille fois.'),
      'editorNotice': _copyWith(editorNotice: 'Edite par AUTRE'),
      'editorSite': _copyWith(editorSite: 'autre.example'),
      'keepTicketNotice': _copyWith(keepTicketNotice: 'Gardez ce papier.'),
      'signatureLabel': _copyWith(signatureLabel: 'Visa du guichet'),
    };

    for (final entry in variants.entries) {
      expect(
        entry.value,
        isNot(_base),
        reason: '`${entry.key}` est absent de TicketLabels.props',
      );
    }
  });

  test('la cécité se propagerait au modèle entier', () {
    final model = _model(_base);
    final renamed = _model(_copyWith(documentTitle: 'Autre pièce'));

    expect(model, isNot(renamed));
  });
}

TicketLabels _copyWith({
  String? documentTitle,
  String? provisionalMention,
  String? referenceLabel,
  String? dateLabel,
  String? enteredAtLabel,
  String? verificationNotice,
  String? editionLabel,
  String? payerLabel,
  String? phoneLabel,
  String? cashierLabel,
  String? schoolPhoneLabel,
  String? tillPhoneLabel,
  String? studentLabel,
  String? matriculationLabel,
  String? annualMatriculationLabel,
  String? classroomLabel,
  String? amountReceivedLabel,
  String? rateLabel,
  String? derivedAmountPrefix,
  String? allocationsLabel,
  String? advanceLabel,
  String? balanceLabel,
  String? balanceTotalLabel,
  String? historyLabel,
  String? historyTotalLabel,
  String? signatureLabel,
  String? keepTicketNotice,
  String? thanksNotice,
  String? editorNotice,
  String? editorSite,
}) => TicketLabels(
  documentTitle: documentTitle ?? _base.documentTitle,
  provisionalMention: provisionalMention ?? _base.provisionalMention,
  referenceLabel: referenceLabel ?? _base.referenceLabel,
  dateLabel: dateLabel ?? _base.dateLabel,
  enteredAtLabel: enteredAtLabel ?? _base.enteredAtLabel,
  verificationNotice: verificationNotice ?? _base.verificationNotice,
  editionLabel: editionLabel ?? _base.editionLabel,
  payerLabel: payerLabel ?? _base.payerLabel,
  phoneLabel: phoneLabel ?? _base.phoneLabel,
  cashierLabel: cashierLabel ?? _base.cashierLabel,
  schoolPhoneLabel: schoolPhoneLabel ?? _base.schoolPhoneLabel,
  tillPhoneLabel: tillPhoneLabel ?? _base.tillPhoneLabel,
  studentLabel: studentLabel ?? _base.studentLabel,
  matriculationLabel: matriculationLabel ?? _base.matriculationLabel,
  annualMatriculationLabel:
      annualMatriculationLabel ?? _base.annualMatriculationLabel,
  classroomLabel: classroomLabel ?? _base.classroomLabel,
  amountReceivedLabel: amountReceivedLabel ?? _base.amountReceivedLabel,
  rateLabel: rateLabel ?? _base.rateLabel,
  derivedAmountPrefix: derivedAmountPrefix ?? _base.derivedAmountPrefix,
  allocationsLabel: allocationsLabel ?? _base.allocationsLabel,
  advanceLabel: advanceLabel ?? _base.advanceLabel,
  balanceLabel: balanceLabel ?? _base.balanceLabel,
  balanceTotalLabel: balanceTotalLabel ?? _base.balanceTotalLabel,
  historyLabel: historyLabel ?? _base.historyLabel,
  historyTotalLabel: historyTotalLabel ?? _base.historyTotalLabel,
  signatureLabel: signatureLabel ?? _base.signatureLabel,
  keepTicketNotice: keepTicketNotice ?? _base.keepTicketNotice,
  thanksNotice: thanksNotice ?? _base.thanksNotice,
  editorNotice: editorNotice ?? _base.editorNotice,
  editorSite: editorSite ?? _base.editorSite,
  originalMention: '*** ORIGINAL ***',
  duplicateMention: '*** DUPLICATA ***',
  exigibleLabel: 'Exigible restant',
  exigibleNoneLabel: 'Échéances à jour',
);

TicketReceiptModel _model(TicketLabels labels) => TicketReceiptModel(
  schoolName: 'Complexe scolaire La Colombe',
  studentFullName: 'Mbala Kasa Amina',
  reference: 'PROV-A1B2C3-9F8E7D6C',
  isProvisional: true,
  paidAt: DateTime(2026, 8, 12, 14, 7),
  tenders: TicketTenderLine.identityFrom(
    MoneyBag.of(const [Money(150000, 'CDF')]),
  ),
  labels: labels,
);
