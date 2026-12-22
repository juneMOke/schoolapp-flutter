import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/theme/tokens/app_colors.dart';
import 'package:school_app_flutter/core/widgets/eteelo_select_input.dart';
import 'package:school_app_flutter/core/widgets/eteelo_text_input.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/reenrollment_search_result.dart';
import 'package:school_app_flutter/features/enrollment/presentation/widgets/personal_info/nationality_dropdown_field.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/rules/assistant_preview.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/widgets/steps/assistant_segment_track.dart';
import 'package:school_app_flutter/features/school/domain/entities/school.dart';
import 'package:school_app_flutter/features/school/presentation/cubit/school_identity_cubit.dart';

import '../../assistant_harness.dart';

class _MockSchool extends MockCubit<SchoolIdentityState>
    implements SchoolIdentityCubit {}

/// Recette v2.2 : le genre au clavier et en couleurs ; « Déjà chez nous »
/// précisé à la main, ou simplement retenu.
void main() {
  const identity = AssistantIdentity(lastName: 'KABONGO', surname: 'MWAMBA');

  Color? pill(WidgetTester t, String label) {
    final box = t.widget<Container>(
      find
          .ancestor(of: find.text(label), matching: find.byType(Container))
          .first,
    );
    return (box.decoration as BoxDecoration?)?.color;
  }

  testWidgets('Tab après la nationalité arrive sur le genre', (t) async {
    final h = AssistantHarness();
    addTearDown(h.cubit.close);
    await h.pump(t, window: const Size(1280, 1200));
    h.cubit.updateIdentity(identity);
    await t.pumpAndSettle();

    // Depuis le lieu de naissance : la nationalité, puis le genre — ni la
    // photo, ni l'aperçu à droite, ni un arrêt invisible entre eux.
    await t.tap(
      find.descendant(
        of: find.widgetWithText(EteeloTextInput, 'Lieu de naissance'),
        matching: find.byType(EditableText),
      ),
    );
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    expect(
      find.ancestor(
        of: find.byElementPredicate(
          (e) => e == FocusManager.instance.primaryFocus!.context,
        ),
        matching: find.byType(NationalityDropdownField),
      ),
      findsOneWidget,
    );
    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.space);
    await t.pumpAndSettle();
    expect(h.cubit.state.form.identity.gender, 'MALE');
    expect(pill(t, 'Masculin'), AppColors.bleuArdoise);

    await t.sendKeyEvent(LogicalKeyboardKey.tab);
    await t.pump();
    await t.sendKeyEvent(LogicalKeyboardKey.enter);
    await t.pumpAndSettle();
    expect(h.cubit.state.form.identity.gender, 'FEMALE');
    expect(pill(t, 'Féminin'), AppColors.enrollmentStatsFemale);
  });

  group('« Déjà chez nous »', () {
    Future<AssistantHarness> open(WidgetTester t, {Size? window}) async {
      final school = _MockSchool();
      whenListen(
        school,
        const Stream<SchoolIdentityState>.empty(),
        initialState: const SchoolIdentityState(
          school: School(id: 'x', name: 'COLLEGE LA FONTAINE'),
        ),
      );
      final h = AssistantHarness(school: school);
      addTearDown(h.cubit.close);
      when(() => h.repo.searchReenrollmentCohort()).thenAnswer(
        (_) async => const Right(
          ReenrollmentSearchResult(candidates: [], localDossiers: []),
        ),
      );
      await h.pump(t, window: window ?? const Size(1280, 1600));
      h.cubit.updateIdentity(identity.copyWith(gender: () => 'MALE'));
      h.cubit.next();
      await t.pumpAndSettle();
      await t.tap(find.text('Déjà chez nous'));
      await t.pumpAndSettle();
      return h;
    }

    testWidgets('rien de saisi : ancien élève, année précédente renseignée', (
      t,
    ) async {
      final h = await open(t);
      final p = h.cubit.state.form.previousYear;
      expect(p.schooling, PreviousSchooling.ourSchool);
      expect(p.schoolName, 'COLLEGE LA FONTAINE');
      final preview = AssistantPreview.of(
        form: h.cubit.state.form,
        guardians: const [],
        guardiansValid: true,
      );
      expect(preview.gaps.map((g) => g.name), isNot(contains('previousYear')));
    });

    testWidgets('cycle et classe se choisissent, sans le nom de l’école', (
      t,
    ) async {
      final h = await open(t);
      expect(find.text('Nom de l’école'), findsNothing);
      final labels = t
          .widgetList<EteeloSelectInput<String>>(
            find.byType(EteeloSelectInput<String>),
          )
          .map((s) => s.label);
      expect(labels, containsAll(['Cycle', 'Classe']));
      expect(find.byType(AssistantSegmentTrack<bool>), findsOneWidget);

      // Changer d'avis : notre nom ne devient pas celui d'une autre école.
      await t.tap(find.text('Dans une autre école'));
      await t.pumpAndSettle();
      expect(h.cubit.state.form.previousYear.schoolName, isEmpty);
    });

    testWidgets('tient à 360', (t) async {
      await open(t);
      t.view.physicalSize = const Size(360, 740) * t.view.devicePixelRatio;
      await t.pump();
      expect(find.text('Déjà chez nous'), findsOneWidget);
    });
  });
}
