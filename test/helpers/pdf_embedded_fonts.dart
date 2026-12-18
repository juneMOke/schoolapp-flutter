import 'dart:convert';
import 'dart:typed_data';

/// Les polices **standard** qu'un PDF cite : `Helvetica`, `Times`, `Courier`,
/// `Symbol`, `ZapfDingbats`. Elles ne sont pas dans le fichier — la machine
/// les fournit à l'affichage, et un poste mis à jour a cessé d'en peindre une
/// (2026-12-13 : le ticket ne montrait plus que ses lignes grasses). Un
/// document composé sur l'appareil doit en citer zéro.
///
/// Le dictionnaire d'une police n'est pas compressé : on le lit en clair.
List<String> standardFontsCited(Uint8List pdf) =>
    RegExp(
          r'/BaseFont/((?:Helvetica|Times|Courier|Symbol|ZapfDingbats)[A-Za-z-]*)',
        )
        .allMatches(latin1.decode(pdf, allowInvalid: true))
        .map((m) => m.group(1)!)
        .toList();

/// Les polices réellement embarquées (`/FontFile2`) — au moins une attendue.
int embeddedFontFiles(Uint8List pdf) =>
    '/FontFile2'.allMatches(latin1.decode(pdf, allowInvalid: true)).length;
