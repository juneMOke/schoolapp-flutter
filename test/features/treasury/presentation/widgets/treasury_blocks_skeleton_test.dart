import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/skeletons/eteelo_skeleton.dart';
import 'package:school_app_flutter/features/treasury/presentation/widgets/states/treasury_blocks_skeleton.dart';

import '../../../../test_helpers/reference_formats.dart';
import '../../treasury_fixtures.dart';

void main() {
  testAtReferenceFormats('deux rangées de deux blocs, puis un bloc large', (
    tester,
    _,
  ) async {
    await tester.pumpWidget(
      treasuryHost(
        const SingleChildScrollView(
          child: TreasuryBlocksSkeleton(
            rows: 2,
            wide: true,
            semanticsLabel: 'Chargement',
          ),
        ),
      ),
    );
    // Cinq blocs de cinq traits.
    expect(find.byType(EteeloSkeletonBox), findsNWidgets(25));
    expect(find.bySemanticsLabel('Chargement'), findsOneWidget);
  });
}
