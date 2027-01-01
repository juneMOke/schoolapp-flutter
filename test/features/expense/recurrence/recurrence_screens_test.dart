import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mocktail/mocktail.dart';
import 'package:school_app_flutter/core/offline/connectivity_service.dart';
import 'package:school_app_flutter/core/offline/network_status_cubit.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_enums.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_recurrence.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_register_snapshot.dart';
import 'package:school_app_flutter/features/expense/domain/entities/expense_type.dart';
import 'package:school_app_flutter/features/expense/domain/repositories/expense_recurrence_repository.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_money.dart';
import 'package:school_app_flutter/features/expense/domain/services/expense_recurrence_series.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_snapshot_source.dart';
import 'package:school_app_flutter/features/expense/presentation/bloc/expense_writes.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_outcome.dart';
import 'package:school_app_flutter/features/expense/presentation/helpers/expense_form_seed.dart';
import 'package:school_app_flutter/features/expense/presentation/widgets/detail/expense_detail_outcome.dart';
import 'package:school_app_flutter/features/expense/register_v2/domain/expense_register_handoff.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/bloc/expense_register_v2_cubit.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/helpers/expense_sheet_support.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/pages/expense_register_v2_page.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/form/expense_form_v2_dialog.dart';
import 'package:school_app_flutter/features/expense/register_v2/presentation/widgets/sheet/expense_sheet.dart';

import '../register_v2/expense_v2_harness.dart';

class _Source extends Mock implements ExpenseSnapshotSource {}

class _Writes extends Mock implements ExpenseWrites {}

class _Connectivity extends Mock implements ConnectivityService {}

class _Recurrences extends Mock implements ExpenseRecurrenceRepository {}

ExpenseType _type(String code, String label) => ExpenseType(
  id: code,
  code: code,
  label: label,
  shortLabel: label,
  icon: 'power',
  colorHex: '#1B4D6B',
  softColorHex: '#EBF2F7',
  defaultCurrency: 'USD',
  sortOrder: 0,
  active: true,
  family: const ExpenseFamily(
    code: 'PURCHASES',
    label: 'Achats et consommables',
    shortLabel: 'Achats',
    accounts: '60',
  ),
);

final _types = [_type('LOYER', 'Loyer'), _type('BANK_DEPOSIT', 'Dépôt')];
final _today = DateTime(2026, 9, 25);

Expense _origin(
  String id,
  String title,
  DateTime next, {
  ExpenseRecurrenceFrequency frequency = ExpenseRecurrenceFrequency.monthly,
  DateTime? stoppedAt,
}) {
  // Trois mois plus tôt : l'échéance tombe juste, au mois comme au trimestre.
  final day = DateTime(next.year, next.month - 3, next.day);
  return Expense(
    id: id,
    number: 'DEP-$id',
    typeId: 'LOYER',
    title: title,
    amountInCents: 45000,
    currency: 'USD',
    status: ExpenseStatus.paid,
    expenseDate: day,
    submittedAt: day,
    paidOn: day,
    clientUpdatedAt: day,
    recordedByName: 'Ilunga Céline',
    recordedById: 'u1',
    recurrenceId: 's-$id',
    recurrenceDueDate: day,
    recurrence: ExpenseRecurrence(
      frequency: frequency,
      nextDueDate: stoppedAt == null ? next : null,
      stoppedAt: stoppedAt,
    ),
  );
}

final _four = [
  _origin('1', 'Loyer du bâtiment annexe et de la cour', DateTime(2026, 8, 20)),
  _origin(
    '2',
    'Assurance',
    DateTime(2026, 9, 25),
    frequency: ExpenseRecurrenceFrequency.quarterly,
  ),
  _origin('3', 'Gardiennage', DateTime(2026, 9, 28)),
  _origin('4', 'Internet', DateTime(2026, 10, 2)),
  _origin('5', 'Lointain', DateTime(2026, 11, 2)),
];

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    registerFallbackValue(_four.first);
    registerFallbackValue(_today);
    await loadExpenseFonts();
  });

  group('Registre', () {
    late _Recurrences recurrences;
    late _Source source;

    setUp(() async {
      await GetIt.instance.reset();
      recurrences = _Recurrences();
      GetIt.instance.registerSingleton<ExpenseRecurrenceRepository>(
        recurrences,
      );
      source = _Source();
      when(() => source.watch(any())).thenReturn(() {});
    });
    tearDown(GetIt.instance.reset);

    Future<void> pump(
      WidgetTester tester, {
      Size size = const Size(1148, 1400),
      double scale = 1,
      List<Expense>? expenses,
    }) async {
      when(() => source.read()).thenAnswer(
        (_) async => Right(
          ExpenseRegisterSnapshot(
            types: _types,
            yearStart: DateTime(2026, 6),
            expenses: expenses ?? _four,
          ),
        ),
      );
      final connectivity = _Connectivity();
      when(
        () => connectivity.onStatusChange,
      ).thenAnswer((_) => const Stream.empty());
      final cubit = ExpenseRegisterV2Cubit(
        source: source,
        memory: ExpenseRegisterMemory(),
        writes: _Writes(),
        today: () => _today,
      );
      addTearDown(cubit.close);
      await pumpExpenseDialog<void>(
        tester,
        (context) => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (_) => MultiBlocProvider(
              providers: [
                BlocProvider.value(value: cubit),
                BlocProvider(create: (_) => NetworkStatusCubit(connectivity)),
              ],
              child: const Scaffold(body: ExpenseRegisterV2View()),
            ),
          ),
        ),
        size: size,
        scale: scale,
      );
    }

    for (final MapEntry(key: name, value: size) in kExpenseFormats.entries) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('le rappel tient sur $name, texte ×$scale', (tester) async {
          await pump(tester, size: size, scale: scale);
          expect(tester.takeException(), isNull);
          if (name == 'telephone' || name == 'poste') {
            await shootExpense(tester, 'rec-$name-$scale');
          }
        });
      }
    }

    testWidgets('trois échéances, puis les autres', (tester) async {
      await pump(tester);
      expect(find.text('4 dépenses récurrentes à préparer'), findsOneWidget);
      expect(find.text('Préparer la demande'), findsNWidgets(3));
      expect(find.textContaining('en retard de 36 jours'), findsOneWidget);
      await tester.tap(find.text('Voir l\'autre'));
      await tester.pumpAndSettle();
      expect(find.text('Préparer la demande'), findsNWidgets(4));
      expect(find.textContaining('Lointain'), findsNothing);
    });

    testWidgets('sans échéance proche, aucun rappel', (tester) async {
      await pump(tester, expenses: [_four.last]);
      expect(find.text('Préparer la demande'), findsNothing);
    });

    testWidgets('sauter se confirme, puis part sur l’origine', (tester) async {
      when(
        () => recurrences.skip(
          any(),
          dueDate: any(named: 'dueDate'),
          note: any(named: 'note'),
          actorName: any(named: 'actorName'),
        ),
      ).thenAnswer((_) async => const Right(unit));
      await pump(tester);
      await tester.tap(find.text('Sauter').first);
      await tester.pumpAndSettle();
      expect(find.text('Sauter cette échéance ?'), findsOneWidget);
      await shootExpense(tester, 'rec-sauter');
      await tester.tap(find.text('Sauter').last);
      await tester.pumpAndSettle();
      verify(
        () => recurrences.skip(
          _four.first,
          dueDate: DateTime(2026, 8, 20),
          note: any(named: 'note', that: contains('sautée')),
          actorName: any(named: 'actorName'),
        ),
      ).called(1);
      await tester.pump(const Duration(seconds: 6));
    });

    testWidgets('renoncer n’écrit rien', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Sauter').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annuler').last);
      await tester.pumpAndSettle();
      verifyNever(
        () => recurrences.skip(
          any(),
          dueDate: any(named: 'dueDate'),
          note: any(named: 'note'),
          actorName: any(named: 'actorName'),
        ),
      );
    });
  });

  group('formulaire', () {
    Future<ExpenseFormOutcome? Function()> open(
      WidgetTester tester,
      ExpenseFormSeed seed, {
      Size size = const Size(1148, 1700),
      double scale = 1,
    }) => pumpExpenseDialog<ExpenseFormOutcome>(
      tester,
      (context) => ExpenseFormV2Dialog.show(
        context,
        ExpenseFormV2Dialog(
          seed: seed,
          types: _types,
          rate: null,
          today: _today,
          captureVoucher: (_) async => null,
          captureSupporting: (_) async => null,
          cashBalance: (_) async => 1000,
        ),
      ),
      size: size,
      scale: scale,
    );

    Future<void> tick(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Dépense récurrente'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dépense récurrente'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Chaque trimestre'));
      await tester.pumpAndSettle();
    }

    for (final MapEntry(key: name, value: size) in kExpenseFormats.entries) {
      testWidgets('la case tient sur $name, texte ×1,3', (tester) async {
        await open(
          tester,
          ExpenseFormSeed.blank(types: _types, today: _today),
          size: size,
          scale: 1.3,
        );
        await tick(tester);
        expect(tester.takeException(), isNull);
        if (name == 'telephone') await shootExpense(tester, 'rec-form-tel');
      });
    }

    testWidgets('cocher, choisir le trimestre : la demande le porte', (
      tester,
    ) async {
      final result = await open(
        tester,
        ExpenseFormSeed.blank(types: _types, today: _today),
      );
      await tick(tester);
      expect(
        find.text('Prochaine échéance : 25 octobre 2026.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Chaque trimestre'));
      await tester.pumpAndSettle();
      expect(
        find.text('Prochaine échéance : 25 décembre 2026.'),
        findsOneWidget,
      );
      await shootExpense(tester, 'rec-form');
      final fields = find.byType(TextField);
      for (var i = 0; i < fields.evaluate().length; i++) {
        final label = find.ancestor(
          of: fields.at(i),
          matching: find.byWidgetPredicate(
            (w) => w.runtimeType.toString() == 'EteeloTextInput',
          ),
        );
        bool has(String text) => find
            .descendant(of: label, matching: find.textContaining(text))
            .evaluate()
            .isNotEmpty;
        if (has('Intitulé')) await tester.enterText(fields.at(i), 'Loyer');
        if (has('Montant')) await tester.enterText(fields.at(i), '450');
      }
      await tester.pump();
      await tester.tap(find.text('Déposer la demande'));
      await tester.pumpAndSettle();
      expect(
        (result()! as ExpenseFormRequest).draft.recurrenceFrequency,
        ExpenseRecurrenceFrequency.quarterly,
      );
    });

    testWidgets('préparer : prérempli, l’échéance dite, sans la case', (
      tester,
    ) async {
      final series = ExpenseRecurrenceSeries.announced(_four, _today).first;
      final result = await open(
        tester,
        ExpenseFormSeed.prepare(series, today: _today),
      );
      expect(find.text('Dépense récurrente'), findsNothing);
      expect(find.textContaining('Échéance du 20 août 2026'), findsOneWidget);
      await shootExpense(tester, 'rec-preparer');
      await tester.tap(find.text('Déposer la demande'));
      await tester.pumpAndSettle();
      final draft = (result()! as ExpenseFormRequest).draft;
      expect(draft.id, isNull);
      expect(draft.recurrenceId, 's-1');
      expect(draft.recurrenceDueDate, DateTime(2026, 8, 20));
      expect(draft.recurrenceFrequency, isNull);
      expect(draft.amountInCents, 45000);
    });
  });

  group('fiche', () {
    Future<ExpenseDetailOutcome? Function()> open(
      WidgetTester tester,
      Expense expense, {
      bool canStop = true,
    }) => pumpExpenseDialog<ExpenseDetailOutcome>(
      tester,
      (context) => ExpenseSheet.show(
        context,
        ExpenseSheet(
          expense: expense,
          type: _types.first,
          reader: const ExpenseUsdReader(null),
          thread: const [],
          accountId: 'u1',
          onComment: (_) async => (sent: true, thread: null),
          series: ExpenseRecurrenceSeries.containing(expense, [expense]),
          canStopSeries: canStop,
          support: ExpenseSheetSupport(
            online: true,
            attachments: (_) async => const [],
            openAttachment: (_, _) async => const Right(null),
            attach: (_, _, _) async => true,
            slip: (_) async => throw UnimplementedError(),
          ),
        ),
      ),
    );

    testWidgets('la série se lit et s’arrête', (tester) async {
      final result = await open(tester, _four[2]);
      expect(find.text('Chaque mois'), findsOneWidget);
      expect(find.text('28 septembre 2026'), findsOneWidget);
      await shootExpense(tester, 'rec-fiche');
      await tester.ensureVisible(find.text('Arrêter la série'));
      await tester.tap(find.text('Arrêter la série'));
      await tester.pumpAndSettle();
      expect((result()! as ExpenseDetailStopSeries).series.origin.id, '3');
    });

    testWidgets('sans le droit, ou arrêtée : pas de bouton', (tester) async {
      await open(tester, _four[2], canStop: false);
      expect(find.text('Arrêter la série'), findsNothing);
      await open(tester, _origin('9', 'Vieux', _today, stoppedAt: _today));
      expect(find.text('Arrêter la série'), findsNothing);
      expect(find.text('Arrêtée'), findsOneWidget);
    });
  });
}
