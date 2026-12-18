import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;

/// Les polices des documents PDF composés sur l'appareil : Inter pour le
/// corps, Lora pour les titres et les numéros — celles de l'écran.
///
/// ⚠️ **Toujours embarquées, jamais les polices intégrées au format**
/// (`Helvetica`, `Times`, `Courier`). Celles-ci ne sont pas dans le fichier :
/// c'est la machine qui les fournit à l'affichage. Le 2026-12-13, la montée
/// d'un poste Linux en Ubuntu 26.04 a suffi pour que l'aperçu (pdfium) cesse
/// d'en peindre une. Elles s'arrêtent en outre au Latin-1, et un sujet porte
/// des formules (H₂SO₄, ≥, x²). Le paquet `pdf` n'embarque que les glyphes
/// utilisés : le coût d'une police dans un export reste de quelques Ko.
///
/// Le ticket de caisse a sa propre police, à chasse fixe (`TicketPdfFonts`).
///
/// Chargées une fois par session — un document se réaffiche souvent.
class AppPdfFonts {
  final pw.Font body;
  final pw.Font bodyBold;
  final pw.Font title;
  final pw.Font italic;

  const AppPdfFonts({
    required this.body,
    required this.bodyBold,
    required this.title,
    required this.italic,
  });

  /// Le thème d'un document : Inter pour tout texte qui ne choisit pas sa
  /// police, Inter demi-gras pour `fontWeight: bold`.
  pw.ThemeData get theme => pw.ThemeData.withFont(base: body, bold: bodyBold);

  static Future<AppPdfFonts>? _loaded;

  /// Les polices, une fois chargées — `null` avant.
  ///
  /// À prendre **sans attendre** quand elles sont là : attendre un futur né
  /// hors de la zone courante ne se résout jamais sous l'horloge simulée de
  /// `testWidgets`. Un test de widget qui compose un document précharge donc
  /// par [load] dans `setUpAll`.
  static AppPdfFonts? get ready => _ready;
  static AppPdfFonts? _ready;

  /// [ready] s'il est là, sinon [load].
  static Future<AppPdfFonts> obtain() async => _ready ?? await load();

  /// Un échec n'est pas retenu : le prochain appel recharge.
  static Future<AppPdfFonts> load() => _loaded ??= _load()
      .then((fonts) => _ready = fonts)
      .catchError((Object error) {
        _loaded = null;
        throw error;
      });

  static Future<AppPdfFonts> _load() async {
    Future<pw.Font> font(String path) async =>
        pw.Font.ttf(await rootBundle.load(path));
    return AppPdfFonts(
      body: await font('assets/fonts/inter/Inter_18pt-Regular.ttf'),
      bodyBold: await font('assets/fonts/inter/Inter_18pt-SemiBold.ttf'),
      title: await font('assets/fonts/lora/Lora-SemiBold.ttf'),
      italic: await font('assets/fonts/lora/Lora-Italic.ttf'),
    );
  }
}
