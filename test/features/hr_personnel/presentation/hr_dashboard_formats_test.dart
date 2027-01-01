import 'package:flutter/material.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_pill.dart';
import 'package:school_app_flutter/core/components/banners/kuba_banner_tabs.dart';
import 'package:school_app_flutter/core/components/tables/eteelo_page_numbers.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_dossiers_panel.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/widgets/dash/hr_roster_table.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_category_key.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_staff_member_row.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';

import '../../../test_helpers/reference_formats.dart';
import '../hr_personnel_builders.dart';
import 'hr_dashboard_harness.dart';

/// Le tableau de bord aux formats de référence (AGENTS.md §« Écran neuf ») :
/// indicateurs, répartition et « Qui sont-ils », avec des noms et des
/// fonctions longs, sans débordement — et le tri reste offert.
void main() {
  final rows = [
    serverRow(
      'a',
      lastName: 'KABASELE-TSHIMANGA',
      middleName: 'Mwamba-Nkulu',
      firstName: 'Marie-Béatrice',
      sex: StaffSex.female,
      jobTitle: 'Professeure principale de mathématiques et de physique',
      entryDate: '2009-09-01',
      seniorityYears: 17,
      contractKind: StaffContractKind.vacataire,
      dossier: const HrDossierCount(provided: 2, required: 4),
    ),
    serverRow('b', lastName: 'MAYALA', firstName: 'Ruth', sex: null),
    serverRow(
      'c',
      lastName: 'ÉLONGO',
      firstName: 'Béatrice',
      category: HrCategoryKey.support,
      jobTitle: 'Agente d’entretien',
      entryDate: null,
      seniorityYears: null,
      contractKind: null,
    ),
  ];

  // Plus d'une page (la barre de pagination), et un agent pas encore parti
  // (l'alerte de synchro) : les blocs qui s'ajoutent hors du cas nominal.
  final many = [
    ...rows,
    for (var i = 0; i < 22; i++)
      serverRow('m$i', lastName: 'AGENT ${i.toString().padLeft(2, '0')}'),
  ];

  testAtReferenceFormats('Tableau de bord RH', (tester, format) async {
    await pumpHrDashboard(
      tester,
      server: FakeHrStaffDashboard(many),
      local: snapshotOf([agent('a', syncState: RecordSyncState.pending)]),
      size: null,
    );
    await tester.pumpAndSettle();
    expect(find.byType(KubaBannerPill), findsOneWidget);
    expect(find.byType(HrDossiersPanel), findsOneWidget);
    final tab = find.descendant(
      of: find.byType(KubaBannerTabs<bool>),
      matching: find.byIcon(Icons.groups_outlined),
    );
    await tester.ensureVisible(tab);
    await tester.tap(tab);
    await tester.pumpAndSettle();
    final pages = find.byType(EteeloPageNumbers);
    await tester.ensureVisible(find.byType(HrRosterTable));
    expect(pages, findsOneWidget);
  });
}
