import 'dart:io';
import 'dart:ui' as ui;

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/error/failures.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/core/theme/app_theme.dart';
import 'package:school_app_flutter/core/theme/tight_text_theme.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_snapshot_source.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_writes.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_filter.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/bloc/expense_register_v2_cubit.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/pages/expense_register_v2_page.dart';
import 'package:school_app_flutter/l10n/app_localizations.dart';

class _Source extends Mock implements ExpenseSnapshotSource {}

class _Writes extends Mock implements ExpenseWrites {}

class _Connectivity extends Mock implements ConnectivityService {}

/// Dossier où déposer les captures ; vide : aucune.
const _shots = String.fromEnvironment('CAPTURES');

const _achats = ExpenseFamily(
  code: 'PURCHASES',
  label: 'Achats et consommables',
  shortLabel: 'Achats',
  accounts: '60',
);
const _off = ExpenseFamily(
  code: 'OFF_EXPENSE',
  label: 'Hors dépenses',
  shortLabel: 'Hors dépenses',
  sortOrder: 4,
);

ExpenseType _type(
  String id,
  String label,
  String icon,
  String color,
  String soft, {
  String code = 'X',
  ExpenseFamily family = _achats,
}) => ExpenseType(
  id: id,
  code: code,
  label: label,
  shortLabel: label,
  icon: icon,
  colorHex: color,
  softColorHex: soft,
  defaultCurrency: 'CDF',
  sortOrder: 0,
  active: true,
  family: family,
);

final _types = [
  _type('elec', 'Électricité', 'power', '#1B4D6B', '#EBF2F7'),
  _type('four', 'Fournitures', 'book-marked', '#1B4D6B', '#E3E9ED'),
  _type(
    'adv',
    'Avances',
    'wallet',
    '#A66A00',
    '#FBF1DF',
    code: 'STAFF_ADVANCE',
    family: _off,
  ),
];

int _n = 0;

Expense _e(
  String title,
  int day,
  ExpenseStatus status, {
  String type = 'elec',
  int cents = 27000000,
  String currency = 'CDF',
  ExpenseMode mode = ExpenseMode.authorization,
  ExpenseVisaStatus? visa,
}) {
  _n++;
  final date = DateTime(2026, 9, day);
  return Expense(
    id: 'e$_n',
    number: 'DEP-${9100 + _n}',
    slipNumber: 'BS-2026-0${280 + _n}',
    typeId: type,
    title: title,
    amountInCents: cents,
    currency: currency,
    status: status,
    expenseDate: date,
    paidOn: status == ExpenseStatus.paid ? date : null,
    decidedAt: status == ExpenseStatus.approved ? date : null,
    submittedAt: date,
    supplier: 'SNEL',
    recordedByName: 'Ilunga Céline',
    recordedById: 'u1',
    reminderCount: status == ExpenseStatus.pending ? 1 : 0,
    clientUpdatedAt: date,
    mode: mode,
    visaStatus: visa,
  );
}

ExpenseRegisterSnapshot _demo() {
  _n = 0;
  return ExpenseRegisterSnapshot(
    types: _types,
    yearStart: DateTime(2026, 9, 3),
    expenses: [
      _e(
        'Prêt au personnel · 3 mois — Kiala Mvuemba Hervé',
        25,
        ExpenseStatus.approved,
        type: 'adv',
        cents: 18000,
        currency: 'USD',
      ),
      _e('Facture SNEL octobre', 25, ExpenseStatus.approved),
      _e(
        'Cahiers et craies — 2e trimestre',
        25,
        ExpenseStatus.pending,
        type: 'four',
        cents: 7750,
        currency: 'USD',
      ),
      _e(
        'Taxi pour le dépôt des dossiers',
        25,
        ExpenseStatus.paid,
        mode: ExpenseMode.declaration,
        visa: ExpenseVisaStatus.pending,
      ),
      _e('Réparation du groupe', 24, ExpenseStatus.refused),
      for (var d = 1; d <= 23; d++)
        _e(
          'Achat du $d',
          d,
          d.isEven ? ExpenseStatus.paid : ExpenseStatus.pending,
        ),
    ],
  );
}

Future<void> _loadFonts() async {
  Future<void> font(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final path in paths) {
      loader.addFont(
        File(path).readAsBytes().then((b) => ByteData.sublistView(b)),
      );
    }
    await loader.load();
  }

  await font('Inter', [
    'assets/fonts/inter/Inter_18pt-Regular.ttf',
    'assets/fonts/inter/Inter_18pt-Medium.ttf',
    'assets/fonts/inter/Inter_18pt-SemiBold.ttf',
    'assets/fonts/inter/Inter_18pt-Bold.ttf',
  ]);
  await font('Lora', ['assets/fonts/lora/Lora-SemiBold.ttf']);
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root != null) {
    await font('MaterialIcons', [
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
  }
}

void main() {
  late _Source source;
  late ExpenseRegisterMemory memory;
  final boundary = GlobalKey();

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  setUp(() {
    source = _Source();
    memory = ExpenseRegisterMemory();
    when(() => source.watch(any())).thenReturn(() {});
  });

  Future<ExpenseRegisterV2Cubit> pump(
    WidgetTester tester, {
    Size size = const Size(1280, 1400),
    double scale = 1,
    Either<Failure, ExpenseRegisterSnapshot>? read,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    when(() => source.read()).thenAnswer((_) async => read ?? Right(_demo()));
    final connectivity = _Connectivity();
    when(
      () => connectivity.onStatusChange,
    ).thenAnswer((_) => const Stream.empty());
    final cubit = ExpenseRegisterV2Cubit(
      source: source,
      memory: memory,
      writes: _Writes(),
      today: () => DateTime(2026, 9, 25),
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
              child: const TightTextTheme(child: ExpenseRegisterV2View()),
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

  const formats = {
    'telephone': Size(360, 740),
    'telephone-paysage': Size(740, 360),
    'tablette7': Size(600, 960),
    'tablette7-paysage': Size(960, 600),
    'tablette10': Size(800, 1280),
    'tablette10-paysage': Size(1148, 800),
    'poste': Size(1440, 900),
    'grand-poste': Size(1920, 1080),
  };
  for (final MapEntry(key: name, value: size) in formats.entries) {
    for (final scale in [1.0, 1.3]) {
      testWidgets('tient sur $name, texte ×$scale', (tester) async {
        final cubit = await pump(tester, size: size, scale: scale);
        cubit.toggleDay(cubit.state.days.first);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await shoot(tester, '$name-$scale');
      });
    }
  }

  testWidgets('capture page entière', (tester) async {
    final cubit = await pump(tester, size: const Size(1148, 1700));
    cubit.toggleDay(cubit.state.days.first);
    await tester.pumpAndSettle();
    await shoot(tester, 'entier-1148');
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(328, 2600);
    await tester.pumpAndSettle();
    await shoot(tester, 'entier-328');
    expect(tester.takeException(), isNull);
  });

  testWidgets('une tuile filtre, la même la relâche', (tester) async {
    final cubit = await pump(tester);
    await tester.tap(find.text('Approuvé, à payer'));
    await tester.pumpAndSettle();
    expect(cubit.state.filter.status, ExpenseStatus.approved);
    expect(cubit.state.view.count, 2);
    await tester.tap(find.text('Approuvé, à payer'));
    await tester.pumpAndSettle();
    expect(cubit.state.filter, ExpenseRegisterFilter.none);
  });

  testWidgets('chercher déplie les jours ; rien ne passe : réinitialiser', (
    tester,
  ) async {
    final cubit = await pump(tester);
    await tester.enterText(find.byType(TextField).first, 'craies');
    await tester.pumpAndSettle();
    expect(find.text('Cahiers et craies — 2e trimestre'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('Aucune dépense ne correspond'), findsOneWidget);
    await tester.tap(find.text('Réinitialiser les filtres'));
    await tester.pumpAndSettle();
    expect(cubit.state.filter.hasText, isFalse);
  });

  testWidgets('le panneau Statut filtre', (tester) async {
    final cubit = await pump(tester);
    await tester.tap(find.text('Statut'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Refusée').last);
    await tester.pumpAndSettle();
    expect(cubit.state.filter.status, ExpenseStatus.refused);
    expect(find.text('Tout effacer'), findsOneWidget);
  });

  testWidgets('base illisible : erreur et Réessayer', (tester) async {
    await pump(tester, read: const Left(StorageFailure('x')));
    expect(find.text('Réessayer'), findsOneWidget);
  });
}
