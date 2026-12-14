import 'dart:io';
import 'dart:typed_data';

/// Lit, dans un PDF produit par le paquet `pdf`, les mots **réellement
/// peints**, dans l'ordre.
///
/// Le ticket embarque sa police (Roboto Mono, cf. `TicketPdfFonts`) : le texte
/// n'est plus écrit en clair (`[(mot)]TJ`), mais en numéros de glyphe
/// (`[<00010002>]TJ`), propres au sous-ensemble de CHAQUE police. On les
/// relit par la table `ToUnicode` de la police active (`/F5 6.75 Tf`) — la
/// même que suit un lecteur PDF pour copier le texte.
///
/// ⚠️ Le moteur de texte du paquet dessine **un mot par opérateur** : une
/// ligne entière n'existe nulle part d'un seul tenant. On cherche donc des
/// mots, jamais des phrases.
List<String> paintedWords(Uint8List bytes) {
  final raw = String.fromCharCodes(bytes);
  final cmaps = _toUnicodeByFont(raw, bytes);
  final words = <String>[];
  Map<int, String> current = const {};

  // Jamais `\[(.*?)\]TJ` : parti du motif de pointillés `[3 3] d`, il avalait
  // le `Tf` suivant, et le premier mot se lisait dans la mauvaise police.
  final operators = RegExp(r'/(F\d+) [0-9.]+ Tf|\[([^\[\]]*)\]TJ');
  for (final content in _inflatedStreams(raw, bytes)) {
    for (final m in operators.allMatches(content)) {
      if (m.group(1) case final font?) {
        current = cmaps[font] ?? const {};
        continue;
      }
      final word = _decodeTj(m.group(2)!, current);
      if (word.isNotEmpty) words.add(word);
    }
  }
  return words;
}

/// Le contenu d'un tableau `TJ` : chaînes hexadécimales (police embarquée,
/// glyphes sur 2 octets) ou littérales (police standard).
String _decodeTj(String array, Map<int, String> cmap) {
  final out = StringBuffer();
  for (final m in RegExp(r'<([0-9A-Fa-f]*)>|\((.*?)\)').allMatches(array)) {
    if (m.group(1) case final hex?) {
      for (var i = 0; i + 4 <= hex.length; i += 4) {
        final code = int.parse(hex.substring(i, i + 4), radix: 16);
        out.write(cmap[code] ?? '�');
      }
    } else {
      out.write(m.group(2));
    }
  }
  return out.toString();
}

/// `/F5` → sa table glyphe → texte.
Map<String, Map<int, String>> _toUnicodeByFont(String raw, Uint8List bytes) {
  final fonts = <String, Map<int, String>>{};
  final declaration = RegExp(r'/Name/(F\d+)/[^\n]*?/ToUnicode (\d+) 0 R');
  for (final m in declaration.allMatches(raw)) {
    final cmap = _objectStream(raw, bytes, int.parse(m.group(2)!));
    if (cmap == null) continue;
    final table = <int, String>{};
    for (final pair in RegExp(
      r'<([0-9A-Fa-f]{4})> <([0-9A-Fa-f]+)>',
    ).allMatches(cmap)) {
      final utf16 = pair.group(2)!;
      table[int.parse(pair.group(1)!, radix: 16)] = String.fromCharCodes([
        for (var i = 0; i + 4 <= utf16.length; i += 4)
          int.parse(utf16.substring(i, i + 4), radix: 16),
      ]);
    }
    fonts[m.group(1)!] = table;
  }
  return fonts;
}

String? _objectStream(String raw, Uint8List bytes, int number) {
  final header = RegExp('(^|\\n)$number 0 obj').firstMatch(raw);
  if (header == null) return null;
  final start = raw.indexOf('stream', header.end);
  if (start < 0) return null;
  return _inflate(raw, bytes, start);
}

Iterable<String> _inflatedStreams(String raw, Uint8List bytes) sync* {
  var index = raw.indexOf('stream');
  while (index >= 0) {
    final text = _inflate(raw, bytes, index);
    if (text != null) yield text;
    final end = raw.indexOf('endstream', index);
    if (end < 0) break;
    index = raw.indexOf('stream', end + 'endstream'.length);
  }
}

/// Le flux qui suit le mot-clé `stream` en [keyword], décompressé — `null`
/// pour un flux non déflaté (image, …).
String? _inflate(String raw, Uint8List bytes, int keyword) {
  final end = raw.indexOf('endstream', keyword);
  if (end < 0) return null;
  var start = keyword + 'stream'.length;
  while (start < end && _isEol(raw.codeUnitAt(start))) {
    start++;
  }
  var stop = end;
  while (stop > start && _isEol(raw.codeUnitAt(stop - 1))) {
    stop--;
  }
  try {
    return String.fromCharCodes(zlib.decode(bytes.sublist(start, stop)));
  } catch (_) {
    return null;
  }
}

bool _isEol(int code) => code == 13 || code == 10;
