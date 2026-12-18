import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:school_app_flutter/core/export/app_pdf_fonts.dart';

/// Le **gabarit commun** des exports PDF du module Inscriptions.
///
/// Deux documents le partagent — le classement par niveau et la liste
/// nominative du jour — et c'est le point : posés côte à côte sur un bureau,
/// ils doivent se reconnaître comme deux pages de la même école. Dupliquer le
/// chrome, c'était garantir qu'ils divergent à la première retouche.
///
/// ## Les polices sont EMBARQUÉES : Inter, et Lora pour le titre
///
/// Tout document qui pose ce gabarit prend le thème d'[AppPdfFonts] : le texte
/// courant en hérite (Inter), le gras passe par `fontWeight`, le titre serif
/// reçoit Lora. Jamais `helvetica` ni `times` : intégrées au format, elles ne
/// sont pas dans le fichier, et un poste mis à jour a cessé d'en peindre une
/// (cf. [AppPdfFonts]). Le paquet n'embarque que les glyphes utilisés : quelques
/// Ko par export, pas les ~250 Ko d'une police entière.
abstract final class EnrollmentPdfKit {
  /// Bleu ardoise du design system, en espace PDF.
  static const PdfColor accent = PdfColor.fromInt(0xFF1B4D6B);
  static const PdfColor muted = PdfColor.fromInt(0xFF5C5852);
  static const PdfColor zebra = PdfColor.fromInt(0xFFF4F1EA);

  static const double titleSize = 24;
  static const double overtitleSize = 8;
  static const double bodySize = 10;

  /// A4, marges 16/14 mm — le gabarit de la spec.
  static PdfPageFormat get pageFormat => PdfPageFormat.a4.copyWith(
    marginTop: 16 * PdfPageFormat.mm,
    marginBottom: 16 * PdfPageFormat.mm,
    marginLeft: 14 * PdfPageFormat.mm,
    marginRight: 14 * PdfPageFormat.mm,
  );

  /// Sur-titre capitales, titre serif, ligne de contexte.
  static pw.Widget header({
    required String overtitle,
    required String title,
    required String subtitle,
    required AppPdfFonts fonts,
  }) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          overtitle.toUpperCase(),
          style: const pw.TextStyle(
            fontSize: overtitleSize,
            letterSpacing: 1,
            color: accent,
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          title,
          style: pw.TextStyle(
            font: fonts.title,
            fontSize: titleSize,
            color: accent,
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          subtitle,
          style: const pw.TextStyle(fontSize: bodySize, color: muted),
        ),
        pw.SizedBox(height: 10),
      ],
    );
  }

  /// Le pied porte le **périmètre** du document : sans lui, une feuille
  /// imprimée puis posée sur un bureau ne dit plus de quelle année ni de quel
  /// jour elle parle, et deux exports deviennent indiscernables.
  static pw.Widget footer(String text) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(top: 8),
      child: pw.Text(
        text,
        style: const pw.TextStyle(fontSize: 8, color: muted),
      ),
    );
  }

  /// L'en-tête de table est **souligné**, pas coloré en fond : à l'impression
  /// noir et blanc d'une imprimante de bureau, un aplat se lit comme une ligne
  /// de données grisée.
  static const pw.BoxDecoration headerRowDecoration = pw.BoxDecoration(
    border: pw.Border(bottom: pw.BorderSide(color: accent, width: 1.5)),
  );

  static pw.Widget headerCell(String text, {bool alignRight = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 4),
      child: pw.Text(
        text,
        textAlign: alignRight ? pw.TextAlign.right : pw.TextAlign.left,
        style: pw.TextStyle(
          fontWeight: pw.FontWeight.bold,
          fontSize: bodySize,
          color: accent,
        ),
      ),
    );
  }

  static pw.Widget cell(String text, {bool alignRight = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: pw.Text(
        text,
        textAlign: alignRight ? pw.TextAlign.right : pw.TextAlign.left,
        style: const pw.TextStyle(fontSize: bodySize),
      ),
    );
  }

  /// Ligne zébrée un rang sur deux.
  static pw.BoxDecoration? rowDecoration(int index) =>
      index.isOdd ? const pw.BoxDecoration(color: zebra) : null;
}
