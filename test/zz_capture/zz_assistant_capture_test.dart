import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';
// Banc de captures de l'assistant v2 — HORS COMMIT.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:school_app_flutter/features/enrollment/wizard/domain/assistant_form.dart';

import 'package:school_app_flutter/features/finance/offline/domain/entities/local_finance_entities.dart';

import 'package:flutter/material.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/reenrollment_candidate.dart';
import 'package:school_app_flutter/features/enrollment/offline/domain/entities/reenrollment_search_result.dart';
import 'package:school_app_flutter/features/enrollment/wizard/presentation/cubit/assistant_returning_port.dart';

import '../features/enrollment/wizard/assistant_harness.dart';

ReenrollmentCandidate _rc(
  String id,
  String last,
  String sur,
  String first,
  String m,
  String lvl,
) => ReenrollmentCandidate(
  studentId: id,
  matriculationNumber: m,
  firstName: first,
  lastName: last,
  surname: sur,
  gender: 'MALE',
  dateOfBirth: '2013-02-18',
  previousSchoolLevelId: 'p5',
  previousSchoolLevelName: lvl,
  previousSchoolLevelGroupName: 'Primaire',
  previousSchoolName: 'Complexe scolaire Eteelo',
  outcome: 'PROMOTED',
);

void _cohort(
  AssistantHarness h,
) => when(() => h.repo.searchReenrollmentCohort()).thenAnswer(
  (_) async => Right(
    ReenrollmentSearchResult(
      candidates: [
        _rc('a', 'ILUNGA', 'TSHIALA', 'Patrick', 'GO-25-0676', '5ème primaire'),
        _rc('b', 'ILUNGA', 'KANKU', 'Emmanuel', 'GO-24-0948', '5ème primaire'),
        _rc('c', 'ILUNGA', 'MWANZA', 'Grâce', 'GO-25-0311', '4ème primaire'),
      ],
      localDossiers: const [],
    ),
  ),
);

const out = '/tmp/claude-1000/s/781547731662/scratchpad/asst_caps';

Future<void> _fonts() async {
  Future<void> load(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
    }
    await l.load();
  }

  await load('Inter', [
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/inter/Inter_18pt-$w.ttf',
  ]);
  await load('Lora', [
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/fonts/lora/Lora-$w.ttf',
  ]);
  final mono = Directory('assets/fonts')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.contains('RobotoMono'))
      .map((f) => f.path)
      .toList();
  if (mono.isNotEmpty) await load('Roboto Mono', mono);
  final mi = Directory(
    '${Platform.environment['FLUTTER_ROOT'] ?? '/snap/flutter/common/flutter'}/bin/cache/artifacts/material_fonts',
  );
  if (mi.existsSync()) {
    await load('MaterialIcons', ['${mi.path}/MaterialIcons-Regular.otf']);
  }
}

Future<void> shot(
  WidgetTester t,
  String name,
  Size window, {
  void Function(AssistantHarness h)? act,
  double textScale = 1,
  void Function(AssistantHarness h)? before,
  Future<void> Function(WidgetTester t)? then,
}) async {
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.resetDevicePixelRatio);
  final h = AssistantHarness(tariffs: _tariffs);
  before?.call(h);
  await h.pump(t, window: window, textScale: textScale);
  if (act != null) {
    act(h);
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }
  if (then != null) {
    await then(t);
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
  }
  await t.runAsync(() async {
    final view = t.binding.renderViews.first;
    final layer = view.debugLayer! as OffsetLayer;
    final img = await layer.toImage(Offset.zero & window, pixelRatio: 1);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    File('$out/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
  await h.cubit.close();
}

const _kd = AssistantIdentity(
  lastName: 'KABONGO',
  surname: 'MWAMBA',
  firstName: 'DANIEL',
  dateOfBirth: '2012-01-14',
  birthPlace: 'Kinshasa',
  nationality: 'Congolaise (R.D. Congo)',
  gender: 'MALE',
);
const _prev = AssistantPreviousYear(
  schooling: PreviousSchooling.elsewhere,
  schoolName: 'C.S. La Grâce',
  academicYear: '2025-2026',
  levelGroupId: 'pri',
  levelGroupName: 'Primaire',
  levelId: 'p5',
  levelName: '5ème primaire',
  rate: 74,
  rank: 5,
  validated: true,
);

const _tariffs = [
  LocalFeeTariff(
    id: 't1',
    feeCode: 'REGISTRATION',
    label: 'Frais d’inscription',
    amountInCents: 7500,
    currency: 'USD',
    schoolLevelId: 'p6',
  ),
  LocalFeeTariff(
    id: 't2',
    feeCode: 'TUITION',
    label: 'Minerval (année)',
    amountInCents: 68000,
    currency: 'USD',
    schoolLevelId: 'p6',
  ),
  LocalFeeTariff(
    id: 't3',
    feeCode: 'OPERATING',
    label: 'Frais de fonctionnement',
    amountInCents: 11000,
    currency: 'USD',
    schoolLevelId: 'p6',
  ),
  LocalFeeTariff(
    id: 't4',
    feeCode: 'INSURANCE',
    label: 'Assurance scolaire',
    amountInCents: 2500,
    currency: 'USD',
    schoolLevelId: 'p6',
  ),
  LocalFeeTariff(
    id: 't5',
    feeCode: 'UNIFORM',
    label: 'Tenue scolaire',
    amountInCents: 5500,
    currency: 'USD',
    schoolLevelId: 'p6',
  ),
];
const _p6 = AssistantTarget(
  academicYearId: 'y26',
  levelGroupId: 'pri',
  levelId: 'p6',
  manual: true,
);

void toScreen(AssistantHarness h, int n) {
  h.cubit.updateIdentity(_kd);
  if (n >= 2) h.cubit.updateTarget(_p6);
  for (var i = 0; i < n; i++) {
    h.cubit.next();
  }
}

void main() {
  setUpAll(_fonts);
  testWidgets('s1 vide', (t) => shot(t, 's1_empty', const Size(1280, 1200)));
  testWidgets(
    's1 plein',
    (t) => shot(
      t,
      's1_id',
      const Size(1280, 1200),
      act: (h) => h.cubit.updateIdentity(_kd),
    ),
  );
  testWidgets(
    's1 refus',
    (t) => shot(
      t,
      's1_refused',
      const Size(1280, 800),
      act: (h) => h.cubit.next(),
    ),
  );
  testWidgets(
    's2 vide',
    (t) =>
        shot(t, 's2_empty', const Size(1280, 1000), act: (h) => toScreen(h, 1)),
  );
  testWidgets(
    's2 plein',
    (t) => shot(
      t,
      's2_full',
      const Size(1280, 1300),
      act: (h) {
        toScreen(h, 1);
        h.cubit.updatePreviousYear(_prev);
      },
    ),
  );
  testWidgets(
    's2 chez nous',
    (t) => shot(
      t,
      's2_ours',
      const Size(1280, 1300),
      before: _cohort,
      act: (h) {
        toScreen(h, 1);
        h.cubit.updatePreviousYear(
          const AssistantPreviousYear(schooling: PreviousSchooling.ourSchool),
        );
      },
      then: (t) async {
        await t.enterText(find.byType(EditableText).first, 'ilunga');
      },
    ),
  );
  testWidgets(
    's2 premiere',
    (t) => shot(
      t,
      's2_first',
      const Size(1280, 1000),
      act: (h) {
        toScreen(h, 1);
        h.cubit.updatePreviousYear(
          const AssistantPreviousYear(schooling: PreviousSchooling.firstSchool),
        );
      },
    ),
  );
  testWidgets(
    's3 pieces',
    (t) =>
        shot(t, 's3_docs', const Size(1280, 800), act: (h) => toScreen(h, 2)),
  );
  testWidgets(
    's4 tuteurs',
    (t) =>
        shot(t, 's4_guard', const Size(1280, 800), act: (h) => toScreen(h, 3)),
  );
  testWidgets(
    's5 frais',
    (t) =>
        shot(t, 's5_fees', const Size(1280, 1000), act: (h) => toScreen(h, 4)),
  );
  testWidgets(
    's6 verifier',
    (t) => shot(
      t,
      's6_review',
      const Size(1280, 1000),
      act: (h) => toScreen(h, 5),
    ),
  );
  testWidgets(
    'fin',
    (t) => shot(
      t,
      's9_done',
      const Size(1280, 800),
      act: (h) {
        when(
          () => h.repo.finalizeDraft(enrollmentId: 'e1'),
        ).thenAnswer((_) async => const Right(unit));
        h.cubit.updateIdentity(_kd);
        h.cubit.updateTarget(_p6);
        h.cubit.confirm();
      },
    ),
  );
  testWidgets(
    's1 360',
    (t) => shot(
      t,
      's1_360',
      const Size(360, 1700),
      act: (h) => h.cubit.updateIdentity(_kd),
    ),
  );
  testWidgets(
    's2 360',
    (t) => shot(
      t,
      's2_360',
      const Size(360, 1900),
      act: (h) {
        toScreen(h, 1);
        h.cubit.updatePreviousYear(_prev);
      },
    ),
  );
  testWidgets('s1 740x360', (t) => shot(t, 's1_740', const Size(740, 360)));
  testWidgets(
    's1 800',
    (t) => shot(
      t,
      's1_800',
      const Size(800, 1280),
      act: (h) => h.cubit.updateIdentity(_kd),
    ),
  );
  testWidgets(
    's1 1440',
    (t) => shot(
      t,
      's1_1440',
      const Size(1440, 1100),
      act: (h) => h.cubit.updateIdentity(_kd),
    ),
  );
  testWidgets(
    's1 360 x1.3',
    (t) => shot(
      t,
      's1_360_x13',
      const Size(360, 2000),
      act: (h) => h.cubit.updateIdentity(_kd),
      textScale: 1.3,
    ),
  );
}
