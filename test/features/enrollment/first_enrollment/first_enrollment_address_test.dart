import 'package:school_app_flutter/router/app_routes_names.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/rules/dossier_completeness.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/domain/entities/first_enrollment_query.dart';
import 'package:school_app_flutter/features/enrollment/first_enrollment/presentation/helpers/first_enrollment_address.dart';

/// I15 : la question vit dans l'adresse, et l'adresse la rend telle quelle.
void main() {
  test('une question complète fait l’aller-retour', () {
    const q = FirstEnrollmentQuery(
      list: FirstEnrollmentList.incomplete,
      missing: DossierGap.guardian,
      cycleId: 'p',
      levelId: 'p1',
      lastName: 'KABONGO',
      surname: 'MWAMBA',
      firstName: 'Daniel',
      matricule: 'GO-26-0023',
      period: EnrolledPeriod.week,
      sort: FirstEnrollmentSort.newest,
      view: FirstEnrollmentView.byLevel,
      page: 3,
    );
    expect(
      FirstEnrollmentAddress.fromParams(FirstEnrollmentAddress.toParams(q)),
      q,
    );
  });

  test('la question par défaut ne laisse rien dans l’adresse', () {
    final params = FirstEnrollmentAddress.toParams(
      const FirstEnrollmentQuery(),
    );
    expect(params.values.whereType<String>(), isEmpty);
  });

  test('une valeur inconnue retombe sur le défaut', () {
    final q = FirstEnrollmentAddress.fromParams({
      FirstEnrollmentAddress.listParam: 'n-importe-quoi',
      FirstEnrollmentAddress.periodParam: '???',
    });
    expect(q.list, FirstEnrollmentList.all);
    expect(q.period, EnrolledPeriod.year);
  });

  test('un motif sans la liste « à compléter » est ignoré (R5)', () {
    final q = FirstEnrollmentAddress.fromParams({
      FirstEnrollmentAddress.listParam: FirstEnrollmentAddress.toParams(
        const FirstEnrollmentQuery(list: FirstEnrollmentList.drafts),
      )[FirstEnrollmentAddress.listParam],
      FirstEnrollmentAddress.missingParam: FirstEnrollmentAddress.missingWord(
        DossierGap.guardian,
      ),
    });
    expect(q.missing, isNull);
  });

  group('I19 — après une inscription confirmée', () {
    test('Tous les élèves, sur la classe, triés par nom', () {
      final location = FirstEnrollmentAddress.afterConfirmation(
        levelId: 'lvl-1',
        cycleId: 'cyc-1',
      );
      final uri = Uri.parse(location);
      expect(uri.path, AppRoutesNames.premiereInscription);
      expect(uri.queryParameters, {'cycle': 'cyc-1', 'niveau': 'lvl-1'});
      final q = FirstEnrollmentAddress.fromParams(uri.queryParameters);
      expect(q.list, FirstEnrollmentList.all);
      expect(q.sort, FirstEnrollmentSort.name);
      expect(q.levelId, 'lvl-1');
      expect(q.cycleId, 'cyc-1');
      expect(q.page, 0);
    });
  });
}
