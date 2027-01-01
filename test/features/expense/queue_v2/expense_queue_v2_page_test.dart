import 'dart:io';
import 'dart:ui' as ui;

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_gesture.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_voucher_image.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_voucher_repository.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_declaration_cancellation.dart';
import 'package:school_app_flutter/features/expense/domain/usecases/expense_write_use_cases.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_snapshot_source.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_writes.dart';
import 'package:school_app_flutter/features/expense/queue_v2/domain/expense_queue_v2_view.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/bloc/expense_queue_v2_cubit.dart';
import 'package:school_app_flutter/features/expense/queue_v2/presentation/pages/expense_queue_v2_page.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

import '../register_v2/expense_v2_harness.dart';
import 'queue_v2_fixtures.dart';

class _Source extends Mock implements ExpenseSnapshotSource {}

class _Writes extends Mock implements ExpenseWrites {}

class _Gesture extends Mock implements ApplyExpenseGestureUseCase {}

class _Connectivity extends Mock implements ConnectivityService {}

class _Vouchers extends Mock implements ExpenseVoucherRepository {}

class _Cancellation extends Mock implements ExpenseDeclarationCancellation {}

const _shots = String.fromEnvironment('CAPTURES');

void main() {
  late _Source source;
  late _Writes writes;
  late _Gesture gesture;
  late _Vouchers vouchers;
  final boundary = GlobalKey();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(queueRequest('x', 1));
    registerFallbackValue(ExpenseGesture.approve);
    await loadExpenseFonts();
  });

  setUp(() {
    source = _Source();
    writes = _Writes();
    gesture = _Gesture();
    when(() => writes.gesture).thenReturn(gesture);
    vouchers = _Vouchers();
    when(() => source.watch(any())).thenReturn(() {});
    when(() => vouchers.voucherOf(any())).thenAnswer(
      (_) async => Right(
        ExpenseVoucherImage(
          bytes: File('assets/app-icon/apple_touch_180.png').readAsBytesSync(),
          contentType: 'image/png',
        ),
      ),
    );
    when(
      () => gesture(
        any(),
        any(),
        note: any(named: 'note'),
        actorName: any(named: 'actorName'),
        advancePayment: any(named: 'advancePayment'),
        payment: any(named: 'payment'),
      ),
    ).thenAnswer((_) async => const Right(unit));
    GetIt.instance
      ..registerSingleton<ExpenseVoucherRepository>(vouchers)
      ..registerSingleton<ExpenseDeclarationCancellation>(_Cancellation());
  });

  tearDown(GetIt.instance.reset);

  Future<ExpenseQueueV2Cubit> pump(
    WidgetTester tester, {
    Size size = const Size(1148, 1400),
    double scale = 1,
    ExpenseQueueTab tab = ExpenseQueueTab.requests,
    Either<Failure, ExpenseRegisterSnapshot>? read,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    when(
      () => source.read(),
    ).thenAnswer((_) async => read ?? Right(queueDemo()));
    final connectivity = _Connectivity();
    when(
      () => connectivity.onStatusChange,
    ).thenAnswer((_) => const Stream.empty());
    final cubit = ExpenseQueueV2Cubit(
      source: source,
      writes: writes,
      memory: ExpenseRegisterMemory()..visaTab = tab == ExpenseQueueTab.visa,
      today: () => queueToday,
    );
    addTearDown(cubit.close);
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundary,
        child: MaterialApp(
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
          home: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider.value(value: cubit),
                BlocProvider(create: (_) => NetworkStatusCubit(connectivity)),
              ],
              child: const TightTextTheme(child: ExpenseQueueV2Screen()),
            ),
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

  List<Object?> sentGestures() => verify(
    () => gesture(
      any(),
      captureAny(),
      note: captureAny(named: 'note'),
      actorName: any(named: 'actorName'),
      advancePayment: any(named: 'advancePayment'),
      payment: any(named: 'payment'),
    ),
  ).captured;

  for (final MapEntry(key: name, value: size) in kExpenseFormats.entries) {
    for (final scale in [1.0, 1.3]) {
      for (final tab in ExpenseQueueTab.values) {
        testWidgets('${tab.name} tient sur $name, texte ×$scale', (
          tester,
        ) async {
          final cubit = await pump(tester, size: size, scale: scale, tab: tab);
          if (tab == ExpenseQueueTab.requests) cubit.toggleEvery();
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('captures', (tester) async {
    final cubit = await pump(tester);
    await shoot(tester, 'val-demandes');
    cubit.toggleSelectedDay(cubit.state.days.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Refuser').first);
    await tester.pumpAndSettle();
    await shoot(tester, 'val-lot');
    cubit
      ..setTab(ExpenseQueueTab.visa)
      ..toggleAllDays();
    await tester.pumpAndSettle();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await tester.pumpAndSettle();
    await shoot(tester, 'val-viser');
    cubit.setVisa(ExpenseVisaList.flagged);
    await tester.pumpAndSettle();
    await shoot(tester, 'val-signalee');
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 1900);
    cubit.setTab(ExpenseQueueTab.requests);
    await tester.pumpAndSettle();
    await shoot(tester, 'val-tel');
    cubit
      ..setTab(ExpenseQueueTab.visa)
      ..setVisa(ExpenseVisaList.toVisa);
    await tester.pumpAndSettle();
    await shoot(tester, 'val-tel-viser');
    expect(tester.takeException(), isNull);
  });

  testWidgets('approuver une ligne', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Approuver').first);
    await tester.pumpAndSettle();
    expect(sentGestures(), [ExpenseGesture.approve, '']);
  });

  testWidgets('refuser un lot exige un motif, puis le recopie', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Sélectionner le jour').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('2 demandes sélectionnées'), findsOneWidget);
    await tester.tap(find.text('Refuser').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmer le refus'));
    await tester.pumpAndSettle();
    expect(
      find.text('Un refus sans motif laisse le demandeur sans issue.'),
      findsOneWidget,
    );
    verifyNever(() => gesture(any(), any(), note: any(named: 'note')));
    await tester.enterText(find.byType(TextField).first, 'Devis manquant');
    await tester.tap(find.text('Confirmer le refus'));
    await tester.pumpAndSettle();
    expect(sentGestures(), [
      ExpenseGesture.refuse,
      'Devis manquant',
      ExpenseGesture.refuse,
      'Devis manquant',
    ]);
  });

  testWidgets('sans photo : pas de visa, et le motif est proposé', (
    tester,
  ) async {
    when(
      () => vouchers.voucherOf(any()),
    ).thenAnswer((_) async => const Right(null));
    await pump(tester, tab: ExpenseQueueTab.visa);
    expect(find.text('Pas de photo du bon'), findsNWidgets(2));
    await tester.tap(find.text('Viser').first);
    await tester.pumpAndSettle();
    verifyNever(() => gesture(any(), any(), note: any(named: 'note')));
    await tester.tap(find.text('Signaler').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Signaler la dépense'));
    await tester.pumpAndSettle();
    expect(sentGestures(), [ExpenseGesture.flag, 'Pas de facture jointe']);
  });

  testWidgets('viser une déclaration dont le bon est affiché', (tester) async {
    await pump(tester, tab: ExpenseQueueTab.visa);
    await tester.tap(find.text('Viser').first);
    await tester.pumpAndSettle();
    expect(sentGestures(), [ExpenseGesture.visa, '']);
  });

  testWidgets('vides et erreur', (tester) async {
    final cubit = await pump(tester, read: Right(queueSnapshot(const [])));
    expect(find.text('La file est vide'), findsOneWidget);
    cubit.setTab(ExpenseQueueTab.visa);
    await tester.pumpAndSettle();
    expect(find.text('Tout est visé'), findsOneWidget);
    await pump(tester, read: const Left(StorageFailure('x')));
    expect(tester.takeException(), isNull);
  });
}
