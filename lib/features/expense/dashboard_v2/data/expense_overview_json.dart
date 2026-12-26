/// La lecture stricte d'un objet du fil : un champ obligatoire absent ou mal
/// typé **lève**. Un zéro inventé ferait croire que rien n'a été dépensé.
extension type const ExpenseOverviewJson(Map<String, dynamic> raw) {
  static ExpenseOverviewJson of(Object? value) {
    if (value is Map<String, dynamic>) return ExpenseOverviewJson(value);
    if (value is Map) return ExpenseOverviewJson(value.cast());
    throw const FormatException('Dépenses : objet attendu.');
  }

  ExpenseOverviewJson object(String key) => of(raw[key]);

  ExpenseOverviewJson? objectOrNull(String key) =>
      raw[key] == null ? null : of(raw[key]);

  List<ExpenseOverviewJson> list(String key) {
    final value = raw[key];
    if (value is List) return [for (final item in value) of(item)];
    throw FormatException('Dépenses : liste attendue ($key).');
  }

  int integer(String key) {
    final value = raw[key];
    if (value is num) return value.toInt();
    throw FormatException('Dépenses : entier attendu ($key).');
  }

  int? integerOrNull(String key) => (raw[key] as num?)?.toInt();

  double? decimalOrNull(String key) => (raw[key] as num?)?.toDouble();

  bool flag(String key) {
    final value = raw[key];
    if (value is bool) return value;
    throw FormatException('Dépenses : booléen attendu ($key).');
  }

  String? textOrNull(String key) {
    final value = raw[key];
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  String text(String key) =>
      textOrNull(key) ??
      (throw FormatException('Dépenses : texte attendu ($key).'));

  /// `AAAA-MM-JJ`, un jour civil sans glissement de fuseau.
  DateTime day(String key) {
    final parsed = DateTime.parse(text(key));
    return DateTime(parsed.year, parsed.month, parsed.day);
  }
}
