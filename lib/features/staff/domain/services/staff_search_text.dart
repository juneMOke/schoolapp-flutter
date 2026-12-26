/// Le repli propre au personnel, posé **avant** `SearchNormalizationHelper`,
/// pour chercher comme le serveur (`Texts.fold`) : l'apostrophe courbe vaut la
/// droite, un accent décomposé (« e » suivi de U+0301) tombe comme « é », et
/// les lettres accentuées hors Latin-1 (« Ŭ ») rejoignent leur lettre nue.
///
/// Il vit ici et non dans le socle : le repli partagé sert aussi à des clés
/// d'identité et à l'annuaire des payeurs, qu'il ne faut pas déplacer.
abstract final class StaffSearchText {
  static final _marks = RegExp('[\u0300-\u036f]');
  static final _apostrophes = RegExp('[\u2018\u2019]');

  static const _letters = {
    'a': 'āăąǎḁạảấầẩẫậắằẳẵặ',
    'b': 'ḃḅḇ',
    'c': 'ćĉċčḉ',
    'd': 'ďḋḍḏḑḓ',
    'e': 'ēĕėęěḕḗḙḛḝẹẻẽếềểễệ',
    'f': 'ḟ',
    'g': 'ĝğġģḡ',
    'h': 'ĥḣḥḧḩḫẖ',
    'i': 'ĩīĭįǐḭḯỉị',
    'j': 'ĵ',
    'k': 'ķḱḳḵ',
    'l': 'ĺļľḷḹḻḽ',
    'm': 'ḿṁṃ',
    'n': 'ńņňṅṇṉṋ',
    'o': 'ōŏőǒṍṏṑṓọỏốồổỗộớờởỡợ',
    'p': 'ṕṗ',
    'r': 'ŕŗřṙṛṝṟ',
    's': 'śŝşšṡṣṥṧṩ',
    't': 'ţťṫṭṯṱẗ',
    'u': 'ũūŭůűųǔǖǘǚǜṳṵṷṹṻụủứừửữự',
    'v': 'ṽṿ',
    'w': 'ŵẁẃẅẇẉẘ',
    'x': 'ẋẍ',
    'y': 'ŷẏẙỳỵỷỹ',
    'z': 'źżžẑẓẕ',
  };

  static final Map<String, String> _plain = {
    for (final MapEntry(key: plain, value: accented) in _letters.entries)
      for (final rune in accented.runes) String.fromCharCode(rune): plain,
  };

  /// Le repli de la recherche : les accents, et l'apostrophe.
  static String fold(String value) =>
      foldAccents(value).replaceAll(_apostrophes, "'");

  /// Le repli du tri : les accents seuls. Comme sur le serveur, l'apostrophe
  /// courbe et la droite y restent distinctes.
  static String foldAccents(String value) {
    final text = value.toLowerCase().replaceAll(_marks, '');
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      final char = String.fromCharCode(rune);
      buffer.write(_plain[char] ?? char);
    }
    return buffer.toString();
  }
}
