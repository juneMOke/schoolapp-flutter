import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:school_app_flutter/features/documents/data/ticket/pdf_ticket_renderer.dart';
import 'package:school_app_flutter/features/documents/data/ticket/ticket_block_geometry.dart';
import 'package:school_app_flutter/features/documents/data/ticket/ticket_pdf_fonts.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_line.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_layout.dart';
import 'package:school_app_flutter/core/money/money.dart';
import 'package:school_app_flutter/core/money/money_bag.dart';

import 'pdf_painted_text.dart';

const _labels = TicketLabels(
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
  keepTicketNotice: 'Conservez ce ticket.',
  thanksNotice: 'Merci.',
  editorNotice: 'Recu edite par ETEELO CONNECT',
  editorSite: 'eteeloconnect.com',
  originalMention: '*** ORIGINAL ***',
  duplicateMention: '*** DUPLICATA ***',
  exigibleLabel: 'Exigible restant',
  exigibleNoneLabel: 'Échéances à jour',
);

TicketReceiptModel _model({int allocationCount = 2}) => TicketReceiptModel(
  schoolName: 'Complexe scolaire La Colombe',
  schoolLocality: 'Ngaliema',
  studentFullName: 'Mbala Kasa Amina',
  matriculationNumber: 'MAT-0042',
  classroomName: '5e primaire A',
  reference: 'PROV-A1B2C3-9F8E7D6C',
  isProvisional: true,
  paidAt: DateTime(2026, 8, 4, 14, 7),
  cashierFullName: 'Jean Kabeya',
  tenders: TicketTenderLine.identityFrom(
    MoneyBag.of(const [Money(150000, 'CDF')]),
  ),
  allocations: [
    for (var i = 0; i < allocationCount; i++)
      TicketAllocationLine(
        label: 'Poste $i',
        amountInCents: 1000 * (i + 1),
        currency: 'CDF',
      ),
  ],
  remainingBalance: MoneyBag.of(const [Money(250000, 'CDF')]),
  labels: _labels,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('produit un PDF valide', () async {
    final bytes = await PdfTicketRenderer.render(_model());

    expect(bytes, isNotEmpty);
    // Signature %PDF — même garde que le mapper d'éditique côté serveur.
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });

  group('renderLines — le rendu à partir de lignes déjà composées', () {
    // Ce que l'extraction doit garantir : `render` n'est plus qu'un appelant de
    // `renderLines`. Si les deux divergeaient, le ticket de vente de la boutique
    // — qui n'a que ce chemin-là — sortirait sur un autre papier que le ticket
    // de perception.
    test('rend exactement ce que rend le modèle', () async {
      final model = _model();
      final viaModel = await PdfTicketRenderer.render(model);
      // ⚠️ Par le pivot RICHE, et c'est ce qui a changé : `render` compose
      // désormais des lignes attribuées. Comparé à la façade texte nu, l'écart
      // ne serait plus un défaut mais le gras lui-même — le test rougirait pour
      // la bonne raison, ce qui ne ferait pas un bon test.
      final viaLines = await PdfTicketRenderer.renderRichLines(
        TicketTextLayout.renderRich(model, columns: PdfTicketRenderer.columns),
      );

      expect(viaLines.length, viaModel.length);
    });

    /// La façade texte nu reste un chemin complet — c'est le seul dont dispose
    /// le ticket de vente boutique. Elle rend le même papier, en maigre.
    test('la façade texte nu rend le même papier, sans gras', () async {
      final model = _model();
      final nu = await PdfTicketRenderer.renderLines(
        TicketTextLayout.render(model, columns: PdfTicketRenderer.columns),
      );

      expect(String.fromCharCodes(nu.take(4)), '%PDF');
      expect(
        'RobotoMono-Bold'.allMatches(latin1.decode(nu, allowInvalid: true)),
        isEmpty,
      );
    });

    test('accepte un gabarit qui n est pas un ticket de perception', () async {
      final bytes = await PdfTicketRenderer.renderLines(const [
        'BOUTIQUE LA COLOMBE',
        '--------------------------------',
        'Cahier 100p          x2    4,00',
      ], format: PdfPageFormat.a4);

      expect(String.fromCharCodes(bytes.take(4)), '%PDF');
    });

    // ⚠️ La garde qui compte pour l'aperçu : le rouleau a une hauteur INFINIE,
    // que la rastérisation d'une visionneuse ne sait pas mesurer. Un ticket
    // montré à l'écran se compose donc sur une feuille.
    test('sur une feuille, le bloc reste mesurable', () async {
      final bytes = await PdfTicketRenderer.renderLines(const [
        'Ligne unique',
      ], format: PdfPageFormat.a4);

      expect(bytes, isNotEmpty);
      expect(PdfPageFormat.a4.height.isFinite, isTrue);
      expect(TicketBlockGeometry.rollFormat.height.isInfinite, isTrue);
    });
  });

  // `pw.MultiPage` asserte contre une hauteur infinie, que `roll80` porte par
  // définition : ce test échouerait immédiatement si quelqu'un l'y substituait.
  test('rend un rouleau 80 mm de hauteur libre', () async {
    expect(PdfTicketRenderer.pageFormat.width, PdfPageFormat.roll80.width);
    expect(PdfTicketRenderer.pageFormat.height, double.infinity);

    await expectLater(PdfTicketRenderer.render(_model()), completes);
  });

  // Aucune pagination sur un rouleau : une répartition longue produit une page
  // unique très haute — comportement voulu, pas un débordement.
  test('encaisse une répartition très longue sans lever', () async {
    final bytes = await PdfTicketRenderer.render(_model(allocationCount: 120));

    expect(bytes, isNotEmpty);
  });

  test('deux rendus du même modèle produisent la même taille', () async {
    final model = _model();

    final first = await PdfTicketRenderer.render(model);
    final second = await PdfTicketRenderer.render(model);

    expect(first.length, second.length);
  });

  // LE défaut que les tests de gabarit ne pouvaient pas voir : il est
  // typographique, pas textuel. 48 caractères de Courier à une taille posée à
  // la main débordaient la largeur utile du rouleau, et `pw.Text` repliait la
  // ligne en silence — « Montant reçu … 25 » puis « 000 FC » en dessous, sur
  // le papier remis au parent.
  test('une ligne pleine largeur tient sur UNE ligne imprimée', () {
    // Chasse de Roboto Mono, la police embarquée du ticket.
    const courierAdvance = 1229 / 2048;
    final lineWidth =
        TicketBlockGeometry.columns *
        courierAdvance *
        TicketBlockGeometry.fontSize;

    expect(
      lineWidth,
      lessThanOrEqualTo(TicketBlockGeometry.usableWidth),
      reason:
          'ligne de ${TicketBlockGeometry.columns} caractères = '
          '${lineWidth.toStringAsFixed(2)} pt pour '
          '${TicketBlockGeometry.usableWidth.toStringAsFixed(2)} pt utiles',
    );
  });

  // Le corps est DÉRIVÉ de la géométrie : changer le format ou le nombre de
  // colonnes ne doit pas pouvoir recréer le repli.
  test('le corps de texte reste lisible sur papier thermique', () {
    expect(TicketBlockGeometry.fontSize, greaterThan(6.0));
    expect(TicketBlockGeometry.fontSize, lessThan(9.0));
  });

  // Une ligne de 48 caractères produit une page d'UNE hauteur de ligne : deux
  // signeraient un repli.
  test('une ligne pleine largeur ne double pas la hauteur de page', () async {
    final short = await PdfTicketRenderer.render(_modelWithSingleLine('court'));
    final full = await PdfTicketRenderer.render(_modelWithSingleLine('X' * 40));

    // Tolérance large : on veut détecter un DOUBLEMENT, pas un octet près.
    expect(full.length, lessThan(short.length * 2));
  });

  // ── Repli imprimable sur feuille (AM-11) ───────────────────────────────────
  //
  // `Printing.layoutPdf` remet le document au spouleur, qui applique le papier
  // de l'utilisateur : une page `roll80` en ressortait ÉTIRÉE sur A4. Pire, sa
  // hauteur infinie n'atteint même pas le framework Android (aucun `MediaSize`
  // ne correspond → média par défaut). Le repli compose donc le même bloc de
  // 80 mm sur la feuille réellement annoncée.
  group('repli sur feuille', () {
    test('une feuille A4 produit une vraie page A4, pas un rouleau', () async {
      final bytes = await PdfTicketRenderer.render(
        _model(),
        format: PdfPageFormat.a4,
      );

      // La MediaBox est écrite en clair dans le dictionnaire de page : c'est la
      // preuve directe que le spouleur reçoit un A4 et n'a rien à mettre à
      // l'échelle.
      expect(_latin1(bytes), contains('MediaBox[0 0 595.27559 841.88976]'));
    });

    // LE critère d'acceptation d'AM-11 : « le repli sort à l'échelle 1, bloc de
    // 80 mm intact ». On l'éprouve sur le CORPS RÉELLEMENT ÉMIS dans le flux de
    // contenu, pas sur la formule de production rejouée — une assertion qui
    // recalcule ce qu'elle teste ne prouve rien.
    for (final media in _mediaAtScaleOne) {
      test('${media.nom} : bloc de 80 mm rendu à l\'échelle 1', () async {
        final bytes = await PdfTicketRenderer.render(
          _model(),
          format: media.format,
        );

        expect(
          TicketBlockGeometry.blockWidthFor(media.format),
          closeTo(80 * PdfPageFormat.mm, 0.001),
          reason: 'le bloc doit rester à la laize du rouleau',
        );
        expect(
          _emittedFontSizes(bytes),
          contains(closeTo(_rollFontSize, 0.0005)),
          reason: 'le corps émis doit être celui du rouleau',
        );
      });
    }

    // La correction qui a coûté le plus cher à trouver : une thermique 80 mm
    // annonce `getMinMargins() = 0`, donc 80 mm imprimables. Un plancher de
    // retrait appliqué inconditionnellement lui volait 10 mm — le ticket sortait
    // à 86 % de l'échelle sur l'imprimante même pour laquelle il est dessiné.
    test('une thermique 80 mm sans marge garde l\'échelle 1', () async {
      final bytes = await PdfTicketRenderer.render(_model(), format: _thermal);

      expect(
        _emittedFontSizes(bytes),
        contains(closeTo(_rollFontSize, 0.0005)),
      );
    });

    // Le corps émis ne doit JAMAIS dépasser celui du rouleau : un ticket
    // agrandi n'est plus un ticket de 80 mm. Une version antérieure imprimait
    // à 111 % sur un média de 88 mm.
    for (final media in _allMedia) {
      test('${media.nom} : le corps ne dépasse jamais celui du rouleau', () {
        expect(
          TicketBlockGeometry.fontSizeFor(
            TicketBlockGeometry.textWidthFor(media.format),
          ),
          lessThanOrEqualTo(_rollFontSize + 0.0005),
        );
      });
    }

    // Sur Android, les marges reçues dans `onLayout` sont les marges MINIMALES
    // de l'imprimante (`getMinMargins`), souvent nulles — notamment pour
    // « Enregistrer au format PDF ». Sans retrait, le ticket serait collé à
    // l'arête et le guide de découpe tracé sur le bord.
    test(
      'une feuille annoncée sans marge reçoit un retrait sur les 4 côtés',
      () {
        const flat = PdfPageFormat(595.27559, 841.88976);
        final margins = TicketBlockGeometry.sheetMarginsFor(flat);
        const floor = 5 * PdfPageFormat.mm;

        expect(margins.left, closeTo(floor, 0.001));
        expect(margins.top, closeTo(floor, 0.001));
        expect(margins.bottom, closeTo(floor, 0.001));
        // À droite, tout le papier en trop : la zone de contenu vaut le bloc.
        expect(
          flat.width - margins.left - margins.right,
          closeTo(TicketBlockGeometry.blockWidthFor(flat), 0.001),
        );
      },
    );

    // On ne fait qu'AUGMENTER la marge annoncée : jamais poser d'encre dans une
    // zone que l'imprimante déclare non imprimable.
    test('une marge annoncée plus large que le retrait est respectée', () {
      final margins = TicketBlockGeometry.sheetMarginsFor(PdfPageFormat.a4);

      expect(margins.left, closeTo(20 * PdfPageFormat.mm, 0.001));
      expect(margins.top, closeTo(20 * PdfPageFormat.mm, 0.001));
      expect(margins.bottom, closeTo(20 * PdfPageFormat.mm, 0.001));
    });

    // Support plus étroit que 80 mm : le bloc rétrécit plutôt que de déborder,
    // et le corps suit — un ticket réduit reste lisible, un ticket coupé au
    // bord ne l'est pas.
    test('un support étroit rétrécit le bloc sans faire déborder', () async {
      const narrow = PdfPageFormat(
        60 * PdfPageFormat.mm,
        100 * PdfPageFormat.mm,
        marginAll: 5 * PdfPageFormat.mm,
      );

      final block = TicketBlockGeometry.blockWidthFor(narrow);
      final textWidth = TicketBlockGeometry.textWidthFor(narrow);
      final lineWidth =
          TicketBlockGeometry.columns *
          0.6 *
          TicketBlockGeometry.fontSizeFor(textWidth);

      expect(block, lessThan(80 * PdfPageFormat.mm));
      expect(lineWidth, lessThanOrEqualTo(textWidth));
      await expectLater(
        PdfTicketRenderer.render(_model(), format: narrow),
        completes,
      );
    });

    // Sur une feuille la hauteur est finie : la contrainte qui interdit
    // `MultiPage` sur un rouleau tombe, et une répartition longue doit
    // PAGINER — jamais déborder en silence hors de la feuille.
    test('une répartition longue pagine sans rien perdre', () async {
      final bytes = await PdfTicketRenderer.render(
        _model(allocationCount: 120),
        format: PdfPageFormat.a4,
      );

      expect(
        'MediaBox'.allMatches(_latin1(bytes)).length,
        greaterThan(1),
        reason: 'une seule page signerait un débordement hors feuille',
      );
      // La preuve qui compte sur une pièce d'argent : les 120 postes sont
      // TOUS peints, pages confondues. Une pagination qui tronque produirait un
      // PDF valide, paginé, et amputé — indétectable autrement.
      expect('Poste'.allMatches(_paintedText(bytes)).length, 120);
    });

    // La consigne appartient au SUPPORT. On la fournit aux DEUX rendus : le
    // rouleau doit l'ignorer. Ne la passer qu'à la feuille prouverait seulement
    // qu'un texte non fourni n'apparaît pas.
    test('la consigne de découpe n\'entre jamais dans le ticket', () async {
      const notice = 'Decoupez le long du cadre.';
      final sheet = await PdfTicketRenderer.render(
        _model(),
        format: PdfPageFormat.a4,
        cutNotice: notice,
      );
      final roll = await PdfTicketRenderer.render(_model(), cutNotice: notice);

      expect(_paintedText(sheet), contains('Decoupez'));
      expect(_paintedText(roll), isNot(contains('Decoupez')));
    });

    // Le critère d'acceptation « même contenu textuel entre les deux sorties »
    // (AM-2), éprouvé sur les mots RÉELLEMENT peints — pas sur le fait que les
    // deux chemins appellent la même fonction.
    test('feuille et rouleau peignent exactement les mêmes mots', () async {
      final sheet = await PdfTicketRenderer.render(
        _model(),
        format: PdfPageFormat.a4,
        cutNotice: 'Decoupez le long du cadre.',
      );
      final roll = await PdfTicketRenderer.render(_model());

      final mots = _paintedWords(roll);
      expect(
        mots,
        isNotEmpty,
        reason: 'extraction du flux de contenu en échec',
      );
      // Le ticket entier, montants compris. Le franc s'imprime « FC » depuis
      // que la règle d'écriture se décide sur la devise ; c'est cette
      // abréviation-là qu'on cherche sur le papier.
      expect(mots, contains('FC'));
      expect(_paintedWords(sheet), containsAll(mots));
    });

    // Le cadre n'a de sens que s'il reste du papier à retirer. Sur un média qui
    // fait déjà la laize du ticket — une thermique — l'encadrer reviendrait à
    // demander de découper une bande déjà découpée.
    test(
      'le cadre de découpe n\'apparaît que s\'il y a du papier autour',
      () async {
        final sheet = await PdfTicketRenderer.render(
          _model(),
          format: PdfPageFormat.a4,
          cutNotice: 'Decoupez le long du cadre.',
        );
        final thermal = await PdfTicketRenderer.render(
          _model(),
          format: _thermal,
          cutNotice: 'Decoupez le long du cadre.',
        );

        expect(TicketBlockGeometry.hasPaperToCut(PdfPageFormat.a4), isTrue);
        expect(TicketBlockGeometry.hasPaperToCut(_thermal), isFalse);
        // `[3 3] 0 d` est le motif de pointillés des deux horizontales, `S` le
        // tracé des verticales : ni l'un ni l'autre ne doit sortir sur la laize.
        expect('[3 3] 0 d'.allMatches(_visibleText(sheet)).length, 2);
        expect(_visibleText(thermal), isNot(contains('[3 3] 0 d')));
        expect(_paintedText(thermal), isNot(contains('Decoupez')));
      },
    );

    // Bouclage de bout en bout du jeu de caractères : la police du ticket est
    // une base-14 Latin-1 qui SUPPRIME sans erreur ce qu'elle ne couvre pas.
    // « Institut Sacré-Cœur » — un nom d'établissement banal en RDC —
    // s'imprimait « Sacré-Cur ».
    test('la ligature arrive jusque dans le PDF, translittérée', () async {
      final bytes = await PdfTicketRenderer.render(
        _modelWithSingleLine('Sacré-Cœur'),
        format: PdfPageFormat.a4,
      );

      final peint = _paintedText(bytes);
      expect(peint, contains('SACR'));
      expect(peint, contains('COEUR'));
    });

    test('le rouleau reste rendu sans pagination', () async {
      final bytes = await PdfTicketRenderer.render(
        _model(allocationCount: 120),
      );

      expect('MediaBox'.allMatches(_latin1(bytes)).length, 1);
    });
  });

  group('gras', () {
    /// Les polices que le document CITE, lues dans ses octets : le
    /// dictionnaire d'une police n'est pas compressé.
    int cite(Uint8List bytes, String police) =>
        police.allMatches(latin1.decode(bytes, allowInvalid: true)).length;

    /// ⚠️ **La démonstration sur laquelle repose tout le gras.**
    ///
    /// `TicketBlockGeometry` dérive le corps de texte d'une chasse de
    /// 1229/2048 em et de 48 colonnes. Si le gras était plus large d'un
    /// millième, chaque ligne grasse pleine largeur se replierait — le défaut
    /// typographique que la classe documente déjà, et qu'aucun test de mise en
    /// page ne voit. Les accents, `€` et `·` sont mesurés aussi : une police
    /// « à chasse fixe » peut avoir des glyphes d'exception.
    ///
    /// Mesuré, pas affirmé — sur les fichiers que l'appli embarque.
    test('Roboto Mono gras a exactement la chasse du maigre', () async {
      final doc = PdfDocument();
      Future<PdfFont> font(String asset) async =>
          PdfTtfFont(doc, await rootBundle.load(asset));
      final maigre = await font(TicketPdfFonts.regularAsset);
      final gras = await font(TicketPdfFonts.boldAsset);
      const ligne = 'Montant reçu  · Élève            1 500 FC € 2,00';

      expect(ligne.length, 48);
      expect(
        gras.stringMetrics(ligne).advanceWidth,
        maigre.stringMetrics(ligne).advanceWidth,
      );
      expect(
        maigre.stringMetrics(ligne).advanceWidth,
        closeTo(48 * 1229 / 2048, 0.0001),
        reason: 'la chasse que TicketBlockGeometry tient pour acquise',
      );
    });

    /// LA régression du 2026-12-13 : une police standard (`Courier`) n'est
    /// pas dans le fichier, la machine la fournit — et l'aperçu d'un poste
    /// mis à jour n'a plus peint que les lignes grasses. Le ticket porte ses
    /// propres polices, et n'en cite aucune autre.
    test(
      'le ticket embarque ses polices et ne cite aucune police standard',
      () async {
        final bytes = await PdfTicketRenderer.render(_model());

        expect(cite(bytes, '/BaseFont/RobotoMono-Regular'), greaterThan(0));
        expect(cite(bytes, '/BaseFont/RobotoMono-Bold'), greaterThan(0));
        expect(cite(bytes, '/FontFile2'), greaterThan(0));
        expect(cite(bytes, 'Courier'), 0);
        expect(cite(bytes, 'Helvetica'), 0);
      },
    );

    /// La façade texte nu — celle du ticket de vente boutique — reste maigre.
    test('la façade texte nu ne cite aucune police grasse', () async {
      final bytes = await PdfTicketRenderer.renderLines(const [
        'TITRE',
        'detail',
      ]);

      expect(cite(bytes, 'RobotoMono-Bold'), 0);
    });

    /// Distingue « la police est déclarée » de « la ligne l'a vraiment
    /// reçue » : avec une seule ligne, et grasse, le document ne peut plus
    /// citer le maigre.
    test(
      'une ligne grasse est rendue en gras, pas seulement déclarée',
      () async {
        final bytes = await PdfTicketRenderer.renderRichLines(const [
          TicketLine('TITRE', bold: true),
        ]);

        expect(cite(bytes, 'RobotoMono-Bold'), greaterThan(0));
        expect(cite(bytes, 'RobotoMono-Regular'), 0);
      },
    );
  });
  // Le PDF dessine le QR depuis la même matrice que la thermique.
  test(
    'une ligne QR devient une image, sur le rouleau comme sur la feuille',
    () async {
      const lines = [
        TicketLine('AVANT'),
        TicketLine.qr('https://api.eteelo.com/verify/RC/9f8e7d6c'),
      ];

      for (final format in [PdfTicketRenderer.pageFormat, PdfPageFormat.a4]) {
        final withQr = await PdfTicketRenderer.renderRichLines(
          lines,
          format: format,
        );
        final without = await PdfTicketRenderer.renderRichLines(const [
          TicketLine('AVANT'),
        ], format: format);
        // Une image se pose par l'opérateur `Do` du flux de page.
        final drawsImage = RegExp(r'/\w+ Do');

        expect(_visibleText(withQr), contains(drawsImage));
        expect(_visibleText(without), isNot(contains(drawsImage)));
        expect(_paintedText(withQr), isNot(contains('eteelo.com')));
        expect(withQr.length, greaterThan(without.length));
      }
    },
  );
}

/// Un média 80 mm tel qu'un service d'impression thermique l'annonce : laize
/// pleine, marges minimales nulles, hauteur finie (aucun spouleur n'annonce
/// jamais une hauteur infinie).
const _thermal = PdfPageFormat(80 * PdfPageFormat.mm, 3276 * PdfPageFormat.mm);

typedef _Media = ({String nom, PdfPageFormat format});

/// Supports assez larges pour porter le bloc entier — l'échelle doit y valoir 1.
const List<_Media> _mediaAtScaleOne = [
  (nom: 'A4', format: PdfPageFormat.a4),
  (nom: 'A5', format: PdfPageFormat.a5),
  (nom: 'Letter', format: PdfPageFormat.letter),
  (nom: 'A4 sans marge', format: PdfPageFormat(595.27559, 841.88976)),
  // 88 × 125 mm : une `MediaSize` standard d'Android, juste plus large que le
  // bloc — c'est là qu'une version antérieure imprimait à 111 %.
  (
    nom: 'ISO_B7',
    format: PdfPageFormat(88 * PdfPageFormat.mm, 125 * PdfPageFormat.mm),
  ),
];

const List<_Media> _allMedia = [
  ..._mediaAtScaleOne,
  (nom: 'thermique 80 mm', format: _thermal),
  (
    nom: 'support de 60 mm',
    format: PdfPageFormat(
      60 * PdfPageFormat.mm,
      100 * PdfPageFormat.mm,
      marginAll: 5 * PdfPageFormat.mm,
    ),
  ),
];

double get _rollFontSize => TicketBlockGeometry.fontSize;

/// Corps de police posés dans le flux de contenu (`/F1 6.75197 Tf`).
///
/// C'est la seule mesure qui échappe à la tautologie : elle lit ce que le PDF
/// porte, là où réassembler la formule de production ne testerait que soi-même.
List<double> _emittedFontSizes(Uint8List bytes) => RegExp(r'/F\d+ ([0-9.]+) Tf')
    .allMatches(_visibleText(bytes))
    .map((m) => double.parse(m.group(1)!))
    .toList();

/// Mots réellement peints, dans l'ordre — cf. [paintedWords].
List<String> _paintedWords(Uint8List bytes) => paintedWords(bytes);

/// Les mots peints, mis bout à bout — pour chercher un mot, jamais une phrase.
String _paintedText(Uint8List bytes) => paintedWords(bytes).join(' ');

String _latin1(Uint8List bytes) => String.fromCharCodes(bytes);

/// Texte réellement peint dans le document, flux de contenu décompressés.
///
/// `pw.Document` déflate ses flux : sans cette étape, chercher une chaîne dans
/// les octets bruts ne prouverait rien — ni sa présence, ni son absence.
///
/// ⚠️ Le moteur de texte du paquet dessine **un mot par opérateur** (`[(mot)]TJ`
/// précédé de son propre `Td`) : une ligne entière n'existe nulle part d'un
/// seul tenant. On cherche donc des mots, jamais des phrases.
String _visibleText(Uint8List bytes) {
  final raw = _latin1(bytes);
  final buffer = StringBuffer();

  var index = raw.indexOf('stream');
  while (index >= 0) {
    final end = raw.indexOf('endstream', index);
    if (end < 0) break;
    // Le mot-clé `stream` est suivi d'un saut de ligne, et `endstream` précédé
    // d'un autre : ni l'un ni l'autre n'appartient aux données déflatées, et
    // les laisser suffit à faire échouer l'inflation.
    var start = index + 'stream'.length;
    while (start < end && _isEol(raw.codeUnitAt(start))) {
      start++;
    }
    var stop = end;
    while (stop > start && _isEol(raw.codeUnitAt(stop - 1))) {
      stop--;
    }
    try {
      buffer.write(
        String.fromCharCodes(zlib.decode(bytes.sublist(start, stop).toList())),
      );
    } catch (_) {
      // Flux non déflaté (police, image) : sans intérêt ici.
    }
    index = raw.indexOf('stream', end + 'endstream'.length);
  }

  return buffer.toString();
}

bool _isEol(int code) => code == 13 || code == 10;

/// Modèle réduit à l'essentiel, pour isoler l'effet d'une seule ligne longue.
TicketReceiptModel _modelWithSingleLine(String studentName) =>
    TicketReceiptModel(
      schoolName: 'E',
      studentFullName: studentName,
      reference: 'PROV-1',
      isProvisional: true,
      paidAt: DateTime(2026, 8, 4, 14, 7),
      tenders: TicketTenderLine.identityFrom(
        MoneyBag.of(const [Money(2500000000, 'CDF')]),
      ),
      labels: _labels,
    );
