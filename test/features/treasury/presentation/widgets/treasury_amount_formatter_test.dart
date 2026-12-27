import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/common/treasury_amount_formatter.dart';

void main() {
  const formatter = TreasuryAmountFormatter();

  TextEditingValue typed(String text, int caret) => formatter.formatEditUpdate(
    TextEditingValue.empty,
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret),
    ),
  );

  test('les milliers se rangent, les centimes restent', () {
    expect(TreasuryAmountFormatter.group('2760000'), '2\u00A0760\u00A0000');
    expect(TreasuryAmountFormatter.group('4820,5'), '4\u00A0820,5');
    expect(TreasuryAmountFormatter.group('3 445 000'), '3\u00A0445\u00A0000');
    expect(TreasuryAmountFormatter.group('950'), '950');
  });

  test('une saisie qui n est pas un nombre reste telle quelle', () {
    expect(TreasuryAmountFormatter.group('abc'), 'abc');
    expect(TreasuryAmountFormatter.group(''), '');
  });

  test('le curseur garde les mêmes chiffres à sa droite', () {
    expect(typed('4820', 4).selection.end, 5);
    final middle = typed('48200', 2);
    expect(middle.text, '48\u00A0200');
    expect(middle.text.substring(middle.selection.end).trim(), '200');
    expect(typed('48200', 0).selection.end, 0);
  });

  test('effacer un séparateur efface le chiffre d à côté', () {
    TextEditingValue at(String text, int caret) => TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: caret),
    );
    const before = '1\u00A0234\u00A0567';
    // Retour arrière derrière le second séparateur : le 4 part.
    final back = formatter.formatEditUpdate(
      at(before, 6),
      at('1\u00A0234567', 5),
    );
    expect(back.text, '123\u00A0567');
    expect(back.selection.end, 4);
    // Suppr devant lui : le 5 part.
    final forward = formatter.formatEditUpdate(
      at(before, 5),
      at('1\u00A0234567', 5),
    );
    expect(forward.text, '123\u00A0467');
  });
}
