import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/guardian_info_step_body.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/guardian_link_existing_banner.dart';
import 'package:school_app_flutter/features/student/domain/entities/parent_summary.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../../../../../test_helpers/reference_formats.dart';

void main() {
  const title = 'Informations des tuteurs';
  const buttonLabel = 'Ajouter un tuteur/responsable';

  const parent = ParentSummary(
    id: 'parent-1',
    firstName: 'Jean',
    lastName: 'Dupont',
    surname: 'K',
    identificationNumber: 'ID-123',
    phoneNumber: '+243810000000',
    email: 'jean.dupont@example.com',
    relationshipType: RelationshipType.guardian,
  );

  Widget harness(
    double width, {
    List<ParentSummary> parents = const [],
    String? expandedParentId,
    void Function(String)? onLinkExistingParent,
  }) => MaterialApp(
    locale: const Locale('fr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SizedBox(
        width: width,
        child: GuardianInfoStepBody(
          parentDetails: parents,
          expandedParentId: expandedParentId,
          onItemStateChanged: (_, _) {},
          onItemValueChanged: (_, _) {},
          onAddParent: () {},
          onLinkExistingParent: onLinkExistingParent ?? (_) {},
          onSave: () {},
          showInlineSaveButton: false,
        ),
      ),
    ),
  );

  // Spec Inscriptions v1 §4.8 : les deux gestes vivent au PIED de l'étape,
  // « Rattacher un parent existant » · « Saisir un nouveau tuteur ».
  const linkLabel = 'Rattacher un parent existant';
  const newLabel = 'Saisir un nouveau tuteur';

  testWidgets('Téléphone (<520px) : les deux gestes du pied sont empilés', (
    tester,
  ) async {
    await tester.pumpWidget(harness(360));
    await tester.pumpAndSettle();

    final linkBottom = tester.getBottomLeft(find.text(linkLabel)).dy;
    final newTop = tester.getTopLeft(find.text(newLabel)).dy;
    expect(newTop, greaterThan(linkBottom));
    expect(
      tester.getTopLeft(find.text(linkLabel)).dy,
      greaterThan(tester.getBottomLeft(find.text(title)).dy),
    );
  });

  testWidgets('Large (>=520px) : les deux gestes côte à côte', (tester) async {
    setTestWindow(tester, kDefaultTestWindow);
    await tester.pumpWidget(harness(800));
    await tester.pumpAndSettle();

    final linkCenter = tester.getCenter(find.text(linkLabel));
    final newCenter = tester.getCenter(find.text(newLabel));
    expect((linkCenter.dy - newCenter.dy).abs(), lessThan(1));
    expect(newCenter.dx, greaterThan(linkCenter.dx));
  });

  testWidgets(
    'l\'en-tête ne porte plus d\'action : le pied seul ajoute ou rattache',
    (tester) async {
      var added = 0;
      await tester.pumpWidget(harness(800, parents: const [parent]));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Rechercher un parent'), findsNothing);
      expect(find.text(buttonLabel), findsNothing);
      expect(find.text(newLabel), findsOneWidget);
      expect(added, 0);
    },
  );

  testWidgets(
    'la carte dépliée porte le bandeau de rattachement, qui désigne SA carte',
    (tester) async {
      final linkRequests = <String>[];
      await tester.pumpWidget(
        harness(
          800,
          parents: const [parent],
          expandedParentId: 'parent-1',
          onLinkExistingParent: linkRequests.add,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GuardianLinkExistingBanner), findsOneWidget);
      await tester.tap(find.text('Rechercher une fiche'));
      await tester.pumpAndSettle();

      expect(linkRequests, ['parent-1']);
    },
  );

  testWidgets('carte repliée : pas de bandeau (le corps n\'est pas rendu)', (
    tester,
  ) async {
    await tester.pumpWidget(harness(800, parents: const [parent]));
    await tester.pumpAndSettle();

    expect(find.byType(GuardianLinkExistingBanner), findsNothing);
  });
}
