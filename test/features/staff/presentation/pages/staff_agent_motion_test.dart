import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/capture/camera/camera_viewfinder_gateway.dart';
import 'package:school_app_flutter/core/constants/app_colors.dart';
import 'package:school_app_flutter/core/theme/app_motion.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_contract_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_creation_draft.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_dossier_snapshot.dart';
import 'package:school_app_flutter/features/staff/domain/entities/staff_enums.dart';
import 'package:school_app_flutter/features/staff/presentation/helpers/staff_step_style.dart';
import 'package:school_app_flutter/features/staff/presentation/pages/staff_scan_page.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_section_backdrop.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_section_title.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/agent/staff_stepper.dart';
import 'package:school_app_flutter/features/staff/presentation/widgets/contract/staff_contract_fields.dart';

import '../../../student_photo/student_photo_fakes.dart';
import '../../staff_builders.dart';
import 'staff_agent_harness.dart';
import 'staff_agent_page_test.dart' show contract, fullAgent;

/// Le mouvement de la page (spec Page agent §6.2, M2 à M6), et son absence en
/// mouvement réduit.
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

  /// L'opacité posée par le bloc qui monte autour de [finder].
  double opacityOf(WidgetTester tester, Finder finder) => tester
      .widgetList<Opacity>(
        find.ancestor(of: finder, matching: find.byType(Opacity)),
      )
      .fold(1, (value, widget) => value * widget.opacity);

  final title = find.byType(StaffSectionTitle);

  Color veil(int step) => StaffStepStyle.of(step).soft.withValues(alpha: 0.5);

  Color tint(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(StaffSectionBackdrop),
        matching: find.byType(DecoratedBox),
      ),
    );
    return ((box.decoration as BoxDecoration).gradient! as RadialGradient)
        .colors
        .first;
  }

  Future<void> tapSection(WidgetTester tester, String name) async {
    await tester.tap(find.text(name).first);
    await tester.pump();
  }

  testWidgets('M2 : la section monte, le fond change de teinte', (
    tester,
  ) async {
    await h.pump(tester, member: fullAgent());
    expect(opacityOf(tester, title), 1);
    final rest = tester.getTopLeft(title).dy;

    await tapSection(tester, 'Poste & contrat');
    expect(opacityOf(tester, title), 0);
    expect(tester.getTopLeft(title).dy, greaterThan(rest));
    await tester.pump(AppMotion.slideIn ~/ 2);
    expect(tint(tester), isNot(veil(0)));
    expect(tint(tester), isNot(veil(2)));

    await tester.pump(AppMotion.slideIn);
    expect(opacityOf(tester, title), 1);
    expect(tester.getTopLeft(title).dy, rest);
    expect(tint(tester), veil(2));
  });

  testWidgets('mouvement réduit : la section et le fond sont en place', (
    tester,
  ) async {
    await h.pump(tester, member: fullAgent(), reduceMotion: true);
    final rest = tester.getTopLeft(title).dy;

    await tapSection(tester, 'Poste & contrat');
    await tester.pump(const Duration(milliseconds: 1));

    expect(opacityOf(tester, title), 1);
    expect(tester.getTopLeft(title).dy, rest);
    expect(tint(tester), veil(2));
  });

  Future<void> pumpAtJob(WidgetTester tester, {bool reduce = false}) async {
    when(() => h.loadDraft()).thenAnswer(
      (_) async => Right(
        StaffCreationDraft(
          member: completeDraft(),
          step: 2,
          contract: const StaffContractDraft(
            kind: StaffContractKind.permanent,
            effectiveFrom: '2023-09-15',
            amount: '320',
          ),
        ),
      ),
    );
    await h.pump(tester, reduceMotion: reduce);
  }

  final checks = find.descendant(
    of: find.byType(StaffStepper),
    matching: find.byIcon(Icons.check),
  );

  testWidgets('M3 : l étape passée devient une coche verte, le trait suit', (
    tester,
  ) async {
    await pumpAtJob(tester);
    expect(checks, findsNWidgets(2));

    await tester.tap(find.text('Continuer'));
    await tester.pump();
    await tester.pump();
    expect(checks, findsNWidgets(3));
    expect(opacityOf(tester, checks.at(2)), lessThan(1));

    await tester.pump(AppMotion.stepSlide);
    expect(opacityOf(tester, checks.at(2)), 1);
    final links = tester.widgetList<ColoredBox>(
      find.descendant(
        of: find.byType(StaffStepper),
        matching: find.byType(ColoredBox),
      ),
    );
    expect(links.map((l) => l.color), everyElement(AppColors.vertSavane));
  });

  testWidgets('M4 : changer de statut fait monter sa rémunération', (
    tester,
  ) async {
    await pumpAtJob(tester);
    final pay = find.byType(StaffContractPayFields);
    expect(opacityOf(tester, pay), 1);

    final card = find.text('Conventionné').last;
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await tester.pump();
    expect(opacityOf(tester, pay), 0);
    await tester.pump(AppMotion.stepSlide);
    expect(opacityOf(tester, pay), 1);
  });

  testWidgets('M4 en mouvement réduit : la rémunération est en place', (
    tester,
  ) async {
    await pumpAtJob(tester, reduce: true);
    final card = find.text('Conventionné').last;
    await tester.ensureVisible(card);
    await tester.pump();
    await tester.tap(card);
    await tester.pump();
    expect(opacityOf(tester, find.byType(StaffContractPayFields)), 1);
  });

  for (final reduce in [false, true]) {
    testWidgets('M5 : la caméra s ouvre en fondu (réduit : $reduce)', (
      tester,
    ) async {
      getIt.registerSingleton<CameraViewfinderGateway>(
        FakeCameras([const CameraLens(name: 'a', facing: CameraFacing.back)]),
      );
      await h.pump(tester, member: fullAgent(), reduceMotion: reduce);
      await StaffAgentHarness.openStep(tester, 'Diplômes & pièces');
      final scan = find.text('Numériser').first;
      await tester.ensureVisible(scan);
      await tester.pump();
      await tester.tap(scan);
      await tester.pump();
      await tester.pump(AppMotion.windowVeil ~/ 2);
      final fade = tester.widget<FadeTransition>(
        find
            .ancestor(
              of: find.byType(StaffScanPage),
              matching: find.byType(FadeTransition),
            )
            .first,
      );
      expect(fade.opacity.value, reduce ? 1 : closeTo(0.5, 0.05));
      await tester.pump(const Duration(seconds: 1));
    });
  }

  testWidgets('M6 : enregistrer ramène à la consultation, qui monte', (
    tester,
  ) async {
    await h.pump(tester, member: fullAgent());
    await tester.tap(find.text('Modifier le profil'));
    await StaffAgentHarness.settle(tester);

    await tester.tap(find.text('Enregistrer'));
    for (var i = 0; i < 20 && find.text('Fermer').evaluate().isEmpty; i++) {
      await tester.pump();
    }
    expect(find.text('Fermer'), findsOneWidget);
    expect(opacityOf(tester, title), 0);
    await tester.pump(AppMotion.stepSlide);
    expect(opacityOf(tester, title), 1);
  });
}
