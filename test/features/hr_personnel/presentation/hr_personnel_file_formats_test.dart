import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/components/status/sync_indicator.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/pages/hr_personnel_file_page.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_card.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/file/hr_file_table.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_file_snapshot.dart';

import '../../../test_helpers/reference_formats.dart';
import '../hr_file_fixture.dart';
import '../hr_personnel_builders.dart';
import 'hr_personnel_harness.dart';

/// Le Fichier aux formats de référence (AGENTS.md §« Écran neuf ») : cartes
/// puis liste, noms et fonctions longs, un refus à renvoyer, sans débordement.
void main() {
  final base = mockupFile(sync: {'kasongo': RecordSyncState.failed});
  final file = StaffFileSnapshot(
    members: [
      agent(
        'long',
        lastName: 'Kabasele-Tshimanga',
        middleName: 'Mwamba-Nkulu',
        firstName: 'Marie-Béatrice',
        jobTitle: 'Professeure principale de mathématiques et de physique',
        branches: const ['Mathématiques', 'Physique', 'Chimie'],
        staffNumber: null,
        syncState: RecordSyncState.failed,
      ),
      ...base.members,
    ],
    documentsByMember: base.documentsByMember,
    documentTypes: base.documentTypes,
    hasEverSynced: true,
  );

  testAtReferenceFormats('Fichier du personnel', (tester, format) async {
    await pumpHrScreen(
      tester,
      snapshot: file,
      screen: const HrPersonnelFileScreen(),
      size: null,
      network: networkAt(SyncStatus.offline),
    );
    await tester.pumpAndSettle();
    expect(find.byType(HrFileCard), findsNWidgets(12));
    expect(tester.takeException(), isNull);
    for (final target in [
      find.text('Nouvel agent'),
      find.text('Réessayer').first,
    ]) {
      final button = find.ancestor(of: target, matching: find.byType(InkWell));
      expect(
        tester.getSize(button.first).height,
        greaterThanOrEqualTo(AppDimensions.minTouchTarget),
      );
    }

    await tester.ensureVisible(find.text('Liste'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Liste'));
    await tester.pumpAndSettle();
    final table = find.byType(HrFileTable);
    expect(table, findsOneWidget);
    // Rien ne défile de côté, à aucun format.
    for (final element
        in find
            .descendant(of: table, matching: find.byType(Scrollable))
            .evaluate()) {
      final state = (element as StatefulElement).state as ScrollableState;
      if (state.widget.axisDirection == AxisDirection.right) {
        expect(state.position.maxScrollExtent, 0);
      }
    }
  });
}
