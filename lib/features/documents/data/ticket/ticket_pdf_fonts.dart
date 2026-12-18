import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;

/// Les deux polices du ticket PDF : Roboto Mono, normal et gras, **embarquées**
/// dans le document.
///
/// ⚠️ Jamais les polices intégrées au format (`Courier`, `Courier-Bold`). Elles
/// ne sont pas dans le fichier : c'est la machine qui les fournit à
/// l'affichage. Le 2026-12-13, après la montée d'un poste Linux en Ubuntu
/// 26.04, pdfium — le moteur de l'aperçu — a cessé de dessiner le Courier
/// maigre : le ticket ne montrait plus que ses lignes en gras, sans élève, sans
/// répartition, sans historique. Le PDF, lui, était complet. Une police
/// embarquée rend le ticket identique sur toute machine.
///
/// Roboto Mono garde la chasse de Courier (0,6 em, à 1/10 000 près) pour tous
/// les glyphes, gras compris : le gabarit de 48 colonnes ne bouge pas. Et elle
/// couvre l'Unicode, là où Courier s'arrêtait au WinAnsi.
///
/// Chargées une fois par session — un ticket s'affiche souvent.
class TicketPdfFonts {
  final pw.Font regular;
  final pw.Font bold;

  const TicketPdfFonts({required this.regular, required this.bold});

  static const String regularAsset =
      'assets/fonts/roboto_mono/RobotoMono-Regular.ttf';
  static const String boldAsset =
      'assets/fonts/roboto_mono/RobotoMono-Bold.ttf';

  static Future<TicketPdfFonts>? _loaded;

  /// Les polices, une fois chargées — `null` avant.
  ///
  /// Le rendu les prend ici **sans attendre** dès qu'elles sont là : attendre
  /// un futur né hors de la zone courante ne se résout jamais sous l'horloge
  /// simulée de `testWidgets`. Un test de widget qui rend un ticket précharge
  /// donc par [load] dans `setUpAll`.
  static TicketPdfFonts? get ready => _ready;
  static TicketPdfFonts? _ready;

  /// Un échec n'est pas retenu : le prochain appel recharge.
  static Future<TicketPdfFonts> load() => _loaded ??= _load()
      .then((fonts) => _ready = fonts)
      .catchError((Object error) {
        _loaded = null;
        throw error;
      });

  static Future<TicketPdfFonts> _load() async => TicketPdfFonts(
    regular: pw.Font.ttf(await rootBundle.load(regularAsset)),
    bold: pw.Font.ttf(await rootBundle.load(boldAsset)),
  );
}
