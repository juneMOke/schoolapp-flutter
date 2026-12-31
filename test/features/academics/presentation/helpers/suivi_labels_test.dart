import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/academics_class_visual.dart';
import 'package:school_app_flutter/features/academics/presentation/helpers/suivi_labels.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

void main() {
  test('« d\'algèbre », « de français »', () {
    String title(String b) =>
        AppLocalizationsFr().crsEvCourseTitle(SuiviLabels.elides(b), b);
    expect(title('algèbre'), 'Évaluations d\'algèbre');
    expect(title('éducation civique'), 'Évaluations d\'éducation civique');
    expect(title('français'), 'Évaluations de français');
  });

  test('une classe sans lettre se dit en entier', () {
    expect(ClassroomIdentity.inText('7e CTEB A'), '7A');
    expect(ClassroomIdentity.inText('7ème Année'), '7ème Année');
  });
}
