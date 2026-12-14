import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/enrollment_dashboard_v2/enrollment_rhythm.dart';
import 'package:school_app_flutter/features/enrollment/presentation/helpers/dashboard_v2/ins_tdb_address.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/dashboard_v2/banner/ins_tdb_banner.dart';

void main() {
  group('adresse (Q2, I11)', () {
    test('le défaut n’écrit rien', () {
      expect(
        const InsTdbAddress().toParams().values.whereType<String>(),
        isEmpty,
      );
    });

    test('aller-retour : onglet et période précise', () {
      const address = InsTdbAddress(
        view: InsTdbView.students,
        period: RhythmPeriod.custom(from: '2026-09-01', to: '2026-09-30'),
      );
      expect(InsTdbAddress.fromParams(address.toParams()), address);
      expect(address.toParams(), {
        'onglet': 'eleves',
        'periode': 'precise',
        'du': '2026-09-01',
        'au': '2026-09-30',
      });
    });

    test('une adresse retouchée retombe sur le défaut', () {
      final a = InsTdbAddress.fromParams(const {
        'onglet': 'inconnu',
        'periode': 'precise',
        'du': '2026-09-30',
        'au': '2026-09-01',
      });
      expect(a, const InsTdbAddress());
      expect(
        InsTdbAddress.fromParams(const {
          'periode': 'precise',
          'du': 'hier',
        }).period,
        InsTdbAddress.defaultPeriod,
      );
    });

    test('aujourd’hui et l’ouverture se relisent', () {
      expect(
        InsTdbAddress.fromParams(const {'periode': 'aujourdhui'}).period,
        RhythmPeriod.today,
      );
      expect(
        InsTdbAddress.fromParams(const {'periode': 'ouverture'}).period.kind,
        RhythmPeriodKind.opening,
      );
    });
  });

  group('disposition du bandeau (§4.1, Q7, Q9)', () {
    InsTdbBannerLayout at(double w, [double h = 900]) =>
        InsTdbBannerLayout.of(receivedWidth: w, windowHeight: h);

    test('les formats de la spec', () {
      expect(at(328), InsTdbBannerLayout.stacked);
      expect(at(552), InsTdbBannerLayout.narrowRow);
      expect(at(668), InsTdbBannerLayout.narrowRow);
      expect(at(828), InsTdbBannerLayout.row);
      expect(at(1112), InsTdbBannerLayout.side);
      expect(at(1148), InsTdbBannerLayout.side);
    });

    test('fenêtre basse : le bandeau se resserre', () {
      expect(at(708, 360), InsTdbBannerLayout.low);
      // Trop étroit pour une ligne : on garde l'empilement.
      expect(at(328, 360), InsTdbBannerLayout.stacked);
    });
  });
}
