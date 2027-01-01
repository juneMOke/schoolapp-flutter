import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/school/domain/entities/school.dart';

void main() {
  School school(String name, {String? municipality, String? city}) =>
      School(id: 's1', name: name, municipality: municipality, city: city);

  test('la commune suit le nom', () {
    expect(
      school('C.S. Eteelo', municipality: 'Gombe').nameWithSite,
      'C.S. Eteelo · Gombe',
    );
  });

  test('un nom qui porte déjà sa commune ne la répète pas', () {
    expect(
      school('C.S. Eteelo · Gombe', municipality: 'Gombe').nameWithSite,
      'C.S. Eteelo · Gombe',
    );
  });

  test('sans commune, la ville ; sans rien, le nom seul', () {
    expect(school('C.S.', city: 'Matadi').nameWithSite, 'C.S. · Matadi');
    expect(school('C.S.').nameWithSite, 'C.S.');
  });
}
