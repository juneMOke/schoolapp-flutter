import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/hr_personnel/domain/hr_file_change.dart';
import 'package:school_app_flutter/features/hr_personnel/presentation/helpers/hr_file_notice.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:school_app_flutter/l10n/app_localizations_fr.dart';

import '../hr_personnel_builders.dart';

void main() {
  final before = snapshotOf([agent('a')]);

  String? said(HrFileChange? change, {bool online = false}) => change == null
      ? null
      : HrFileNotice.message(AppLocalizationsFr(), change, online: online);

  test('une création se reconnaît à son matricule provisoire', () {
    final after = snapshotOf([
      agent('a'),
      agent('pull', staffNumber: 'ETL-AG-0099'),
      agent(
        'neuf',
        lastName: 'Kiala',
        middleName: null,
        firstName: 'Hervé',
        staffNumber: null,
        provisionalNumber: 'PROV-AG-24109',
        syncState: RecordSyncState.pending,
      ),
    ]);
    final change = HrFileChange.between(before, after, agentId: null);

    expect(change, isA<HrFileAdded>());
    expect(
      said(change),
      'Kiala Hervé ajouté au fichier\nEnregistré sur la tablette · matricule '
      'provisoire PROV-AG-24109 — partira au retour du réseau',
    );
    expect(said(change, online: true), contains('envoi au serveur en cours'));
  });

  test("un matricule ou un envoi arrivé n'est pas une modification", () {
    final after = snapshotOf([
      agent('a', staffNumber: 'AUTRE', syncState: RecordSyncState.pending),
    ]);
    expect(HrFileChange.between(before, after, agentId: 'a'), isNull);
  });

  test('une fonction changée se dit', () {
    final after = snapshotOf([
      agent('a', jobTitle: 'Préfet', syncState: RecordSyncState.pending),
    ]);
    expect(
      said(HrFileChange.between(before, after, agentId: 'a')),
      'Fiche mise à jour\n'
      'Enregistré sur la tablette · partira au retour du réseau',
    );
  });

  test('une pièce versée porte le nom de sa case', () {
    final after = snapshotOf(
      [agent('a')],
      documents: {
        'a': [document('a', 'DP', syncState: RecordSyncState.pending)],
      },
    );
    expect(
      said(HrFileChange.between(before, after, agentId: 'a')),
      'Pièce ajoutée au dossier : Diplôme\nStockée sur la tablette',
    );
  });

  testWidgets('le retour se tait quand la fiche l a déjà dit, une fois', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    Future<void> back() async {
      HrFileNotice.show(context, HrFileUpdated(agent('a')), online: true);
      await tester.pump();
    }

    HrFileNotice.opening();
    HrFileNotice.said('a');
    await back();
    expect(find.byType(SnackBar), findsNothing);

    // Rouverte, la fiche n'a rien dit : le retour l'annonce.
    HrFileNotice.said('a');
    HrFileNotice.opening();
    await back();
    expect(find.text('Fiche mise à jour'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
