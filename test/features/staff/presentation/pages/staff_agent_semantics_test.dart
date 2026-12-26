import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/constants/app_dimensions.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_dossier_snapshot.dart';

import 'package:school_app_flutter/core/components/controls/eteelo_activatable.dart';
import 'package:school_app_flutter/core/widgets/eteelo_date_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';

import '../../staff_builders.dart';
import 'staff_agent_harness.dart';
import 'staff_agent_page_test.dart' show contract, fullAgent;

/// Ce qu'un lecteur d'écran dit de la page, dans quel ordre, et la taille de
/// ce qui se touche.
void main() {
  final getIt = GetIt.instance;
  late StaffAgentHarness h;

  setUpAll(() async {
    StaffAgentHarness.registerFallbacks();
    await StaffAgentHarness.loadFonts();
  });
  setUp(() {
    (h = StaffAgentHarness()).register(getIt);
    when(
      () => h.loadContracts('m-1'),
    ).thenAnswer((_) async => const Right([contract]));
    when(() => h.load(any())).thenAnswer((_) async => Right(fullAgent()));
    when(() => h.loadDossier(any())).thenAnswer(
      (_) async => const Right(
        StaffDossierSnapshot(types: documentTypes, documents: []),
      ),
    );
  });
  tearDown(() async => getIt.reset());

  /// Les nœuds lus, dans l'ordre du lecteur d'écran.
  List<SemanticsNode> nodes(WidgetTester tester) =>
      tester.semantics.simulatedAccessibilityTraversal().toList();

  List<String> spoken(WidgetTester tester) => [
    for (final node in nodes(tester))
      [
        node.label,
        node.value,
        node.hint,
      ].where((t) => t.isNotEmpty).join(' | ').replaceAll('\n', ' '),
  ];

  /// Les textes [wanted] se lisent tous, dans cet ordre, chacun dans son
  /// propre nœud.
  void expectOrder(List<String> said, List<String> wanted) {
    var from = 0;
    for (final text in wanted) {
      final at = said.indexWhere((s) => s.contains(text), from);
      expect(at, isNot(-1), reason: '« $text » attendu dans $said');
      from = at + 1;
    }
  }

  testWidgets('création : étapes, titre, champs, puis pied', (tester) async {
    final handle = tester.ensureSemantics();
    await h.pump(tester);
    expectOrder(spoken(tester), [
      'Retour',
      'Nouvel agent',
      'Étape 1, Identité & contacts',
      'Étape 4, Diplômes & pièces',
      'Qui est l’agent',
      'Identification',
      'Nom, obligatoire',
      'Post-nom, obligatoire',
      'Prénom, obligatoire',
      'Masculin',
      'Féminin',
      'Date de naissance',
      'Téléphone, obligatoire',
      'E-mail',
      'Annuler',
      'Brouillon',
      'Continuer',
    ]);
    handle.dispose();
  });

  testWidgets('chaque refus se lit avec son champ, le compte est annoncé', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await h.pump(tester);
    await tester.tap(find.text('Continuer'));
    await StaffAgentHarness.settle(tester);

    final said = spoken(tester);
    for (final field in ['Nom,', 'Post-nom,', 'Prénom,', 'Téléphone,']) {
      expect(
        said.where((s) => s.startsWith(field)).single,
        contains('Champ requis'),
      );
    }
    expect(
      tester.getSemantics(find.text('5 champs à compléter')),
      isSemantics(isLiveRegion: true),
    );
    handle.dispose();
  });

  testWidgets('listes et dates : leur refus se lit aussi', (tester) async {
    final handle = tester.ensureSemantics();
    when(() => h.load(any())).thenAnswer((_) async => Right(member('m-1')));
    await h.pump(tester, member: member('m-1'));
    await tester.tap(find.text('Modifier le profil'));
    await StaffAgentHarness.settle(tester);
    await StaffAgentHarness.openStep(tester, 'Adresse');
    await tester.enterText(find.byType(EditableText).first, 'Av. de la Paix');
    await tester.tap(find.text('Enregistrer'));
    await StaffAgentHarness.settle(tester);
    // Le premier refus est venu à l'œil : les onglets sont plus haut.
    await tester.ensureVisible(find.text('Adresse').first);
    await StaffAgentHarness.openStep(tester, 'Adresse');

    final said = spoken(tester);
    for (final field in ['District', 'Commune', 'Quartier']) {
      expect(
        said.where((s) => s.startsWith('$field,')).single,
        contains('Champ requis'),
      );
    }
    handle.dispose();
  });

  testWidgets('changer de section est annoncé', (tester) async {
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
      SystemChannels.accessibility,
      (message) async {
        final data = (message! as Map)['data'] as Map?;
        if (data?['message'] case final String text) said.add(text);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<Object?>(
            SystemChannels.accessibility,
            null,
          ),
    );
    await h.pump(tester, member: fullAgent(), reduceMotion: true);
    await StaffAgentHarness.openStep(tester, 'Poste & contrat');
    expect(said.single, contains('Poste & contrat'));
  });

  testWidgets('le statut du contrat se lit en boutons radio', (tester) async {
    final handle = tester.ensureSemantics();
    await h.pump(tester, member: fullAgent());
    await tester.tap(find.text('Modifier le profil'));
    await StaffAgentHarness.settle(tester);
    await StaffAgentHarness.openStep(tester, 'Poste & contrat');
    final cards = nodes(tester).where(
      (n) => const [
        'Permanent.',
        'Vacataire / Prestataire.',
        'Conventionné.',
      ].any(n.label.startsWith),
    );
    expect(cards, hasLength(3));
    for (final card in cards) {
      expect(
        card,
        isSemantics(
          isInMutuallyExclusiveGroup: true,
          hasCheckedState: true,
          isChecked: card.label.startsWith('Permanent.'),
        ),
      );
    }
    handle.dispose();
  });

  // Les champs du socle (texte, liste, date) font 46 dp dans toute l'app :
  // ils ne se jugent pas ici.
  final targets = find.byWidgetPredicate(
    (w) => w is ButtonStyleButton || w is IconButton || w is EteeloActivatable,
  );
  final fields = find.byWidgetPredicate(
    (w) => w is EteeloDateInput || w is EteeloSelectInput<String>,
  );

  for (final (platform, size, scale) in [
    (TargetPlatform.android, const Size(360, 740), 1.0),
    (TargetPlatform.android, const Size(360, 740), 1.3),
    // Un poste resserre ses boutons : la règle y tient aussi.
    (TargetPlatform.linux, const Size(1440, 900), 1.0),
    (TargetPlatform.windows, const Size(1440, 900), 1.0),
  ]) {
    testWidgets('${platform.name} ×$scale : aucun geste sous 48 dp', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      await h.pump(tester, member: fullAgent(), size: size, textScale: scale);
      var seen = 0;
      final small = <String>{};
      void check() {
        final inFields = find
            .descendant(of: fields, matching: targets)
            .evaluate()
            .toSet();
        for (final target in targets.evaluate()) {
          if (inFields.contains(target)) continue;
          final box = target.size!;
          seen++;
          if (box.shortestSide < AppDimensions.minTouchTarget) {
            small.add('${target.widget.runtimeType} $box');
          }
        }
      }

      Future<void> visit() async {
        for (final section in const [
          'Adresse',
          'Poste & contrat',
          'Diplômes & pièces',
          'Identité & contacts',
        ]) {
          final tab = find.text(section).first;
          await tester.ensureVisible(tab);
          await tester.pump();
          await StaffAgentHarness.openStep(tester, section);
          check();
        }
      }

      await visit();
      await tester.tap(find.text('Modifier le profil'));
      await StaffAgentHarness.settle(tester);
      await visit();
      final save = find.ancestor(
        of: find.text('Enregistrer'),
        matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
      );
      // La maquette dessine le bouton lui-même à 48, pas sa seule zone.
      expect(
        tester
            .getSize(
              find.descendant(of: save, matching: find.byType(Material)).first,
            )
            .height,
        AppDimensions.minTouchTarget,
      );

      // La fenêtre de sortie d'une création suit la même règle.
      await tester.pumpWidget(const SizedBox());
      await h.pump(tester, size: size, textScale: scale);
      await tester.enterText(find.byType(EditableText).first, 'Mbuyi');
      await tester.tap(find.byTooltip('Retour'));
      await StaffAgentHarness.settle(tester);
      expect(find.text('Quitter la création ?'), findsOneWidget);
      check();

      debugDefaultTargetPlatformOverride = null;
      expect(seen, greaterThan(40));
      expect(small, isEmpty);
    });
  }
}
