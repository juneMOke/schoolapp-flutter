import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/features/enrollment/domain/entities/relationship_type.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/local_parent.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/repositories/guardian_probe_repository.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/usecases/probe_guardian_use_case.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_models.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/guardian_info/parent_item_probe.dart';
import 'package:school_app_flutter/features/student/domain/entities/parent_summary.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

/// Sonde jouée en mémoire : un propriétaire par numéro, un homonyme.
class _FakeProbe implements GuardianProbeRepository {
  final Map<String, LocalParent> owners;
  final LocalParent? homonym;

  _FakeProbe({this.owners = const {}, this.homonym});

  @override
  Future<Either<Failure, LocalParent?>> ownerOfPhone(
    String phone, {
    String? excludedParentId,
  }) async => Right(owners[phone]);

  @override
  Future<Either<Failure, LocalParent?>> homonymOf({
    required String lastName,
    required String surname,
    required String firstName,
    String? excludedParentId,
  }) async => Right(homonym);
}

const _owner = LocalParent(
  id: 'owner-1',
  firstName: 'Antoine',
  lastName: 'Mbuyi',
  surname: 'Tshala',
  phoneNumber: '+243995123300',
);

ParentSummary _parent({String? phone, List<String> secondaries = const []}) =>
    ParentSummary(
      id: 'p1',
      firstName: 'Joseph',
      lastName: 'Kabongo',
      surname: 'Mwamba',
      identificationNumber: '',
      phoneNumber: phone,
      email: '',
      relationshipType: RelationshipType.father,
      secondaryPhones: secondaries,
    );

void main() {
  late ParentItemFormState lastState;
  late ParentItemValue lastValue;
  final linked = <LocalParent>[];

  Future<void> pump(
    WidgetTester tester, {
    required ParentSummary parent,
    GuardianProbeRepository? probe,
    List<String> others = const [],
  }) async {
    linked.clear();
    tester.view.physicalSize = const Size(1280, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ParentItem(
              parent: parent,
              isPrimary: true,
              isExpanded: true,
              otherGuardianPhones: others,
              probe: probe == null
                  ? null
                  : ParentItemProbe(ProbeGuardianUseCase(probe)),
              onFormStateChanged: (_, state) => lastState = state,
              onValueChanged: (_, value) => lastValue = value,
              onLinkParentRequested: linked.add,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('« Ajouter un numéro » jusqu\'à trois, pas un de plus', (
    tester,
  ) async {
    await pump(tester, parent: _parent(phone: '+243816939060'));
    expect(find.text('1 sur 3'), findsOneWidget);

    await tester.tap(find.text('Ajouter un numéro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter un numéro'));
    await tester.pumpAndSettle();

    expect(find.text('3 sur 3'), findsOneWidget);
    expect(find.text('Ajouter un numéro'), findsNothing);
  });

  testWidgets('« Rendre principal » échange le principal et le secondaire', (
    tester,
  ) async {
    await pump(
      tester,
      parent: _parent(phone: '+243816939060', secondaries: ['+243991234567']),
    );
    await tester.tap(find.text('Rendre principal'));
    await tester.pumpAndSettle();

    expect(lastValue.phoneNumber, '+243991234567');
    expect(lastValue.secondaryPhones, ['+243816939060']);
    expect(lastState.dirty, isTrue);
  });

  testWidgets('un numéro incomplet est signalé et rend la carte invalide', (
    tester,
  ) async {
    await pump(tester, parent: _parent(phone: '+243816939060'));
    await tester.tap(find.text('Ajouter un numéro'));
    await tester.pumpAndSettle();
    final phoneFields = find.byWidgetPredicate(
      (w) => w is TextField && w.keyboardType == TextInputType.phone,
    );
    expect(phoneFields, findsNWidgets(2));
    await tester.enterText(phoneFields.last, '81693906');
    await tester.pumpAndSettle();

    expect(find.text('Numéro incomplet : 9 chiffres attendus'), findsOneWidget);
    expect(lastState.valid, isFalse);
  });

  testWidgets('R13 : alerte rouge, bloquante ; « Retirer ce numéro » la lève', (
    tester,
  ) async {
    await pump(
      tester,
      parent: _parent(phone: '+243816939060', secondaries: ['+243995123300']),
      probe: _FakeProbe(owners: {'+243995123300': _owner}),
    );

    expect(find.text('Numéro déjà attribué à un autre parent'), findsOneWidget);
    expect(
      find.text(
        'Déjà attribué à Mbuyi Tshala Antoine : ne peut pas être ajouté ici.',
      ),
      findsOneWidget,
    );
    expect(lastState.valid, isFalse);

    await tester.tap(find.text('Retirer ce numéro'));
    await tester.pumpAndSettle();

    expect(find.text('Numéro déjà attribué à un autre parent'), findsNothing);
    expect(lastValue.secondaryPhones, isEmpty);
    expect(lastState.valid, isTrue);
  });

  testWidgets('R13 : « C\'est le même parent » demande le rattachement', (
    tester,
  ) async {
    await pump(
      tester,
      parent: _parent(phone: '+243995123300'),
      probe: _FakeProbe(owners: {'+243995123300': _owner}),
    );
    await tester.tap(find.text('C\'est le même parent : rattacher sa fiche'));
    await tester.pumpAndSettle();
    expect(linked, [_owner]);
  });

  testWidgets('R13 entre deux tuteurs de l\'élève : bloquant', (tester) async {
    await pump(
      tester,
      parent: _parent(phone: '+243816939060'),
      others: const ['0816939060'],
    );
    expect(
      find.text('Déjà saisi sur un autre tuteur de cet élève.'),
      findsOneWidget,
    );
    expect(lastState.valid, isFalse);
  });

  testWidgets('R15 : alerte ambre, non bloquante, qu\'on écarte', (
    tester,
  ) async {
    await pump(
      tester,
      parent: _parent(phone: '+243816939060'),
      probe: _FakeProbe(homonym: _owner),
    );
    expect(find.text('Un parent du même nom existe déjà'), findsOneWidget);
    expect(lastState.valid, isTrue);

    await tester.tap(find.text('Ce n\'est pas la même personne'));
    await tester.pumpAndSettle();
    expect(find.text('Un parent du même nom existe déjà'), findsNothing);
  });
}
