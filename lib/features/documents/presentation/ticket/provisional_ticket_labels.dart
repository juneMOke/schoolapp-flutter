import 'package:school_app_flutter/core/money/currency_code.dart';
import 'package:school_app_flutter/core/money/mobile_money_operator.dart';
import 'package:school_app_flutter/core/money/money_format.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/finance/offline/domain/entities/payer_relationship.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Traduit les libellés du ticket.
///
/// Point de passage unique entre `AppLocalizations` et le gabarit : c'est ce qui
/// permet au modèle et à son rendu de rester purs — testables sans widget, sans
/// `BuildContext`, sans données de locale à initialiser — tout en respectant
/// l'interdiction des chaînes en dur.
TicketLabels provisionalTicketLabels(AppLocalizations l10n) => TicketLabels(
  documentTitle: l10n.ticketDocumentTitle,
  provisionalMention: l10n.ticketProvisionalMention,
  referenceLabel: l10n.ticketReferenceLabel,
  dateLabel: l10n.ticketDateLabel,
  enteredAtLabel: l10n.ticketEnteredAtLabel,
  verificationNotice: l10n.ticketVerifyNotice,
  editionLabel: l10n.ticketEditionLabel,
  payerLabel: l10n.ticketPayerLabel,
  phoneLabel: l10n.ticketPhoneLabel,
  cashierLabel: l10n.ticketCashierLabel,
  schoolPhoneLabel: l10n.ticketSchoolPhoneLabel,
  tillPhoneLabel: l10n.ticketTillPhoneLabel,
  studentLabel: l10n.ticketStudentLabel,
  matriculationLabel: l10n.ticketMatriculationLabel,
  annualMatriculationLabel: l10n.ticketAnnualMatriculationLabel,
  classroomLabel: l10n.ticketClassroomLabel,
  amountReceivedLabel: l10n.ticketAmountReceivedLabel,
  rateLabel: l10n.ticketRateLabel,
  derivedAmountPrefix: l10n.ticketDerivedAmountPrefix,
  allocationsLabel: l10n.ticketAllocationsLabel,
  advanceLabel: l10n.ticketAdvanceLabel,
  balanceLabel: l10n.ticketBalanceLabel,
  balanceTotalLabel: l10n.ticketBalanceTotalLabel,
  historyLabel: l10n.ticketHistoryLabel,
  historyTotalLabel: l10n.ticketHistoryTotalLabel,
  signatureLabel: l10n.ticketSignatureLabel,
  keepTicketNotice: l10n.ticketKeepNotice,
  thanksNotice: l10n.ticketThanksNotice,
  editorNotice: l10n.ticketEditorNotice,
  editorSite: l10n.ticketEditorSite,
  originalMention: l10n.ticketOriginalMention,
  duplicateMention: l10n.ticketDuplicateMention,
  exigibleLabel: l10n.ticketExigibleLabel,
  exigibleNoneLabel: l10n.ticketExigibleNoneLabel,
  changeGivenLabel: l10n.ticketChangeGivenLabel,
  methodLabel: l10n.ticketMethodLabel,
  mobileMoneyMethodName: l10n.ticketMobileMoneyMethod,
  operatorLabel: l10n.ticketOperatorLabel,
  operatorReferenceLabel: l10n.ticketOperatorReferenceLabel,
  mobileMoneyOperatorNames: {
    for (final operator in MobileMoneyOperator.values)
      operator.wire: l10n.finDashOperatorName(operator.wire),
  },
  payerRelationshipNames: {
    for (final link in PayerRelationship.values)
      link.wire: _relationshipName(l10n, link),
  },
  allocationsByCurrencyLabels: {
    for (final currency in const [
      CurrencyCode.usd,
      CurrencyCode.cdf,
      CurrencyCode.eur,
    ])
      currency: l10n.ticketAllocationsInLabel(MoneyFormat.symbolOf(currency)),
  },
);

/// Le lien du payeur tel que le guichet l'a proposé (« Oncle / tante »,
/// « Frère / sœur ») : le ticket redit le mot choisi au comptoir.
String _relationshipName(AppLocalizations l10n, PayerRelationship link) =>
    switch (link) {
      PayerRelationship.father => l10n.relationshipFather,
      PayerRelationship.mother => l10n.relationshipMother,
      PayerRelationship.guardian => l10n.relationshipGuardian,
      PayerRelationship.uncle => l10n.finCollectLinkUncle,
      PayerRelationship.aunt => l10n.relationshipAunt,
      PayerRelationship.grandparent => l10n.relationshipGrandparent,
      PayerRelationship.sibling => l10n.finCollectLinkSibling,
      PayerRelationship.other => l10n.relationshipOther,
    };
