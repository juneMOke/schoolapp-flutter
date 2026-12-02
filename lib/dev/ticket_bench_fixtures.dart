import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

/// Modèles de ticket figés pour le banc d'impression thermique.
///
/// **Pourquoi des modèles figés plutôt que la vraie base.** Caler une page de
/// code, une largeur et une avance papier demande vingt à trente impressions
/// d'affilée. Le seul chemin de production vers un ticket passe par un
/// encaissement réel dans la popin de Facturation : trente versements fictifs
/// écrits dans la base locale pour régler une imprimante serait un remède pire
/// que le mal.
///
/// Ces modèles ne sont donc pas des « exemples » : ce sont les cas qui ont
/// cassé le rendu par le passé, ou qui peuvent le casser.
///
/// Fichier de développement (`kDebugMode` seul) : les chaînes y sont en dur, à
/// l'image de la galerie de composants — un ticket de calage n'est pas de l'UI
/// et ne se traduit pas.
abstract final class TicketBenchFixtures {
  static const TicketLabels labels = TicketLabels(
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
    advanceLabel: 'Avance',
    balanceLabel: 'Solde restant à payer pour ce(s) frais',
    balanceTotalLabel: 'Total',
    historyLabel: 'Historique des paiements',
    historyTotalLabel: 'Total verse',
    signatureLabel: 'Signature du caissier',
    keepTicketNotice:
        'Conservez ce ticket jusqu\'à la remise de votre reçu définitif.',
    thanksNotice: 'Nous vous remercions pour votre confiance.',
    editorNotice: 'Recu edite par ETEELO CONNECT',
    editorSite: 'eteeloconnect.com',
    originalMention: '*** ORIGINAL ***',
    duplicateMention: '*** DUPLICATA ***',
    exigibleLabel: 'Exigible restant',
    exigibleNoneLabel: 'Échéances à jour',
  );

  /// Le cas de torture : tout ce qui peut décaler une colonne.
  ///
  /// * `Cœur` et `’` — deux translittérations qui **changent la longueur** de la
  ///   chaîne, donc l'alignement, si elles arrivaient après la mise en colonnes.
  /// * `Ɛ` (latin étendu B, orthographes d'Afrique centrale) — présent dans des
  ///   noms propres réels et absent du Latin-1.
  /// * un nom d'élève assez long pour se replier sur deux lignes ;
  /// * cinq lignes de répartition dont deux libellés trop longs pour tenir en
  ///   face de leur montant — c'est le chemin `_addPair` qui reporte la valeur ;
  /// * un montant à six chiffres, pour voir le groupement des milliers ;
  /// * un solde présent, seul porteur de la mention de réserve ;
  /// * un historique de trois versements, dont un à deux devises — c'est lui
  ///   qui allonge le papier, donc lui qui décide de l'avance à déchirer.
  static final TicketReceiptModel torture = TicketReceiptModel(
    schoolName: 'Complexe scolaire Sacré-Cœur de l’Étoile',
    schoolLocality: 'Kinshasa · Ngaliema',
    schoolAddress: 'Av. de la Libération n°42',
    schoolEmail: 'contact@cslagrace.cd',
    schoolPhone: '+243 000 000 000',
    schoolTillPhone: '+243 811 111 111',
    studentFullName: 'Mbala-Kasa Ndombasi Amina Ɛlodie',
    matriculationNumber: 'MAT-2026-000481',
    // Le cas limite : 32 caractères avec son libellé, la largeur exacte d'un
    // papier 58 mm.
    annualMatriculationNumber: 'CF-HG-SCI-1-000123',
    classroomName: '5e primaire A',
    reference: 'PROV-A1B2C3D4-9F8E7D6C5B4A3928',
    isProvisional: true,
    paidAt: DateTime(2026, 8, 11, 14, 7),
    cashierFullName: 'Jean-Baptiste Kabeya wa Mukendi',
    tenders: TicketTenderLine.identityFrom(
      MoneyBag.of(const [Money(12345678, 'CDF')]),
    ),
    allocations: const [
      TicketAllocationLine(
        label: 'Frais scolaires',
        amountInCents: 8000000,
        currency: 'CDF',
      ),
      TicketAllocationLine(
        label: 'Frais de fonctionnement et d’entretien annuel',
        amountInCents: 2500000,
        currency: 'CDF',
      ),
      TicketAllocationLine(
        label: 'Fournitures',
        amountInCents: 1000000,
        currency: 'CDF',
      ),
      TicketAllocationLine(
        label: 'Assurance scolaire',
        amountInCents: 745678,
        currency: 'CDF',
      ),
      TicketAllocationLine(
        label: 'Participation aux activités parascolaires',
        amountInCents: 100000,
        currency: 'CDF',
      ),
    ],
    remainingBalance: MoneyBag.of(const [Money(25000000, 'CDF')]),
    paymentHistory: [
      TicketHistoryEntry(
        paidAt: DateTime(2026, 7, 28, 10, 12),
        received: MoneyBag.of(const [Money(5000000, 'CDF')]),
      ),
      // Un passage au guichet qui a mêlé deux piles de billets : deux lignes
      // sous une seule date, le cas qui casse une colonne s'il est mal posé.
      TicketHistoryEntry(
        paidAt: DateTime(2026, 7, 12, 8, 45),
        received: MoneyBag.of(const [
          Money(2500000, 'CDF'),
          Money(10000, 'USD'),
        ]),
      ),
      TicketHistoryEntry(
        paidAt: DateTime(2026, 7, 3, 9, 30),
        received: MoneyBag.of(const [Money(1234567, 'CDF')]),
      ),
    ],
    labels: labels,
  );

  /// Le ticket du premier jour hors ligne : presque tout est absent.
  ///
  /// `matriculation_number` est **NULL hors ligne par construction** (attribué à
  /// l'ACK), la classe l'est tant que le roster n'a pas été pullé, et le
  /// caissier peut ne pas avoir d'identité résoluble. Le gabarit doit taire ce
  /// qu'il ne connaît pas — c'est ce que ce modèle vérifie sur le papier.
  static final TicketReceiptModel minimal = TicketReceiptModel(
    schoolName: 'EP Kimbanguiste',
    studentFullName: 'Amina Mbala',
    reference: 'PROV-A1B2C3D4-0001',
    isProvisional: true,
    paidAt: DateTime(2026, 8, 11, 8, 3),
    tenders: TicketTenderLine.identityFrom(
      MoneyBag.of(const [Money(500000, 'CDF')]),
    ),
    labels: labels,
  );

  /// Un ticket **scellé** : daté du jour d'émission de son reçu, et portant
  /// le QR de vérification (révision de D-4, 2026-10-30). C'est lui qu'on
  /// imprime pour éprouver le QR sur la NT-8003DD — lisible au téléphone, à
  /// quelle distance, à 48 comme à 32 colonnes.
  static final TicketReceiptModel sealed = TicketReceiptModel(
    schoolName: 'EP Kimbanguiste',
    studentFullName: 'Amina Mbala',
    reference: 'CF-RC-2627-000802',
    isProvisional: false,
    paidAt: DateTime(2026, 10, 27, 14, 32),
    receiptIssuedOn: DateTime(2026, 10, 28),
    verificationUrl:
        'https://api.eteelo.com/api/v1/editique/verify/'
        '3f2504e0-4f89-41d3-9a0c-0305e82c3301',
    tenders: TicketTenderLine.identityFrom(
      MoneyBag.of(const [Money(500000, 'CDF')]),
    ),
    labels: labels,
  );

  /// Ligne d'épreuve de la page de code : les accents du français, plus les
  /// signes qui doivent avoir été translittérés AVANT d'arriver sur le fil.
  ///
  /// C'est elle qu'on imprime sous chaque sélecteur `ESC t n` candidat. La
  /// lecture est binaire : ou bien les accents sortent justes, ou bien la page
  /// n'est pas la bonne.
  static const String codePageProbeLine = 'éèêë àâä ùûü ôö ç ÉÀÇ n°1 « ok »';
}
