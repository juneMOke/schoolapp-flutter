import 'package:school_app_flutter/core/offline/record_sync_state.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salary_signature_sheet.dart';
import 'package:school_app_flutter/core/di/injection.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_read_use_cases.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/id_generator.dart';
import 'package:school_app_flutter/core/offline/resource_sync_signals.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/domain/salaries_question.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/bloc/salaries_cubit.dart';
import 'package:school_app_flutter/features/expense/salaries_v2/presentation/pages/salaries_page.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_drafts.dart';
import 'package:school_app_flutter/features/payroll/domain/entities/payroll_snapshot.dart';
import 'package:school_app_flutter/features/payroll/domain/repositories/payroll_repository.dart';
import 'package:school_app_flutter/features/payroll/domain/usecases/payroll_money_use_cases.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';
import 'package:uuid/uuid.dart';

import '../register_v2/expense_v2_harness.dart';
import 'salaries_fixtures.dart';

class _Repository extends Mock implements PayrollRepository {}

class _Load extends Mock implements LoadPayrollUseCase {}

class _Signals extends Mock implements ResourceSyncSignals {}

class _Sheets extends Mock implements SalarySignatureSheetSource {}

class _Draft extends Fake implements PayrollDisbursementDraft {}

const _shots = String.fromEnvironment('CAPTURES');

class _Connectivity extends Mock implements ConnectivityService {}

void main() {
  late _Repository repository;
  late _Load load;
  late PayrollSnapshot snapshot;
  late _Sheets sheets;
  final boundary = GlobalKey();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(_Draft());
    registerFallbackValue(SalarySheetAmount.decided);
    await loadExpenseFonts();
  });

  setUp(() {
    snapshot = salariesDemo();
    repository = _Repository();
    sheets = _Sheets();
    load = _Load();
    when(() => load()).thenAnswer((_) async => Right(snapshot));
    when(
      () => repository.disburse(any()),
    ).thenAnswer((_) async => const Right(unit));
  });

  Future<SalariesCubit> pump(
    WidgetTester tester, {
    Size size = const Size(1148, 1400),
    double scale = 1,
    bool online = true,
    SalariesTab tab = SalariesTab.orders,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    final connectivity = _Connectivity();
    when(
      () => connectivity.onStatusChange,
    ).thenAnswer((_) => const Stream.empty());
    when(connectivity.isOnline).thenAnswer((_) async => online);
    final signals = _Signals();
    when(() => signals.watch(any())).thenReturn(() {});
    when(signals.pull).thenAnswer((_) async {});
    final cubit = SalariesCubit(
      load: load,
      disburse: DisbursePayrollUseCase(repository),
      signals: signals,
      memory: ExpenseRegisterMemory()..salaries = SalariesQuestion(tab: tab),
      ids: const IdGenerator(Uuid()),
      now: () => salariesToday,
    );
    await getIt.reset();
    addTearDown(getIt.reset);
    getIt
      ..registerSingleton<SalarySignatureSheetSource>(sheets)
      ..registerFactory<SalariesCubit>(() => cubit)
      ..registerFactory<NetworkStatusCubit>(
        () => NetworkStatusCubit(connectivity),
      );
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MaterialApp(
          // Un montage neuf : aucune fenêtre ne reste de la capture d'avant.
          key: UniqueKey(),
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: true,
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: const Scaffold(
            // La vraie page : ce qu'elle fournit est éprouvé aussi.
            body: SalariesPage(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  Future<void> shoot(WidgetTester tester, String name) async {
    if (_shots.isEmpty) return;
    final render =
        boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await render.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('$_shots/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
    });
  }

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// L'ordre d'août, le premier qu'on peut décaisser.
  Future<void> openAugust(WidgetTester tester) =>
      tapOn(tester, find.text('Décaisser').first);

  List<PayrollDisbursementDraft> sent() => verify(
    () => repository.disburse(captureAny()),
  ).captured.cast<PayrollDisbursementDraft>();

  for (final MapEntry(key: name, value: size) in kExpenseFormats.entries) {
    for (final scale in [1.0, 1.3]) {
      for (final tab in SalariesTab.values) {
        testWidgets('${tab.name} tient sur $name, texte ×$scale', (
          tester,
        ) async {
          await pump(tester, size: size, scale: scale, tab: tab);
          expect(tester.takeException(), isNull);
        });
      }
      testWidgets('les fenêtres tiennent sur $name, texte ×$scale', (
        tester,
      ) async {
        await pump(tester, size: size, scale: scale);
        await openAugust(tester);
        expect(tester.takeException(), isNull);
        await tapOn(tester, find.textContaining('Mobile money · 2'));
        expect(tester.takeException(), isNull);
        await tapOn(tester, find.text('Verser').first);
        expect(tester.takeException(), isNull);
      });
    }
  }

  group('feuille d’émargement', () {
    Finder print() => find.text('Imprimer la feuille');

    testWidgets('s’imprime avant de verser, sur la part décidée', (
      tester,
    ) async {
      when(
        () => sheets.sheet(any(), any()),
      ).thenThrow(const FormatException('x'));
      await pump(tester);
      await openAugust(tester);
      expect(find.textContaining('2 agents à payer en espèces'), findsOne);
      await tapOn(tester, print());
      verify(
        () => sheets.sheet('2026-08', SalarySheetAmount.decided),
      ).called(1);
      expect(find.textContaining('n\'a pas pu être préparée'), findsOne);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('fermée hors ligne', (tester) async {
      await pump(tester, online: false);
      await openAugust(tester);
      expect(find.textContaining('Hors ligne : la feuille'), findsOne);
      await tapOn(tester, print());
      verifyNever(() => sheets.sheet(any(), any()));
    });

    testWidgets('fermée tant qu’un versement du mois attend', (tester) async {
      snapshot = salariesDemo(
        more: [
          paid('m-3', '2026-08', 100, id: 'x', sync: RecordSyncState.pending),
        ],
      );
      await pump(tester);
      await openAugust(tester);
      expect(find.textContaining('attend d\'être envoyé'), findsOne);
      await tapOn(tester, print());
      verifyNever(() => sheets.sheet(any(), any()));
    });
  });

  testWidgets('captures', (tester) async {
    await pump(tester);
    await shoot(tester, 'sal-ordres');
    await openAugust(tester);
    await shoot(tester, 'sal-ordre');
    await tapOn(tester, find.textContaining('Mobile money · 2'));
    await shoot(tester, 'sal-lot');
    await tapOn(tester, find.text('Verser').first);
    await shoot(tester, 'sal-reglement');
    await pump(tester, tab: SalariesTab.flows);
    await shoot(tester, 'sal-journal');
    await pump(tester, tab: SalariesTab.advances, size: const Size(1148, 1700));
    await shoot(tester, 'sal-avances');
    await pump(tester, size: const Size(360, 1900));
    await shoot(tester, 'sal-tel');
    await openAugust(tester);
    await shoot(tester, 'sal-tel-ordre');
    await pump(tester, size: const Size(360, 1900), tab: SalariesTab.flows);
    await shoot(tester, 'sal-tel-journal');
  });

  testWidgets('verser en espèces exige l’émargement, puis tamponne', (
    tester,
  ) async {
    await pump(tester);
    await openAugust(tester);
    // m-2, en espèces, doit le plus en dollars.
    final row = find.ancestor(
      of: find.text('Ngoyi Marthe'),
      matching: find.byType(InkWell),
    );
    await tapOn(
      tester,
      find.descendant(of: row.first, matching: find.text('Verser')),
    );
    await tapOn(tester, find.textContaining('Enregistrer'));
    verifyNever(() => repository.disburse(any()));
    await tapOn(tester, find.byType(Checkbox));
    await tester.ensureVisible(find.textContaining('Enregistrer'));
    await tester.tap(find.textContaining('Enregistrer'));
    await tester.pump();
    await tester.pump();
    expect(find.textContaining('Versé ·'), findsOneWidget);
    // Le tampon tient par un minuteur, qu'aucune image n'annonce.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    // La fenêtre du règlement s'est refermée, l'ordre est resté.
    expect(find.text('Nouveau versement'), findsNothing);
    expect(find.text('Ordre de paiement des salaires'), findsOneWidget);
    // La part décidée du mois, moins ce qu'il a déjà reçu.
    expect(sent().single.amount.amountInCents, 28680 - 10000);
  });

  testWidgets('hors ligne, la page le dit et reste utilisable', (tester) async {
    await pump(tester, online: false);
    expect(find.textContaining('Hors ligne'), findsOneWidget);
  });

  testWidgets('un refus se lit dans la fenêtre, la saisie reste', (
    tester,
  ) async {
    when(
      () => repository.disburse(any()),
    ).thenAnswer((_) async => const Left(StorageFailure()));
    await pump(tester);
    await openAugust(tester);
    final row = find.ancestor(
      of: find.text('Ngoyi Marthe'),
      matching: find.byType(InkWell),
    );
    await tapOn(
      tester,
      find.descendant(of: row.first, matching: find.text('Verser')),
    );
    await tapOn(tester, find.byType(Checkbox));
    await tapOn(tester, find.textContaining('Enregistrer'));
    expect(find.textContaining('n\'a pas été enregistré'), findsOneWidget);
    expect(find.text('Nouveau versement'), findsOneWidget);
  });

  testWidgets('un lot : référence exigée, puis un versement par agent', (
    tester,
  ) async {
    await pump(tester);
    await openAugust(tester);
    await tapOn(tester, find.textContaining('Virement · 1'));
    await tapOn(tester, find.text('Verser le lot'));
    verifyNever(() => repository.disburse(any()));
    final field = find.descendant(
      of: find
          .ancestor(
            of: find.textContaining('Référence du virement groupé'),
            matching: find.byType(Column),
          )
          .first,
      matching: find.byType(EditableText),
    );
    await tester.enterText(field.first, 'VIR-2608-01');
    await tester.pumpAndSettle();
    await tapOn(tester, find.text('Verser le lot'));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    final draft = sent().single;
    expect(draft.staffMemberId, 'm-3');
    expect(draft.reference, 'VIR-2608-01');
    expect(draft.batchId, isNotNull);
  });

  testWidgets('la tuile Espèces règle le journal sur ce mode', (tester) async {
    final cubit = await pump(tester, tab: SalariesTab.flows);
    await tapOn(tester, find.text('Espèces').first);
    expect(cubit.state.question.mode?.name, 'cash');
    expect(cubit.state.flows, hasLength(2));
  });

  testWidgets('sans livre de paie, l’écran dit d’où naît un ordre', (
    tester,
  ) async {
    snapshot = PayrollSnapshot.empty;
    await pump(tester);
    expect(find.text('Aucun ordre de paiement'), findsOneWidget);
  });

  testWidgets('la lecture échoue : une erreur, et réessayer', (tester) async {
    when(() => load()).thenAnswer((_) async => const Left(StorageFailure()));
    await pump(tester);
    expect(find.text('Réessayer'), findsOneWidget);
  });
}
