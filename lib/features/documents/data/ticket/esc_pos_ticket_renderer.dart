import 'dart:typed_data';

import 'package:school_app_flutter/features/documents/data/ticket/ticket_code_page.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_charset.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_logo_band.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_receipt_model.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_line.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_text_layout.dart';
import 'package:school_app_flutter/features/documents/domain/ticket/ticket_qr_band.dart';

/// Ce que le massicot doit faire en fin de ticket.
enum TicketCutMode {
  /// Aucune commande de coupe — l'avance papier seule, pour une imprimante à
  /// barre de déchirure.
  ///
  /// **C'est le mode de la NT-8003DD**, qui n'a pas de massicot : on déchire à
  /// la main. L'avance ([EscPosTicketRenderer.defaultFeedLines]) porte alors
  /// seule la responsabilité de faire sortir la dernière ligne du mécanisme.
  none,

  /// `GS V 1` — coupe partielle (un point de papier reste attaché).
  partial,

  /// `GS V 0` — coupe complète.
  full,
}

/// Rend le reçu provisoire en **flux d'octets ESC/POS** — la sortie primaire de
/// RG-012-10, vers la thermique Bluetooth 80 mm.
///
/// ## Le même gabarit que le PDF, sans exception (AM-2)
///
/// Tout le contenu vient de [TicketTextLayout], exactement comme
/// `PdfTicketRenderer`. Ce renderer ne décide d'**aucune** mise en page : c'est
/// ce qui rend le critère d'acceptation de l'ADR — même contenu textuel entre
/// les deux sorties — vérifiable par une simple comparaison de chaînes, sans
/// imprimante.
///
/// La **bande de logo** est la seule exception, et elle ne contredit pas la
/// règle : elle est posée par ce renderer en amont du texte, jamais par le
/// gabarit, exactement comme la consigne de découpe l'est côté PDF. Le corps de
/// texte reste identique avec ou sans elle, donc le critère tient.
///
/// **Aucun enrichissement typographique n'est appliqué**, et c'est un choix :
/// ni gras, ni double hauteur, ni centrage matériel.
///
/// * ⚠️ **Jamais de double largeur (`GS ! n`)** : elle diviserait par deux le
///   nombre de colonnes et reproduirait le défaut typographique déjà documenté
///   dans `PdfTicketRenderer` — un gabarit textuel parfaitement valide, et un
///   papier où « Montant reçu … 25 » se replie sur « 000,00 CDF ».
/// * ⚠️ **Jamais de centrage matériel (`ESC a 1`)** : le gabarit centre déjà
///   avec des espaces. Les deux cumulés décaleraient tout vers la droite. Le
///   flux force donc l'alignement à gauche.
///
/// ## Ce que l'initialisation protège
///
/// Une thermique **garde son état entre deux travaux**. Sans `ESC @` en tête,
/// un gras, une page de code ou un alignement laissés par l'impression
/// précédente — la nôtre ou celle d'une autre application — s'appliqueraient au
/// ticket suivant. L'initialisation n'est donc pas une politesse : c'est la
/// seule garantie qu'un ticket ne dépend pas de celui d'avant.
abstract final class EscPosTicketRenderer {
  /// Nombre de colonnes du gabarit — 48, la police A d'un rouleau de 80 mm.
  static const int columns = TicketTextLayout.defaultColumns;

  /// Lignes d'avance avant la déchirure.
  ///
  /// Non décoratif, et **porteur** sur une imprimante sans massicot comme la
  /// NT-8003DD : la tête d'impression est en retrait de la barre de déchirure,
  /// et sans cette avance les dernières lignes du ticket — dont la phrase de
  /// conservation — restent **dans le mécanisme**. Le parent repart avec un
  /// papier amputé.
  ///
  /// ✅ **Calée au papier le 2026-08-11 sur la NT-8003DD : 6 lignes** (~25 mm à
  /// 203 dpi et à l'interligne ESC/POS par défaut, où une ligne vaut ~4,2 mm).
  /// La valeur a été balayée sur 2/4/6/8/10 au banc `/dev/ticket-print`, en
  /// déchirant à chaque fois — c'est le seul protocole qui répond, l'estimation
  /// théorique donnait 4 et déchirait dans le texte.
  ///
  /// ⚠️ **À recaler si le modèle d'imprimante change** : la distance entre la
  /// tête et la barre de déchirure est propre au mécanisme, pas au format de
  /// papier. Trop court, on déchire dans « Conservez ce ticket… » ; trop long,
  /// on jette quelques centimètres de rouleau à **chaque** encaissement — une
  /// trentaine par jour dans une école.
  static const int defaultFeedLines = 6;

  // ── Commandes ESC/POS ──────────────────────────────────────────────────────
  static const int _esc = 0x1B;
  static const int _gs = 0x1D;
  static const int _lf = 0x0A;

  /// Marque du caractère refusé. Identique à `TicketCharset.replacement` : la
  /// même donnée illisible doit produire le même signe sur les deux sorties.
  static const int _replacement = 0x3F; // '?'

  /// Rend [model] prêt à écrire sur le socket de l'imprimante.
  ///
  /// [logoBand] est posée en tête, **avant la première ligne de texte**. Elle
  /// n'entre pas dans le gabarit : cf. `TicketLogoBand`.
  static Uint8List render(
    TicketReceiptModel model, {
    int columns = TicketTextLayout.defaultColumns,
    TicketCodePage codePage = TicketCodePage.cp1252,
    TicketCutMode cut = TicketCutMode.none,
    int feedLines = defaultFeedLines,
    TicketLogoBand? logoBand,
  }) => renderRichLines(
    TicketTextLayout.renderRich(model, columns: columns),
    columns: columns,
    codePage: codePage,
    cut: cut,
    feedLines: feedLines,
    logoBand: logoBand,
  );

  /// Même flux, à partir de lignes déjà composées.
  ///
  /// Exposé pour la **sonde de page de code** : déterminer ce que le matériel
  /// supporte demande d'imprimer une ligne accentuée sous plusieurs sélecteurs,
  /// pas un ticket complet.
  ///
  /// ⚠️ [logoBand] y est **facultative et laissée nulle par la sonde**. C'est
  /// pour ça que le logo entre par [render] et pas ici : une bande posée sans
  /// condition dans cette méthode ferait sortir un logo à chaque sonde
  /// matérielle, pour une ligne accentuée.
  static Uint8List renderLines(
    List<String> lines, {
    TicketCodePage codePage = TicketCodePage.cp1252,
    TicketCutMode cut = TicketCutMode.none,
    int feedLines = defaultFeedLines,
    TicketLogoBand? logoBand,
  }) => renderRichLines(
    [for (final line in lines) TicketLine.plain(line)],
    codePage: codePage,
    cut: cut,
    feedLines: feedLines,
    logoBand: logoBand,
  );

  /// Même flux, à partir de lignes **attribuées**.
  ///
  /// C'est ici que le gras entre sur le fil, et nulle part ailleurs :
  /// `ESC E 1` avant la ligne, `ESC E 0` après. Deux raisons de l'émettre
  /// ligne à ligne plutôt qu'en plages :
  ///
  /// - **le flux reste recomposable** — n'importe quelle ligne peut être lue,
  ///   retirée ou réordonnée sans laisser le mécanisme en gras derrière elle ;
  /// - **six octets par ligne grasse**, sur un ticket qui en compte une
  ///   poignée : le gain d'une plage ne se mesurerait pas.
  ///
  /// ⚠️ `ESC E` est une **double frappe dans la même cellule** : la largeur de
  /// caractère ne bouge pas, et l'invariant de 48 colonnes tient. C'est ce qui
  /// sépare le gras de la double largeur (`GS ! n`), que ce renderer n'émet
  /// jamais.
  static Uint8List renderRichLines(
    List<TicketLine> lines, {
    int columns = TicketTextLayout.defaultColumns,
    TicketCodePage codePage = TicketCodePage.cp1252,
    TicketCutMode cut = TicketCutMode.none,
    int feedLines = defaultFeedLines,
    TicketLogoBand? logoBand,
  }) {
    final out = BytesBuilder();

    // `ESC @` — remise à zéro complète, cf. la note de classe.
    out.add(<int>[_esc, 0x40]);
    // `ESC t n` — la page de code sous laquelle les octets qui suivent seront lus.
    out.add(<int>[_esc, 0x74, codePage.selector]);
    // `ESC a 0` — alignement à gauche : le gabarit centre déjà avec des espaces.
    out.add(<int>[_esc, 0x61, 0x00]);

    // La bande vient APRÈS la réinitialisation — posée avant, `ESC @`
    // l'effacerait — et AVANT la première ligne. Une bande absente ou
    // inexploitable ne laisse rien du tout : le flux est alors identique, octet
    // pour octet, à celui d'un ticket sans logo.
    if (logoBand != null && logoBand.isUsable) {
      out.add(_rasterBand(logoBand));
    }

    for (final line in lines) {
      // Le QR passe par `GS v 0`, comme la bande de logo : un QR qui ne
      // s'encode pas ne laisse rien, plutôt qu'un carré illisible.
      if (line.qrPayload case final payload?) {
        final band = TicketQrBand.of(
          payload,
          paperDots: TicketQrBand.paperDotsFor(columns),
        );
        // Un QR impossible garde sa ligne, comme le pivot textuel où il vaut
        // `''` : le flux reste aligné ligne pour ligne sur le texte.
        if (band != null && band.isUsable) {
          out.add(_rasterBand(band));
        } else {
          out.addByte(_lf);
        }
        continue;
      }
      // `ESC E 1` / `ESC E 0` — accentuation. Posée et RETIRÉE autour de chaque
      // morceau gras : `ESC @` en tête remet le mécanisme à zéro, mais rien d'autre ne
      // le ferait si une ligne grasse était la dernière du flux.
      for (final run in line.runs) {
        if (run.bold) out.add(const <int>[_esc, 0x45, 0x01]);
        out.add(encodeLine(run.text, codePage));
        if (run.bold) out.add(const <int>[_esc, 0x45, 0x00]);
      }
      out.addByte(_lf);
    }

    // `ESC d n` — avance de n lignes, pour dégager le mécanisme.
    if (feedLines > 0) out.add(<int>[_esc, 0x64, feedLines]);

    final cutCommand = switch (cut) {
      TicketCutMode.none => null,
      TicketCutMode.partial => const <int>[_gs, 0x56, 0x01],
      TicketCutMode.full => const <int>[_gs, 0x56, 0x00],
    };
    if (cutCommand != null) out.add(cutCommand);

    return out.takeBytes();
  }

  /// Assemble [copies] exemplaires d'un ticket **déjà rendu** en un seul flux.
  ///
  /// Chaque exemplaire garde son `ESC @` de tête et son avance de fin : il ne
  /// dépend donc pas de celui d'avant, exactement comme deux tickets tirés
  /// l'un après l'autre. Entre deux exemplaires, une ligne pointillée — posée
  /// APRÈS l'avance, donc dans le blanc qui dépasse de la barre — montre où
  /// séparer à la main : la NT-8003DD n'a pas de massicot, et le caissier
  /// déchire la bande entière d'un coup avant de la partager.
  ///
  /// La ligne n'est que des tirets ASCII : elle se lit sous toute page de code
  /// et n'a aucune langue. Elle n'appartient à aucun exemplaire — le critère
  /// « même texte que le PDF » porte sur le ticket, et le ticket est intact.
  ///
  /// ⚠️ **Un seul flux, jamais n envois** : cf. `ThermalPrinterPort.printBytes`.
  static Uint8List joinCopies(Uint8List ticket, int copies) {
    if (copies <= 1) return ticket;
    final out = BytesBuilder(copy: false);
    for (var i = 0; i < copies; i++) {
      if (i > 0) out.add(_tearLine);
      out.add(ticket);
    }
    return out.takeBytes();
  }

  /// Octets nuls posés en tête de chaque **envoi**, avant le premier ticket :
  /// assez pour combler la plus grosse bande raster qu'un envoi précédent ait
  /// pu laisser inachevée.
  ///
  /// ## Pourquoi : l'imprimante garde une image entamée d'un jour à l'autre
  ///
  /// Une liaison qui se ferme trop tôt (application tuée, Bluetooth coupé,
  /// ancienne version sans vidange) coupe le flux au milieu d'un `GS v 0`.
  /// L'imprimante, restée allumée, attend alors le reste de la bande — et le
  /// prélève sur l'envoi suivant, même le lendemain : `ESC @` et le début du
  /// logo y deviennent des lignes de points, puis le reste du logo sort en
  /// texte (constaté le 2026-11-03 sur la NT-8003DD, à la première impression
  /// du jour). `ESC @` n'y peut rien : en plein raster, ce n'est qu'une donnée.
  ///
  /// Des zéros comblent une bande en attente par du **blanc** ; hors raster,
  /// une imprimante ESC/POS ignore `NUL`. Le ticket qui suit commence par son
  /// propre `ESC @` et repart donc d'un état connu, quoi qu'ait laissé l'envoi
  /// d'avant. Taille : une bande complète de [_rasterStripRows] lignes à la
  /// laize maximale — aucune commande de ce renderer n'en attend davantage.
  ///
  /// Un accesseur, pas un champ : une liste partagée se modifie en place.
  static Uint8List get resyncPreamble => Uint8List(resyncPreambleLength);

  /// Longueur de [resyncPreamble] : 128 × 72 = 9 216 octets, ~1 s de liaison.
  static const int resyncPreambleLength =
      _rasterStripRows * (TicketLogoBand.maxWidthDots ~/ 8);

  /// [stream] précédé de [resyncPreamble] : ce qui part réellement sur une
  /// liaison qui vient de s'ouvrir.
  static Uint8List withResync(Uint8List stream) =>
      (BytesBuilder(copy: false)
            ..add(resyncPreamble)
            ..add(stream))
          .takeBytes();

  /// `- - - …` sur toute la largeur, puis `LF`.
  static final Uint8List _tearLine = Uint8List.fromList([
    ...('- ' * (columns ~/ 2)).codeUnits,
    _lf,
  ]);

  /// `GS v 0` — l'image raster de la bande, prête à écrire.
  ///
  /// Forme de la commande : `GS v 0 m xL xH yL yH` puis les octets de points.
  /// `m = 0` est le mode normal ; `xL/xH` portent la largeur **en octets**
  /// (l'unité de la commande, d'où le multiple de 8) et `yL/yH` la hauteur en
  /// lignes de points, tous deux en petit-boutiste.
  ///
  /// ## L'inversion, et pourquoi elle vit ici
  ///
  /// La bande arrive en **convention PNG — `1` = blanc**. `GS v 0` lit
  /// l'inverse : un bit à 1 est un point **imprimé**. Versés tels quels, ces
  /// octets sortiraient un rectangle noir de la taille de la bande, portant le
  /// sceau en réserve blanche, et chaufferaient la tête sur presque toute sa
  /// surface à chaque ticket.
  ///
  /// L'inversion est donc faite ici, et **seulement ici** : c'est la seule
  /// brique du dépôt qui connaisse `GS v 0`. Le transport reste un fichier
  /// standard, affichable et vérifiable à l'œil par n'importe qui, et le
  /// serveur ne livre jamais d'octets pré-inversés.
  ///
  /// ## Ce qui n'est pas fait ici, et ne doit pas l'être
  ///
  /// **Aucun tramage** : la bande arrive déjà en 1 bit, dérivée par seuil côté
  /// serveur. Un logo à aplats — un sceau circulaire à texte en réserve — perd
  /// son anneau et son texte sous un Floyd-Steinberg.
  ///
  /// **Aucun centrage** : `ESC a 1` est interdit par le contrat de cette classe
  /// et le flux force `ESC a 0`. La bande arrive donc **déjà centrée dans ses
  /// octets**, le blanc de part et d'autre faisant partie de l'image.
  ///
  /// ## Par bandes de [_rasterStripRows] lignes
  ///
  /// Une image haute part en plusieurs `GS v 0` collés, sans saut entre eux :
  /// une imprimante Bluetooth bon marché tronque ou brouille une commande
  /// plus grosse que son tampon. Un QR de 294 lignes faisait 21 Ko d'un seul
  /// bloc ; découpé, aucun ne dépasse celui de la bande de logo (128 lignes),
  /// que la NT-8003DD imprime déjà — et la bande de logo, elle, sort d'un seul
  /// bloc, octet pour octet comme avant.
  static const int _rasterStripRows = 128;

  static Uint8List _rasterBand(TicketLogoBand band) {
    final widthBytes = band.bytesPerRow;
    final out = BytesBuilder();

    for (var top = 0; top < band.heightDots; top += _rasterStripRows) {
      final rows = band.heightDots - top < _rasterStripRows
          ? band.heightDots - top
          : _rasterStripRows;
      out.add(<int>[
        _gs, 0x76, 0x30, 0x00, //
        widthBytes & 0xFF, (widthBytes >> 8) & 0xFF,
        rows & 0xFF, (rows >> 8) & 0xFF,
      ]);
      final from = top * widthBytes;
      final strip = Uint8List(rows * widthBytes);
      for (var i = 0; i < strip.length; i++) {
        strip[i] = ~band.bits[from + i] & 0xFF;
      }
      out.add(strip);
    }

    // La tête revient en début de ligne : sans ce saut, la première ligne de
    // texte s'imprimerait à la suite de la bande plutôt qu'en dessous.
    out.addByte(_lf);
    return out.takeBytes();
  }

  /// Encode une ligne en octets, sous [codePage].
  ///
  /// ## La garde qui compte vraiment
  ///
  /// `TicketCharset` garantit l'imprimabilité au sens **Unicode** : chaque
  /// caractère tient sur un octet. Ça ne suffit pas ici. Sur le fil ESC/POS, un
  /// octet inférieur à `0x20` n'est pas un caractère, c'est une **commande** :
  /// un `0x1B` venu du nom d'une école injecterait une séquence d'échappement
  /// dans le flux, et un `0x0A` casserait l'invariant de largeur sur lequel
  /// repose tout le gabarit — la ligne suivante partirait décalée, montants
  /// compris.
  ///
  /// Les domaines de commande (`0x00–0x1F`, `0x7F–0x9F`) sont donc remplacés
  /// par `?`, **visiblement**. C'est la même règle que `TicketCharset` applique
  /// à l'étage au-dessus, pour la même raison : un caractère manquant se
  /// corrige, un ticket corrompu se croit juste.
  static Uint8List encodeLine(String line, TicketCodePage codePage) {
    // `printable` est idempotent : l'appliquer ici coûte un balayage et couvre
    // les appelants de `renderLines`, qui apportent leurs propres lignes.
    final source = TicketCharset.printable(line);
    final bytes = Uint8List(source.runes.length);

    var i = 0;
    for (final rune in source.runes) {
      bytes[i++] = _isPrintableByte(rune)
          ? codePage.encode(rune)
          : _replacement;
    }
    return bytes;
  }

  /// Vrai si [rune] désigne un caractère que l'imprimante posera sur le papier
  /// — par opposition à un domaine de commande ou à un point de code que
  /// `TicketCharset` n'a pas su ramener sur un octet.
  static bool _isPrintableByte(int rune) {
    if (rune > 0xFF) return false; // hors Latin-1 : ne devrait pas arriver.
    if (rune < 0x20) return false; // C0 — commandes.
    if (rune >= 0x7F && rune <= 0x9F) return false; // DEL + C1.
    return true;
  }
}
